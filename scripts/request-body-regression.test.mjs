import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { createHmac } from 'node:crypto'
import ts from 'typescript'
import { inlineChineseDictionary } from './inline-chinese-dictionary.mjs'

let source = readFileSync(new URL('../worker/index.ts', import.meta.url), 'utf8')
source = source.replace("import { checkWriteRateLimit, handleAuthRequest, requireAuth } from './auth'",
  "const checkWriteRateLimit=async()=>null;const handleAuthRequest=async()=>null;const requireAuth=async req=>req.headers.get('x-test-auth')==='yes'?null:new Response('{}',{status:401});")
source = source.replace("import { feSeeds, seedUrl } from './fe-question-bank'", "const feSeeds=[];const seedUrl=()=>'';")
source = inlineChineseDictionary(source)
const worker = (await import('data:text/javascript;base64,' + Buffer.from(ts.transpile(source, {
  target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.ESNext,
})).toString('base64'))).default
const origin = 'https://study.example'
const secret = 'document-bridge-test-secret-at-least-32-characters'
const routes = ['/api/translate-explanation', '/api/language-progress', '/api/language-review',
  '/api/vocabulary/saved', '/api/daily-tasks', '/api/question-progress', '/api/exam-history',
  '/api/attempts', '/api/scenario-attempts', '/api/mock-exam/submit', '/api/grammar-progress',
  '/api/listening-progress', '/api/daily-word-reviews', '/api/dictionary/ai']
const env = { JPDA_BRIDGE_ENABLED: 'true', JPDA_BRIDGE_SECRET: secret,
  DB: { prepare() { throw new Error('invalid input must not reach private storage') } } }
function request(path, body, authenticated = true) {
  return new Request(origin + path, { method: 'POST', headers: {
    origin, 'content-type': 'application/json', ...(authenticated ? { 'x-test-auth': 'yes' } : {}),
  }, body, ...(body instanceof ReadableStream ? { duplex: 'half' } : {}) })
}

test('all private mutation JSON handlers reject null and non-object input before storage', async () => {
  for (const path of routes) {
    for (const body of ['null', '[]', '42']) {
      const result = await worker.fetch(request(path, body), env)
      assert.equal(result.status, 400, path + ' must return a controlled validation error')
    }
  }
})

test('private mutations cancel oversized streaming bodies and return 413', async () => {
  for (const path of routes) {
    let cancelled = false, pulls = 0
    const body = new ReadableStream({
      pull(controller) { pulls++; controller.enqueue(new Uint8Array(128000)); if (pulls > 4) controller.close() },
      cancel() { cancelled = true },
    })
    const result = await worker.fetch(request(path, body), env)
    assert.equal(result.status, 413, path)
    assert.equal(cancelled, true, path)
    assert.ok(pulls <= 2, path + ' must reject before buffering the whole stream')
  }
})

test('the auth boundary rejects an unauthenticated mutation before parsing it', async () => {
  for (const path of routes) {
    const input = request(path, 'null', false)
    assert.equal((await worker.fetch(input, env)).status, 401, path)
    assert.equal(input.bodyUsed, false)
  }
})

test('signed document bridge rejects null or array JSON without an uncaught exception', async () => {
  for (const path of ['/api/bridge/document-assistant', '/api/bridge/document-assistant/translate']) {
    for (const raw of ['null', '[]', '42']) {
      const stamp = String(Date.now())
      const signature = createHmac('sha256', secret).update(stamp + '\n' + raw).digest('hex')
      const input = new Request(origin + path, { method: 'POST', headers: {
        'content-type': 'application/json', 'x-da-timestamp': stamp, 'x-da-signature': signature,
      }, body: raw })
      const result = await worker.fetch(input, env)
      assert.equal(result.status, 400)
      assert.equal((await result.json()).error, 'invalid_json')
    }
  }
})
