import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'

const config = readFileSync(new URL('../wrangler.toml', import.meta.url), 'utf8')
const section = name => {
  const start = config.indexOf('[' + name + ']')
  assert.notEqual(start, -1, 'missing TOML section: ' + name)
  const tail = config.slice(start + name.length + 2)
  return tail.split(/\n\s*\[/, 1)[0]
}

test('production worker stays single, preview-free and bound to existing D1', () => {
  assert.match(config, /^name\s*=\s*"it-study-platform"$/m)
  assert.match(config, /^preview_urls\s*=\s*false$/m)
  assert.match(section('assets'), /run_worker_first\s*=\s*\["\/api\/\*"\]/)
  assert.match(config, /database_id\s*=\s*"ed4ca935-5d00-4f38-b3c5-c0d53c5aad63"/)
  assert.match(config, /DOCUMENT_STUDY_EXECUTION_ENABLED\s*=\s*"false"/)
})

test('production observability is disabled by default', () => {
  const obs = section('observability')
  assert.match(obs, /^enabled\s*=\s*false$/m)
  assert.doesNotMatch(config, /^\[observability\.(?:logs|issues)\]$/m)
  assert.doesNotMatch(config, /invocation_logs\s*=\s*true/)
  assert.doesNotMatch(config, /persist\s*=\s*true/)
})
