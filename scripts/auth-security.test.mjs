import test from 'node:test'
import assert from 'node:assert/strict'
import { readFile } from 'node:fs/promises'

const auth = await readFile(new URL('../worker/auth.ts', import.meta.url), 'utf8')
const worker = await readFile(new URL('../worker/index.ts', import.meta.url), 'utf8')
const migration = await readFile(new URL('../migrations/0081_auth_login_rate_limits.sql', import.meta.url), 'utf8')

test('single-user auth uses hardened session cookies and expiry', () => {
  assert.match(auth, /HttpOnly; Secure; SameSite=Strict/)
  assert.match(auth, /SESSION_SECONDS = 12 \* 60 \* 60/)
  assert.match(auth, /AUTH_SESSION_SECRET/)
  assert.match(auth, /AUTH_PASSWORD/)
})

test('login checks same-origin and throttles failures in D1', () => {
  assert.match(auth, /sameOrigin\(request, url\)/)
  assert.match(auth, /LOGIN_MAX_FAILURES = 5/)
  assert.match(auth, /auth_login_rate_limits/)
  assert.match(auth, /auth_write_rate_limits/)
  assert.match(auth, /at most 60 state-changing personal API requests per client per minute/)
  assert.match(auth, /DELETE FROM auth_write_rate_limits WHERE expires_at <= \?/)
  assert.match(migration, /CREATE TABLE IF NOT EXISTS auth_login_rate_limits/)
  assert.match(migration, /CREATE TABLE IF NOT EXISTS auth_write_rate_limits/)
})

test('every personal data endpoint is explicitly registered behind the auth gate', () => {
  const expectedProtectedRoutes = [
    '/api/dashboard',
    '/api/exam-history',
    '/api/attempts',
    '/api/scenario-attempts',
    '/api/language-progress',
    '/api/language-review',
    '/api/vocabulary/saved',
    '/api/daily-tasks',
    '/api/question-progress',
    '/api/wrong-questions',
    '/api/translate-explanation',
  ]
  const protectedBlock = worker.match(/const protectedPersonalPaths = new Set\(\[([\s\S]*?)\]\)/)
  assert.ok(protectedBlock, 'protectedPersonalPaths set must exist')
  const registeredRoutes = [...protectedBlock[1].matchAll(/['"]([^'"]+)['"]/g)].map(match => match[1])
  for (const route of expectedProtectedRoutes) {
    assert.ok(registeredRoutes.includes(route), `personal endpoint is not protected: ${route}`)
  }
  assert.match(worker, /if \(protectedPersonalPaths\.has\(url\.pathname\)\) \{\s*const authFailure = await requireAuth\(request, env\)/)
  assert.ok(
    worker.indexOf('if (protectedPersonalPaths.has(url.pathname))') < worker.indexOf("if (url.pathname === '/api/dashboard'"),
    'auth gate must run before personal endpoint handlers',
  )
})

const app = await readFile(new URL('../src/App.vue', import.meta.url), 'utf8')

test('destructive exam history deletion requires typed second confirmation', () => {
  const start = app.indexOf('async function removeExamRecords()')
  assert.notEqual(start, -1, 'exam history delete handler must exist')
  const end = app.indexOf('\n}', start)
  const handler = app.slice(start, end)
  const firstConfirm = handler.indexOf('window.confirm(')
  const typedConfirm = handler.indexOf("window.prompt('二次确认")
  const deleteRequest = handler.indexOf("fetch('/api/exam-history', {")
  assert.ok(firstConfirm >= 0, 'first confirmation must be present')
  assert.ok(typedConfirm > firstConfirm, 'typed confirmation must follow first confirmation')
  assert.ok(deleteRequest > typedConfirm, 'DELETE request must occur only after both confirmations')
   assert.match(handler,/method:\s*'DELETE'/)
  assert.match(handler, /confirmation !== '清除'/)
  assert.match(handler, /body: JSON\.stringify\(\{ confirmation \}\)/)
})

test('parallel incorrect logins cannot bypass the five attempt limit', async () => {
  const ts = await import('typescript')
  const { webcrypto } = await import('node:crypto')
  if (!globalThis.crypto) globalThis.crypto = webcrypto
  const js = ts.transpile(auth, { target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.ESNext })
  const { handleAuthRequest } = await import('data:text/javascript;base64,' + Buffer.from(js).toString('base64'))
  let count = 0
  const db = { prepare(sql) { return {
    bind() { return this },
    async run() { return {} },
    async first() {
      assert.match(sql, /INSERT INTO auth_login_rate_limits/)
      count = Math.min(6, count + 1)
      return { failures: count }
    }
  } } }
  const env = { DB: db, AUTH_PASSWORD: 'correct-password-1234', AUTH_SESSION_SECRET: 'x'.repeat(32) }
  const makeRequest = () => new Request('https://example.test/api/auth/login', {
    method: 'POST', headers: { origin: 'https://example.test', 'content-type': 'application/json', 'cf-connecting-ip': '192.0.2.1' },
    body: JSON.stringify({ password: 'wrong-password' })
  })
  const responses = await Promise.all(Array.from({ length: 12 }, () => handleAuthRequest(makeRequest(), env)))
  assert.equal(responses.filter(r => r.status === 401).length, 5)
  assert.equal(responses.filter(r => r.status === 429).length, 7)
})

test('login rejects oversized bodies even without a trustworthy content length', async () => {
  const ts = await import('typescript')
  const { webcrypto } = await import('node:crypto')
  if (!globalThis.crypto) globalThis.crypto = webcrypto
  const js = ts.transpile(auth, { target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.ESNext })
  const { handleAuthRequest } = await import('data:text/javascript;base64,' + Buffer.from(js).toString('base64'))
  let calls = 0
  const env = { DB: { prepare() { calls++; throw new Error('unexpected database access') } }, AUTH_PASSWORD: 'correct-password-1234', AUTH_SESSION_SECRET: 'x'.repeat(32) }
  const request = new Request('https://example.test/api/auth/login', {
    method: 'POST', headers: { origin: 'https://example.test', 'content-type': 'application/json', 'content-length': '1' },
    body: JSON.stringify({ password: 'x'.repeat(5000) })
  })
  assert.equal((await handleAuthRequest(request, env)).status, 413)
  assert.equal(calls, 0)
})

test('malformed session claim shapes fail closed without throwing', async () => {
  const ts = await import('typescript')
  const js = ts.transpile(auth, { target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.ESNext })
  const { requireAuth, handleAuthRequest } = await import('data:text/javascript;base64,' + Buffer.from(js).toString('base64'))
  const env = { DB: {}, AUTH_PASSWORD: 'correct-password-1234', AUTH_SESSION_SECRET: 'x'.repeat(32) }
  for (const claims of [null, [], 1, 'invalid', { v: 1, exp: null }]) {
    const token = Buffer.from(JSON.stringify(claims)).toString('base64url') + '.AA'
    const request = new Request('https://example.test/api/auth/session', { headers: { cookie: '__Host-study_session=' + token } })
    assert.equal((await requireAuth(request, env)).status, 401)
    assert.equal((await (await handleAuthRequest(request, env)).json()).authenticated, false)
  }
})

test('a missing or corrupt write admission result cannot authorize a mutation', async () => {
  const ts = await import('typescript')
  const js = ts.transpile(auth, { target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.ESNext })
  const { checkWriteRateLimit } = await import('data:text/javascript;base64,' + Buffer.from(js).toString('base64'))
  for (const row of [null, {}, { requests: 0 }, { requests: -1 }, { requests: '1' }]) {
    const env = { AUTH_PASSWORD: 'correct-password-1234', AUTH_SESSION_SECRET: 'x'.repeat(32),
      DB: { prepare() { return { bind() { return this }, first: async () => row } } } }
    assert.equal((await checkWriteRateLimit(new Request('https://example.test/api/vocabulary/saved'), env)).status, 503)
  }
})
test('daily task default and dashboard use Japan time', () => {
  assert.match(worker, /study_date = date\('now', '\+9 hours'\)/)
  assert.match(worker, /Date\.now\(\) \+ 9 \* 60 \* 60 \* 1000/)
  assert.equal(new Date(Date.parse('2026-10-28T16:00:00Z') + 9 * 60 * 60 * 1000).toISOString().slice(0, 10), '2026-10-29')
})

test('logout stays signed in on failed server response', () => {
  const handler = app.slice(app.indexOf('async function logout()'), app.indexOf("const activeModule", app.indexOf('async function logout()')))
  assert.match(handler, /if \(!response\.ok\) throw/)
  assert.ok(handler.indexOf('if (!response.ok)') < handler.indexOf('authenticated.value = false'))
  assert.match(handler, /catch \{[\s\S]*authError\.value/)
  assert.match(app, /v-if="authError" class="auth-error" role="alert"/)
})
