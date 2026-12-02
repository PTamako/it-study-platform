import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { stripTypeScriptTypes } from 'node:module'
import ts from 'typescript'

// Execute the actual production function. Only the network and clock are
// controlled; Response, ReadableStream and the bounded reader are real.
const source = readFileSync(new URL('../worker/index.ts', import.meta.url), 'utf8')
const ast = ts.createSourceFile('worker/index.ts', source, ts.ScriptTarget.Latest, true)
const names = ['providerLanguageCode', 'workersAiLanguageCode', 'isTrustedAppsScriptUrl', 'requestAppsScriptTranslation']
const functions = names.map(name => {
  const node = ast.statements.find(node => ts.isFunctionDeclaration(node) && node.name?.text === name)
  assert.ok(node, `missing production function ${name}`)
  return node.getText(ast)
}).join('\n')
const javascript = ts.transpile(functions, { target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.ESNext })
const { readBoundedText } = await import('data:text/javascript,' + encodeURIComponent(stripTypeScriptTypes(
  readFileSync(new URL('../worker/request-safety.ts', import.meta.url), 'utf8'), { mode: 'strip' })))

const GAS = 'https://script.google.com/macros/s/testOnlyDeployment123/exec'
const REDIRECT = 'https://script.googleusercontent.com/macros/echo?user_content_key=test-only'
const TOKEN = 'synthetic-secret-never-forwarded-after-redirect'
const LIMIT = 64 * 1024
const flush = async () => { for (let i = 0; i < 40; i++) await Promise.resolve() }
function deferred() {
  let resolve
  const promise = new Promise(done => { resolve = done })
  return { promise, resolve }
}
function fixture(fetcher) {
  let now = 0, id = 0
  const pending = new Map(), scheduled = [], calls = []
  const setTimer = (fn, delay) => {
    const token = ++id
    scheduled.push(delay)
    pending.set(token, { at: now + delay, fn })
    return token
  }
  const clearTimer = token => pending.delete(token)
  // Legacy AbortSignal.timeout is also advanced by this clock, so the failing
  // baseline genuinely aborts its fetch signal; it simply cannot force a
  // deliberately non-cooperative test fetch/body to settle.
  const timedSignal = { timeout(ms) {
    const controller = new AbortController()
    setTimer(() => controller.abort(), ms)
    return controller.signal
  } }
  const fn = new Function('fetch', 'readBoundedText', 'AbortController', 'AbortSignal', 'setTimeout', 'clearTimeout',
    javascript + '\nreturn requestAppsScriptTranslation;')(
    async (url, init) => { calls.push({ url: String(url), init }); return fetcher(url, init, calls.length) },
    readBoundedText, AbortController, timedSignal, setTimer, clearTimer)
  return {
    calls, scheduled, pending,
    run: (url = GAS, token = TOKEN) => fn('日本語の確認用文です。', 'ja-JP', 'zh-CN', url, token),
    async advance(ms) {
      now += ms
      for (const [token, task] of [...pending]) if (task.at <= now && pending.delete(token)) task.fn()
      await flush()
    },
  }
}
function observed(promise) {
  const state = { done: false, value: undefined }
  promise.then(value => { state.done = true; state.value = value })
  return state
}
function result(status, translation = '') { return { translation, status } }
function hangingBody() {
  let cancelled = false
  return {
    body: new ReadableStream({
      start(controller) { controller.enqueue(new TextEncoder().encode('{"ok":true,"translation":"')) },
      // Even a cancellation acknowledgement that never resolves must not
      // prevent the caller receiving its timeout result.
      cancel() { cancelled = true; return new Promise(() => {}) },
    }),
    get cancelled() { return cancelled },
  }
}

test('GAS configuration rejects untrusted URLs before scheduling or sending anything', async () => {
  const f = fixture(() => { throw new Error('must not fetch') })
  assert.deepEqual(await f.run(GAS, ''), result('not_configured'))
  for (const url of ['https://evil.test/macros/s/id/exec', GAS + '?token=no', GAS.replace('/exec', '/dev')])
    assert.deepEqual(await f.run(url), result('invalid_url'))
  assert.equal(f.calls.length, 0)
  assert.equal(f.scheduled.length, 0)
})

test('GAS accepts a complete multibyte JSON response exactly at the 64 KiB limit', async () => {
  const envelopeBytes = Buffer.byteLength(JSON.stringify({ ok: true, translation: '' }))
  const remaining = LIMIT - envelopeBytes
  const translation = 'あ'.repeat(Math.floor(remaining / 3)) + 'a'.repeat(remaining % 3)
  const raw = JSON.stringify({ ok: true, translation })
  assert.equal(Buffer.byteLength(raw), LIMIT)
  const bytes = new TextEncoder().encode(raw)
  let offset = 0
  const f = fixture(() => new Response(new ReadableStream({ pull(controller) {
    const end = Math.min(offset + 1025, bytes.length)
    controller.enqueue(bytes.slice(offset, end)); offset = end
    if (offset === bytes.length) controller.close()
  } })))
  assert.deepEqual(await f.run(), result('ok', translation))
  assert.equal(f.pending.size, 0, 'successful requests clear their deadline timer')
})

test('GAS rejects an oversized streamed response by actual UTF-8 bytes and cancels early', async () => {
  const raw = new TextEncoder().encode(JSON.stringify({ ok: true, translation: '漢'.repeat(400000) }))
  let offset = 0, pulls = 0, cancelled = false
  const f = fixture(() => new Response(new ReadableStream({
    pull(controller) {
      pulls++
      const end = Math.min(offset + 4096, raw.length)
      controller.enqueue(raw.slice(offset, end)); offset = end
      if (offset === raw.length) controller.close()
    },
    cancel() { cancelled = true },
  }), { headers: { 'content-length': '1' } }))
  const output = await f.run()
  assert.equal(output.status, 'unexpected_response')
  assert.equal(output.translation, '')
  assert.equal(cancelled, true)
  assert.ok(pulls <= LIMIT / 4096 + 2, 'do not buffer the entire oversized response')
  assert.equal(f.pending.size, 0)
})

test('GAS trusted redirect shares the deadline and never resends the token', async () => {
  const ignored = hangingBody()
  const f = fixture((url, init, count) => {
    if (count === 1) {
      assert.equal(url, GAS)
      assert.equal(init.method, 'POST')
      assert.deepEqual(JSON.parse(init.body), { token: TOKEN, text: '日本語の確認用文です。', source: 'ja', target: 'zh' })
      return new Response(ignored.body, { status: 302, headers: { location: REDIRECT } })
    }
    assert.equal(String(url), REDIRECT)
    assert.equal(init.method, 'GET')
    assert.equal(init.redirect, 'manual')
    assert.equal(Object.hasOwn(init, 'body'), false)
    assert.equal(JSON.stringify(init.headers).includes(TOKEN), false)
    assert.equal(init.signal, f.calls[0].init.signal)
    return Response.json({ ok: true, translation: '确认内容。' })
  })
  assert.deepEqual(await f.run(), result('ok', '确认内容。'))
  assert.equal(ignored.cancelled, true)
  assert.equal(f.calls.length, 2)
  assert.deepEqual(f.scheduled, [10000], 'one overall ten-second deadline, not ten seconds per hop')
  assert.equal(f.pending.size, 0)
})

test('GAS keeps redirect, HTTP and provider error statuses without leaking response bodies', async () => {
  const cases = [
    [() => new Response('private provider echo', { status: 302 }), 'redirect_blocked'],
    [() => new Response('private provider echo', { status: 302, headers: { location: 'https://evil.test/' } }), 'redirect_blocked'],
    [() => new Response('private provider echo', { status: 302, headers: { location: 'https://accounts.google.com/ServiceLogin' } }), 'google_signin_required'],
    [() => new Response('private provider echo', { status: 503 }), 'http_error'],
    [() => new Response('{'), 'unexpected_response'],
    [() => new Response(new Uint8Array([0xc3, 0x28])), 'unexpected_response'],
    [() => Response.json({ ok: false, error: 'unauthorized' }), 'unauthorized'],
    [() => Response.json({ ok: false, error: 'invalid_input' }), 'invalid_input'],
    [() => Response.json({ ok: false, error: 'provider_unavailable' }), 'provider_unavailable'],
    [() => Response.json({ ok: false, error: 'empty_translation' }), 'empty_translation'],
    [() => Response.json({ ok: false, error: 'private provider echo' }), 'unexpected_response'],
    [() => Response.json({ ok: true, translation: ' ' }), 'empty_translation'],
  ]
  for (const [response, status] of cases) {
    const f = fixture(response)
    assert.deepEqual(await f.run(), result(status))
    assert.equal(f.calls.length, 1)
  }
  const secondHop = fixture(() => new Response('', { status: 302, headers: { location: REDIRECT } }))
  assert.deepEqual(await secondHop.run(), result('redirect_blocked'))
  assert.equal(secondHop.calls.length, 2, 'a second redirect is never followed')
})

test('GAS total deadline settles a fetch that ignores AbortSignal and rejects late redirects', async () => {
  const late = deferred(), ignored = hangingBody()
  const f = fixture(() => late.promise)
  const state = observed(f.run())
  await f.advance(10000)
  try {
    assert.equal(f.calls[0].init.signal.aborted, true)
    assert.equal(state.done, true, 'the public operation must settle even if fetch ignores abort')
    assert.deepEqual(state.value, result('network_error'))
  } finally {
    late.resolve(new Response(ignored.body, { status: 302, headers: { location: REDIRECT } }))
    await flush()
  }
  assert.equal(f.calls.length, 1, 'late headers cannot start another request after the deadline')
  assert.equal(ignored.cancelled, true, 'late response body is discarded')
})

test('GAS total deadline cancels a stalled body even when fetch does not propagate abort', async () => {
  const slow = hangingBody()
  const f = fixture(() => new Response(slow.body))
  const state = observed(f.run())
  await flush()
  await f.advance(10000)
  assert.equal(state.done, true)
  assert.deepEqual(state.value, result('network_error'))
  assert.equal(slow.cancelled, true)
  assert.equal(f.calls[0].init.signal.aborted, true)
})

test('GAS first fetch, redirect and response body use the same total time budget', async () => {
  const first = deferred(), second = deferred(), slow = hangingBody()
  const f = fixture((url, init, count) => count === 1 ? first.promise : second.promise)
  const state = observed(f.run())
  await f.advance(6000)
  first.resolve(new Response('', { status: 302, headers: { location: REDIRECT } }))
  await flush()
  assert.equal(f.calls.length, 2)
  await f.advance(3000)
  second.resolve(new Response(slow.body))
  await flush()
  assert.equal(state.done, false)
  await f.advance(1000)
  assert.equal(state.done, true, 'a redirect and body do not receive a fresh ten seconds')
  assert.deepEqual(state.value, result('network_error'))
  assert.equal(slow.cancelled, true)
  assert.ok(f.calls.every(call => call.init.signal.aborted))
})
