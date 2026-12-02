import test from 'node:test'
import assert from 'node:assert/strict'
import { spawnSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

test('400 AI cross-reviewed FE originals match SQL and pass full-bank and numeric gates', () => {
  const result = spawnSync(process.env.PYTHON_BIN || 'python3', ['scripts/fe_original_batch_test.py'], {
    cwd: fileURLToPath(new URL('..', import.meta.url)), encoding: 'utf8', timeout: 120000,
    maxBuffer: 2 * 1024 * 1024,
  })
  assert.equal(result.status, 0, result.stdout + '\n' + result.stderr + '\n' + (result.error?.message || ''))
  assert.match(result.stderr, /Ran 7 tests/)
})

test('37 tech questions pass content-bound SQLite, concurrency, numeric and mutation checks', () => {
  const result = spawnSync(process.env.PYTHON_BIN || 'python3', ['scripts/verify_fe_original_20261202_tech.py'], {
    cwd: fileURLToPath(new URL('..', import.meta.url)), encoding: 'utf8', timeout: 30000,
    maxBuffer: 2 * 1024 * 1024,
  })
  assert.equal(result.status, 0, result.stdout + '\n' + result.stderr + '\n' + (result.error?.message || ''))
  const report = JSON.parse(result.stdout)
  assert.equal(report.status, 'passed')
  assert.equal(report.checked_question_count, 37)
  assert.equal(new Set(report.checks.map(check => check.id)).size, 37)
  for (const check of report.checks) assert.match(check.content_sha256, /^[a-f0-9]{64}$/)
})
