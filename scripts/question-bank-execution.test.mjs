import test from 'node:test'
import assert from 'node:assert/strict'
import { spawnSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

test('all migrated FE B programs, semantic contracts, content mutations and additive repairs', () => {
  const result = spawnSync(process.env.PYTHON_BIN || 'python3', ['scripts/question_bank_execution_test.py'], {
    cwd: fileURLToPath(new URL('..', import.meta.url)), encoding: 'utf8', timeout: 120000,
    maxBuffer: 2 * 1024 * 1024,
  })
  assert.equal(result.status, 0, result.stdout + '\n' + result.stderr + '\n' + (result.error?.message || ''))
  assert.match(result.stderr, /Ran 8 tests/)
})
