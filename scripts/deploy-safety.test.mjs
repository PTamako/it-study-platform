import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import vm from 'node:vm'
const workflow = readFileSync(new URL('../.github/workflows/deploy-cloudflare.yml', import.meta.url),'utf8')
test('production D1 bookmark gate runs before any remote migration',()=>{
  const capture=workflow.indexOf('Capture production D1 pre-migration recovery bookmark')
  const archive=workflow.indexOf('Archive pre-migration recovery bookmark')
  const apply=workflow.indexOf('Apply reviewed D1 migrations')
  assert.ok(capture>0 && archive>capture && apply>archive)
  assert.match(workflow,/d1 time-travel info it-study-platform-db --json/)
  assert.match(workflow,/if-no-files-found: error/)
  assert.doesNotMatch(workflow,/d1 time-travel restore/)
})

test('manual production releases require provenance before build and database writes',()=>{
  assert.match(workflow,/pull-requests: read/)
  assert.match(workflow,/actions: read/)
  assert.match(workflow,/ref: \$\{\{ github.sha \}\}/)
  assert.doesNotMatch(workflow,/if: github.event_name == 'push'/)
  assert.equal((workflow.match(/run: node scripts\/verify-release-provenance.mjs/g) || []).length, 2)
  assert.ok(workflow.indexOf('Refuse production deployment') < workflow.indexOf('Install locked dependencies'))
  assert.ok(workflow.indexOf('Recheck release provenance') < workflow.indexOf('Capture production D1 pre-migration recovery bookmark'))
})

test('recovery gate accepts only the actual D1 bookmark field', () => {
  const script = workflow.split('\n').find(line => line.includes('node -e') && line.includes('pre-migration-bookmark.json'))?.match(/node -e "(.+)"/)?.[1]
  assert.ok(script, 'release must validate its captured bookmark before migrating')
  const bookmark = '00000001-00000002-00000003-' + 'a'.repeat(32)
  const accepted = value => {
    let code = 0
    vm.runInNewContext(script, {
      require: name => { assert.equal(name, 'node:fs'); return { readFileSync: () => JSON.stringify(value) } },
      process: { exit: value => { code = value } },
    })
    return code === 0
  }
  assert.equal(accepted({ bookmark }), true)
  for (const value of [null, {}, { error: bookmark }, { bookmark: null }, { bookmark: [bookmark] }, { bookmark: 'prefix-' + bookmark }]) {
    assert.equal(accepted(value), false, 'unrelated text is not a restore point')
  }
})

test('full question execution and both browser engines remain required release gates', () => {
  const pkg = JSON.parse(readFileSync(new URL('../package.json', import.meta.url), 'utf8'))
  assert.equal(pkg.scripts.test, 'node --test scripts/*.test.mjs')
  assert.ok(readFileSync(new URL('./question-bank-execution.test.mjs', import.meta.url), 'utf8').includes('question_bank_execution_test.py'))
  for (const file of ['validate-pr.yml', 'ci.yml', 'deploy-cloudflare.yml']) {
    const source = readFileSync(new URL('../.github/workflows/' + file, import.meta.url), 'utf8')
    assert.doesNotMatch(source, /ubuntu-latest/, `${file}: browser system dependencies require a pinned Ubuntu release`)
    const runners = [...source.matchAll(/^\s+runs-on:\s*(\S+)\s*$/gm)].map(match => match[1])
    assert.ok(runners.length > 0, `${file}: validate every configured runner`)
    assert.ok(runners.every(runner => runner === 'ubuntu-24.04'), `${file}: all validation and release jobs must use Ubuntu 24.04`)
    assert.match(source, /run: npm test/)
    const mirror = source.indexOf('run: sudo python3 scripts/use-ci-ubuntu-primary-archive.py')
    const install = source.indexOf('run: npx playwright install --with-deps chromium webkit')
    assert.ok(mirror > 0 && mirror < install, `${file}: scoped mirror preparation precedes complete browser installation`)
    assert.equal(source.match(/run: sudo python3 scripts\/use-ci-ubuntu-primary-archive.py/g)?.length, 1)
    assert.match(source, /run: npx playwright install --with-deps chromium webkit/)
    assert.match(source, /- name: Install Chromium and WebKit with system dependencies\n\s+timeout-minutes: 15\n\s+run: npx playwright install --with-deps chromium webkit\n/,
      `${file}: browser installation must fail within 15 minutes, keeping both engines and all system dependencies`)
    assert.match(source, /BROWSER_ENGINES: chromium,webkit\n\s+run: npm run test:browser/)
    assert.ok(source.indexOf('run: npm test') < source.indexOf('run: npm run test:browser'))
  }
  assert.ok(workflow.indexOf('run: npm run test:browser') < workflow.indexOf('Capture production D1 pre-migration recovery bookmark'))
  assert.match(workflow, /SELECT language, term, revision FROM saved_vocabulary_entries_v2 WHERE 0 LIMIT 0/)
  assert.match(workflow, /SELECT homeflow_user_id, language, term, revision FROM homeflow_saved_vocabulary WHERE 0 LIMIT 0/)
})

test('strict Worker types and actual production PWA lifecycle checks block every release path', () => {
  const pkg = JSON.parse(readFileSync(new URL('../package.json', import.meta.url), 'utf8'))
  assert.equal(pkg.scripts['typecheck:worker'], 'tsc -p tsconfig.worker.json')
  assert.equal(pkg.scripts['test:browser:pwa'], 'node scripts/browser-pwa-smoke.mjs')
  assert.equal(pkg.scripts['test:browser:theme'], 'node scripts/browser-theme-smoke.mjs')
  const config = JSON.parse(readFileSync(new URL('../tsconfig.worker.json', import.meta.url), 'utf8'))
  assert.equal(config.compilerOptions.strict, true)
  assert.equal(config.compilerOptions.noEmit, true)
  assert.ok(config.include.includes('worker/**/*.ts'))
  for (const file of ['validate-pr.yml', 'ci.yml', 'deploy-cloudflare.yml']) {
    const source = readFileSync(new URL('../.github/workflows/' + file, import.meta.url), 'utf8')
    const strict = source.indexOf('run: npm run typecheck:worker')
    const build = source.indexOf('run: npm run build')
    const browsers = source.indexOf('run: npx playwright install --with-deps chromium webkit')
    const pwa = source.indexOf('run: npm run test:browser:pwa')
    const theme = source.indexOf('run: npm run test:browser:theme')
    assert.ok(strict > 0 && strict < build, `${file}: all production modules must pass strict types before bundling`)
    assert.ok(build < browsers && browsers < pwa && browsers < theme, `${file}: browser checks require the built production assets`)
    assert.doesNotMatch(source, /continue-on-error:\s*true/, `${file}: failed validation must block release`)
  }
  assert.ok(workflow.indexOf('run: npm run test:browser:pwa') < workflow.indexOf('Capture production D1 pre-migration recovery bookmark'))
  assert.ok(workflow.indexOf('run: npm run test:browser:theme') < workflow.indexOf('Capture production D1 pre-migration recovery bookmark'))
})
