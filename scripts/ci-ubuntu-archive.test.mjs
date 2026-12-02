import test from 'node:test'
import assert from 'node:assert/strict'
import { spawnSync } from 'node:child_process'

const host = 'us-west-2.ec2.archive.ubuntu.com'
const stanza = (uri = `http://${host}/ubuntu/`) => `Types: deb deb-src\nURIs: ${uri}\nSuites: noble noble-updates noble-backports\nComponents: main universe restricted multiverse\nSigned-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg\n`
const security = 'Types: deb\nURIs: http://security.ubuntu.com/ubuntu/\nSuites: noble-security\nComponents: main universe restricted multiverse\nSigned-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg\n'
const mirrorUri = 'mirror+file:/etc/apt/apt-mirrors.txt'
const mirrors = `http://${host}/ubuntu/\tpriority:1\nhttps://archive.ubuntu.com/ubuntu/\tpriority:2\nhttps://security.ubuntu.com/ubuntu/\tpriority:3\n`

function run(source, options = {}) {
  const result = spawnSync('python3', ['-c', `
import contextlib, importlib.util, io, json, pathlib, sys, tempfile
spec = importlib.util.spec_from_file_location('ci_archive', 'scripts/use-ci-ubuntu-primary-archive.py')
module = importlib.util.module_from_spec(spec); spec.loader.exec_module(module)
data = json.load(sys.stdin)
try:
    module.require_ubuntu_24(data.get('os', {'ID':'ubuntu','VERSION_ID':'24.04'}))
    if data.get('main'):
        with tempfile.TemporaryDirectory() as directory:
            path = pathlib.Path(directory) / 'ubuntu.sources'
            path.write_text(data['source']); path.chmod(0o640)
            module.SOURCE_PATH = path
            mirror_path = pathlib.Path(directory) / 'apt-mirrors.txt'
            if 'mirrors' in data:
                mirror_path.write_text(data['mirrors'])
            if data.get('mirror_symlink'):
                target = pathlib.Path(directory) / 'mirror-target'
                target.write_text(data['mirrors']); mirror_path.unlink(); mirror_path.symlink_to(target)
            # Keep URI matching fixed while redirecting only the isolated file reader.
            original_reader = module.read_runner_mirrors
            def fixture_reader():
                original_path = module.MIRROR_PATH
                try:
                    module.MIRROR_PATH = mirror_path
                    return original_reader()
                finally:
                    module.MIRROR_PATH = original_path
            module.read_runner_mirrors = fixture_reader
            module.platform.freedesktop_os_release = lambda: {'ID':'ubuntu','VERSION_ID':'24.04'}
            sys.argv = ['ci_archive']
            output = io.StringIO()
            try:
                with contextlib.redirect_stdout(output): module.main()
            except module.SourceError as error:
                print(json.dumps({'ok':False, 'error':str(error), 'source':path.read_text(), 'log':output.getvalue()}))
                sys.exit(0)
            answer = {'source':path.read_text(), 'log':output.getvalue(), 'mode':oct(path.stat().st_mode & 0o777)}
            if 'mirrors' in data: answer['mirrors'] = mirror_path.read_text()
    else:
        def fixture_reader():
            if 'mirrors' not in data: raise module.SourceError('unexpected mirror file read')
            return data['mirrors'].encode()
        value, count, kind = module.rewrite_sources(data['source'].encode(), fixture_reader)
        answer = {'source':value.decode(), 'count':count}
        if data.get('kind'): answer['source_kind'] = kind
    print(json.dumps({'ok':True, **answer}))
except module.SourceError as error:
    print(json.dumps({'ok':False, 'error':str(error)}))
`], { input: JSON.stringify({ source, ...options }), encoding: 'utf8' })
  assert.equal(result.status, 0, result.stderr)
  return JSON.parse(result.stdout)
}

test('only observed active archive host changes; trust, suites and security remain byte-for-byte', () => {
  const source = `# http://${host}/ubuntu/ is an observed mirror\n${stanza()}\n${security}`
  const value = run(source)
  assert.equal(value.ok, true)
  assert.equal(value.count, 1)
  assert.equal(value.source, source.replace(`URIs: http://${host}/ubuntu/`, 'URIs: http://archive.ubuntu.com/ubuntu/'))
  assert.deepEqual(run(value.source), { ok: true, source: value.source, count: 0 })
})

test('actual runner mirrorlist routes archive and security suites separately without editing the mirror file', () => {
  const source = stanza(mirrorUri) + '\n' + security.replace('http://security.ubuntu.com/ubuntu/', mirrorUri)
  const value = run(source, { mirrors, main: true })
  assert.equal(value.ok, true)
  assert.equal(value.source, source.replace(mirrorUri, 'https://archive.ubuntu.com/ubuntu/').replace(mirrorUri, 'https://security.ubuntu.com/ubuntu/'))
  assert.equal(value.mirrors, mirrors)
  const log = JSON.parse(value.log)
  assert.equal(log.replacements, 2)
  assert.equal(log.source_kind, 'runner_mirrorlist')
  assert.deepEqual(run(value.source), { ok: true, source: value.source, count: 0 })
  assert.equal(run(source, { mirrors: mirrors.split('\n').slice(1).join('\n') }).ok, true, 'official fallbacks also work on a runner without the observed region')
})

test('mirrorlist handling refuses mixed suites, unknown suites, untrusted keys and malformed mirror entries', () => {
  for (const source of [stanza(mirrorUri).replace('noble noble-updates noble-backports', 'noble noble-security'), stanza(mirrorUri).replace('noble noble-updates noble-backports', 'noble-proposed'), stanza(mirrorUri).replace('/usr/share/keyrings/ubuntu-archive-keyring.gpg', '/tmp/untrusted.gpg'), stanza(mirrorUri + '?credential=private-canary')]) {
    assert.equal(run(source, { mirrors }).ok, false)
  }
  for (const invalid of ['', 'not-a-uri\n', mirrors.replace('priority:2', 'priority:1'), mirrors.replace(`http://${host}/ubuntu/`, `http://private-canary:secret@${host}/ubuntu/`), mirrors.replace(`http://${host}/ubuntu/`, `http://${host}:80/ubuntu/`), mirrors.replace(`http://${host}/ubuntu/`, `http://${host}/ubuntu/?secret=private-canary`), 'https://unrelated.example.org/ubuntu/\tpriority:1\n']) {
    const value = run(stanza(mirrorUri), { mirrors: invalid })
    assert.equal(value.ok, false)
    assert.doesNotMatch(value.error, /private-canary|secret/)
  }
})

test('only the fixed archive mirror file may be read, and missing or symlinked files fail without writes', () => {
  for (const uri of ['mirror+file:/etc/apt/apt-security-mirrors.txt', 'mirror+file:/tmp/arbitrary-mirrors.txt']) {
    const source = stanza(uri)
    assert.deepEqual(run(source), { ok: true, source, count: 0 })
  }
  for (const options of [{ main: true }, { main: true, mirrors, mirror_symlink: true }]) {
    const source = stanza(mirrorUri)
    const value = run(source, options)
    assert.equal(value.ok, false)
    assert.equal(value.source, source)
    assert.equal(value.log, '')
  }
})

test('standard deb822 folded URIs, CRLF and HTTPS preserve all other bytes', () => {
  const source = stanza(`https://${host}/ubuntu\n http://security.ubuntu.com/ubuntu/`).replaceAll('\n', '\r\n')
  const value = run(source)
  assert.equal(value.ok, true)
  assert.equal(value.source, source.replace(`https://${host}/ubuntu`, 'https://archive.ubuntu.com/ubuntu'))
})

test('primary, other valid mirrors, lookalike hosts and disabled stanzas are unchanged', () => {
  for (const uri of ['http://archive.ubuntu.com/ubuntu/', 'https://azure.archive.ubuntu.com/ubuntu/', `https://${host}.example.org/ubuntu/`, `https://example.org/${host}/ubuntu/`]) {
    const source = stanza(uri)
    assert.deepEqual(run(source), { ok: true, source, count: 0 })
  }
  const source = stanza('http://archive.ubuntu.com/ubuntu/') + '\nEnabled: no\n' + stanza()
  assert.deepEqual(run(source), { ok: true, source, count: 0 })
})

test('observed host credentials, ports, query, fragment or unexpected path fail closed without leaking data', () => {
  for (const uri of [`http://user:private-canary@${host}/ubuntu/`, `http://${host}:80/ubuntu/`, `http://${host}/ubuntu/?token=private-canary`, `http://${host}/ubuntu/#private-canary`, `http://${host}/other/`, `http://${host}/ubuntu%2f`]) {
    const value = run(stanza(uri))
    assert.equal(value.ok, false, uri)
    assert.equal(value.error, 'unexpected observed mirror URI shape')
    assert.doesNotMatch(value.error, /private-canary/)
  }
})

test('malformed active URI or deb822 shape and unexpected target trust are rejected', () => {
  for (const source of [stanza('https://'), stanza('not-a-uri'), stanza(`http://${host}:bad/ubuntu/`), stanza() + 'URIs: http://archive.ubuntu.com/ubuntu/\n', ' continuation\n', stanza().replace('URIs:', 'Invalid URI line'), stanza().replace('Types: deb deb-src\n', ''), stanza().replace('Components: main universe restricted multiverse\n', ''), stanza().replace('/usr/share/keyrings/ubuntu-archive-keyring.gpg', '/tmp/untrusted-key.gpg'), stanza() + 'Trusted: yes\n']) {
    assert.equal(run(source).ok, false)
  }
})

test('Ubuntu version guard accepts only Ubuntu 24.04', () => {
  for (const os of [{ ID: 'ubuntu', VERSION_ID: '26.04' }, { ID: 'debian', VERSION_ID: '24.04' }, {}]) {
    assert.deepEqual(run(stanza(), { os }), { ok: false, error: 'expected Ubuntu 24.04' })
  }
})

test('actual writer replaces an isolated fixture atomically, preserves mode and logs no source credentials', () => {
  const source = stanza() + '\n' + stanza('https://private-canary:secret-canary@other.example.org/ubuntu/')
  const value = run(source, { main: true })
  assert.equal(value.ok, true)
  assert.equal(value.source, source.replace(host, 'archive.ubuntu.com'))
  assert.equal(value.mode, '0o640')
  assert.doesNotMatch(value.log, /private-canary|secret-canary|other\.example\.org|URIs:/)
  const log = JSON.parse(value.log)
  assert.equal(log.replacements, 1)
  assert.match(log.before_sha256, /^[a-f0-9]{64}$/)
  assert.match(log.after_sha256, /^[a-f0-9]{64}$/)
  assert.notEqual(log.before_sha256, log.after_sha256)
  const malformed = stanza() + '\n' + stanza('not-a-uri')
  const failed = run(malformed, { main: true })
  assert.equal(failed.ok, false)
  assert.equal(failed.source, malformed, 'a later invalid stanza must leave the real fixture file unchanged')
  assert.equal(failed.log, '')
})
