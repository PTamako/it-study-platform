#!/usr/bin/env python3
"""Change one observed slow CI mirror; never change suites or APT trust."""

import hashlib
import json
import os
from pathlib import Path
import platform
import re
import stat
import sys
import tempfile
from urllib.parse import urlsplit

SOURCE_PATH = Path('/etc/apt/sources.list.d/ubuntu.sources')
MIRROR_PATH = Path('/etc/apt/apt-mirrors.txt')
MIRROR_URI = 'mirror+file:/etc/apt/apt-mirrors.txt'
OBSERVED_HOST = 'us-west-2.ec2.archive.ubuntu.com'
PRIMARY_HOST = 'archive.ubuntu.com'
ARCHIVE_KEYRING = '/usr/share/keyrings/ubuntu-archive-keyring.gpg'


class SourceError(ValueError):
    """Messages are fixed categories, never source text or credentials."""


def require_ubuntu_24(info):
    if info.get('ID') != 'ubuntu' or info.get('VERSION_ID') != '24.04':
        raise SourceError('expected Ubuntu 24.04')


def read_runner_mirrors():
    # One observed runner file only; never follow a source-provided path.
    try:
        descriptor = os.open(MIRROR_PATH, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
        with os.fdopen(descriptor, 'rb') as handle:
            if not stat.S_ISREG(os.fstat(handle.fileno()).st_mode):
                raise SourceError('expected regular runner mirror file')
            raw = handle.read(65537)
    except OSError:
        raise SourceError('runner mirror file unavailable or unsafe') from None
    if len(raw) > 65536:
        raise SourceError('runner mirror file too large')
    return raw


def mirror_hosts(raw):
    try:
        lines = raw.decode('utf-8', errors='strict').splitlines()
    except UnicodeError:
        raise SourceError('invalid runner mirror encoding') from None
    hosts, priorities = set(), set()
    for line in lines:
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        entry = re.fullmatch(r'https?://([A-Za-z0-9.-]+)/ubuntu/?(?:[ \t]+priority:([1-9][0-9]*))?', line)
        if not entry or (entry[2] and entry[2] in priorities):
            raise SourceError('invalid runner mirror entry')
        hosts.add(entry[1].lower())
        if entry[2]:
            priorities.add(entry[2])
    if not hosts:
        raise SourceError('empty runner mirror file')
    return hosts


def require_archive_trust(fields):
    if fields.get('signed-by') != [ARCHIVE_KEYRING]:
        raise SourceError('unexpected Ubuntu archive trust anchor')
    for option in ('trusted', 'allow-insecure', 'allow-weak', 'allow-downgrade-to-insecure'):
        if option in fields and fields[option] != ['no']:
            raise SourceError('insecure archive source option')


def rewrite_sources(source, read_mirrors=None):
    try:
        text = source.decode('utf-8', errors='strict')
    except UnicodeError:
        raise SourceError('invalid source encoding') from None
    if '\x00' in text:
        raise SourceError('invalid source format')
    lines = text.splitlines(keepends=True)
    changes = 0
    active_sources = 0
    fields = {}
    uri_segments = []
    current = None
    source_kinds = set()
    checked_mirrors = None

    def finish_stanza():
        nonlocal changes, active_sources
        if not fields:
            return
        enabled = ' '.join(fields.get('enabled', ['yes'])).lower()
        if enabled not in ('yes', 'no'):
            raise SourceError('invalid source enabled field')
        if enabled == 'no':
            return
        if not fields.get('uris'):
            raise SourceError('missing active source URIs')
        if any(not fields.get(name) for name in ('types', 'suites', 'components')):
            raise SourceError('missing standard Ubuntu source fields')
        if not set(fields['types']).issubset({'deb', 'deb-src'}):
            raise SourceError('invalid Ubuntu source types')
        active_sources += 1
        for index, start in uri_segments:
            def rewrite_token(match):
                nonlocal changes, checked_mirrors
                value = match.group()
                try:
                    uri = urlsplit(value)
                    if not uri.scheme or (uri.scheme in ('http', 'https') and not uri.hostname):
                        raise ValueError()
                    # Accessing .port also rejects malformed port syntax.
                    port = uri.port
                except ValueError:
                    raise SourceError('invalid active source URI') from None
                if uri.scheme == 'mirror+file' and uri.path == str(MIRROR_PATH):
                    if value != MIRROR_URI:
                        raise SourceError('unexpected runner mirror URI shape')
                    require_archive_trust(fields)
                    suites = set(fields['suites'])
                    if suites <= {'noble', 'noble-updates', 'noble-backports'}:
                        target_host = PRIMARY_HOST
                    elif suites == {'noble-security'}:
                        target_host = 'security.ubuntu.com'
                    else:
                        raise SourceError('mixed or unknown runner mirror suites')
                    if checked_mirrors is None:
                        if read_mirrors is None:
                            raise SourceError('runner mirror reader required')
                        checked_mirrors = mirror_hosts(read_mirrors())
                    if OBSERVED_HOST not in checked_mirrors and target_host not in checked_mirrors:
                        raise SourceError('expected Ubuntu runner mirror not present')
                    source_kinds.add('runner_mirrorlist')
                    changes += 1
                    return 'https://' + target_host + '/ubuntu/'
                if uri.hostname != OBSERVED_HOST:
                    return value
                if (uri.scheme not in ('http', 'https') or uri.username is not None
                        or uri.password is not None or port is not None
                        or uri.netloc.lower() != OBSERVED_HOST
                        or uri.path not in ('/ubuntu', '/ubuntu/')
                        or '?' in value or '#' in value):
                    raise SourceError('unexpected observed mirror URI shape')
                require_archive_trust(fields)
                source_kinds.add('literal_archive')
                prefix = value[:value.index('://') + 3]
                changes += 1
                return prefix + PRIMARY_HOST + value[len(prefix) + len(uri.netloc):]
            lines[index] = lines[index][:start] + re.sub(r'\S+', rewrite_token, lines[index][start:])

    for index, line in enumerate(lines):
        if not line.strip():
            finish_stanza()
            fields, uri_segments, current = {}, [], None
            continue
        if line.lstrip().startswith('#'):
            continue
        if line[0].isspace():
            if current is None:
                raise SourceError('orphan source continuation')
            start = 0
        else:
            field = re.match(r'^([A-Za-z][A-Za-z0-9-]*):[ \t]*', line)
            if not field or field[1].lower() in fields:
                raise SourceError('invalid or duplicate source field')
            current = field[1].lower()
            fields[current] = []
            start = field.end()
        fields[current].extend(line[start:].split())
        if current == 'uris':
            uri_segments.append((index, start))
    finish_stanza()
    if active_sources == 0:
        raise SourceError('no active Ubuntu source stanzas')
    source_kind = next(iter(source_kinds)) if len(source_kinds) == 1 else 'mixed' if source_kinds else 'unchanged'
    return ''.join(lines).encode('utf-8'), changes, source_kind


def main():
    if len(sys.argv) != 1:
        raise SourceError('this CI helper accepts no path or host overrides')
    require_ubuntu_24(platform.freedesktop_os_release())
    if SOURCE_PATH.is_symlink() or not SOURCE_PATH.is_file():
        raise SourceError('expected standard Ubuntu deb822 source file')
    original = SOURCE_PATH.read_bytes()
    updated, changes, source_kind = rewrite_sources(original, read_runner_mirrors)
    if changes:
        mode = stat.S_IMODE(SOURCE_PATH.stat().st_mode)
        pending = None
        try:
            with tempfile.NamedTemporaryFile(dir=SOURCE_PATH.parent, prefix='.zhixue-archive-', delete=False) as handle:
                pending = Path(handle.name)
                handle.write(updated)
                os.fchmod(handle.fileno(), mode)
            os.replace(pending, SOURCE_PATH)
        finally:
            if pending is not None and pending.exists():
                pending.unlink()
    print(json.dumps({'source': str(SOURCE_PATH), 'source_kind': source_kind, 'replacements': changes,
                      'before_sha256': hashlib.sha256(original).hexdigest(),
                      'after_sha256': hashlib.sha256(updated).hexdigest()}))


if __name__ == '__main__':
    try:
        main()
    except (SourceError, OSError) as error:
        # OSError can carry paths or data; only fixed SourceError messages are safe.
        detail = str(error) if isinstance(error, SourceError) else type(error).__name__
        print('Ubuntu archive preparation failed: ' + detail, file=sys.stderr)
        sys.exit(1)
