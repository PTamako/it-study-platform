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
OBSERVED_HOST = 'us-west-2.ec2.archive.ubuntu.com'
PRIMARY_HOST = 'archive.ubuntu.com'
ARCHIVE_KEYRING = '/usr/share/keyrings/ubuntu-archive-keyring.gpg'


class SourceError(ValueError):
    """Messages are fixed categories, never source text or credentials."""


def require_ubuntu_24(info):
    if info.get('ID') != 'ubuntu' or info.get('VERSION_ID') != '24.04':
        raise SourceError('expected Ubuntu 24.04')


def rewrite_sources(source):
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
                nonlocal changes
                value = match.group()
                try:
                    uri = urlsplit(value)
                    if not uri.scheme or (uri.scheme in ('http', 'https') and not uri.hostname):
                        raise ValueError()
                    # Accessing .port also rejects malformed port syntax.
                    port = uri.port
                except ValueError:
                    raise SourceError('invalid active source URI') from None
                if uri.hostname != OBSERVED_HOST:
                    return value
                if (uri.scheme not in ('http', 'https') or uri.username is not None
                        or uri.password is not None or port is not None
                        or uri.netloc.lower() != OBSERVED_HOST
                        or uri.path not in ('/ubuntu', '/ubuntu/')
                        or '?' in value or '#' in value):
                    raise SourceError('unexpected observed mirror URI shape')
                if fields.get('signed-by') != [ARCHIVE_KEYRING]:
                    raise SourceError('unexpected Ubuntu archive trust anchor')
                for option in ('trusted', 'allow-insecure', 'allow-weak', 'allow-downgrade-to-insecure'):
                    if option in fields and fields[option] != ['no']:
                        raise SourceError('insecure archive source option')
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
    return ''.join(lines).encode('utf-8'), changes


def main():
    if len(sys.argv) != 1:
        raise SourceError('this CI helper accepts no path or host overrides')
    require_ubuntu_24(platform.freedesktop_os_release())
    if SOURCE_PATH.is_symlink() or not SOURCE_PATH.is_file():
        raise SourceError('expected standard Ubuntu deb822 source file')
    original = SOURCE_PATH.read_bytes()
    updated, changes = rewrite_sources(original)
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
    print(json.dumps({'source': str(SOURCE_PATH), 'replacements': changes,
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
