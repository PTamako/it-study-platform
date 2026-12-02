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
    assert.match(source, /run: npm test/)
    assert.match(source, /run: npx playwright install --with-deps chromium webkit/)
    assert.match(source, /BROWSER_ENGINES: chromium,webkit\n\s+run: npm run test:browser/)
    assert.ok(source.indexOf('run: npm test') < source.indexOf('run: npm run test:browser'))
  }
  assert.ok(workflow.indexOf('run: npm run test:browser') < workflow.indexOf('Capture production D1 pre-migration recovery bookmark'))
  assert.match(workflow, /SELECT language, term, revision FROM saved_vocabulary_entries_v2 WHERE 0 LIMIT 0/)
  assert.match(workflow, /SELECT homeflow_user_id, language, term, revision FROM homeflow_saved_vocabulary WHERE 0 LIMIT 0/)
})
