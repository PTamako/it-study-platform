import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { stripTypeScriptTypes } from 'node:module'

const source = readFileSync(new URL('../worker/request-safety.ts', import.meta.url), 'utf8')
const { readBoundedText, readJsonObject, BodyTooLargeError, serviceJson } = await import(
  'data:text/javascript,' + encodeURIComponent(stripTypeScriptTypes(source, { mode: 'strip' })))

test('a streamed UTF-8 body is decoded across chunk boundaries without changing signed text', async () => {
  const text = '{"term":"進捗😀","meaning":"进度"}'
  const bytes = new TextEncoder().encode(text)
  const body = new ReadableStream({ start(controller) {
    for (let offset = 0; offset < bytes.length; offset += 2) controller.enqueue(bytes.slice(offset, offset + 2))
    controller.close()
  } })
  assert.equal(await readBoundedText(new Response(body), bytes.length), text)
  assert.deepEqual(await readJsonObject(new Response(text)), JSON.parse(text))
})

test('byte limits cancel an untrusted chunked stream before it is fully buffered', async () => {
  let pulls = 0, cancelled = false
  const body = new ReadableStream({
    pull(controller) { pulls++; controller.enqueue(new Uint8Array(4096)); if (pulls === 1000) controller.close() },
    cancel() { cancelled = true },
  })
  const request = new Request('https://study.test/api/homeflow-sso/complete', {
    method: 'POST', headers: { 'content-length': '1' }, body, duplex: 'half',
  })
  await assert.rejects(readBoundedText(request, 3000), BodyTooLargeError)
  assert.equal(cancelled, true)
  assert.ok(pulls <= 2, 'must not buffer a multi-megabyte request before rejecting it')
})

test('JSON input rejects null, arrays, malformed UTF-8 and non-objects', async () => {
  for (const raw of ['null', '[]', '42', '"text"', '{'])
    await assert.rejects(readJsonObject(new Response(raw)))
  await assert.rejects(readBoundedText(new Response(new Uint8Array([0xc3, 0x28])), 16))
})

test('service JSON rejects bad JSON, non-objects, redirects and oversized streams', async () => {
  const request = () => new Request('https://homeflow.test/api/oauth/userinfo')
  for (const result of [new Response('null'), new Response('[]'), new Response('invalid'),
    new Response('{}', { status: 302, headers: { location: 'https://other.test/' } }),
    new Response('x'.repeat(16385))]) {
    assert.equal(await serviceJson({ fetch: async () => result }, request()), null)
  }
  assert.deepEqual(await serviceJson({ fetch: async req => {
    assert.equal(req.redirect, 'manual')
    return Response.json({ active: true })
  } }, request()), { active: true })
})

test('service deadline bounds fetch and slow response bodies and aborts outstanding work', async () => {
  let signal
  const stalled = { fetch: request => { signal = request.signal; return new Promise(() => {}) } }
  assert.equal(await serviceJson(stalled, new Request('https://homeflow.test/api/oauth/token'), 10), null)
  assert.equal(signal.aborted, true)
  let cancelled = false
  const slowBody = new ReadableStream({ cancel() { cancelled = true } })
  assert.equal(await serviceJson({ fetch: async () => new Response(slowBody) },
    new Request('https://homeflow.test/api/oauth/session-introspect'), 10), null)
  assert.equal(cancelled, true)
})
