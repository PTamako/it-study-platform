import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { runInNewContext } from 'node:vm'

const source = readFileSync(new URL('../public/sw.js', import.meta.url), 'utf8')
const origin = 'https://study.example'
const basic = (body, type, status = 200, cacheControl = '') => {
  const response = new Response(body, { status, headers: { 'content-type': type, 'cache-control': cacheControl } })
  Object.defineProperty(response, 'type', { value: 'basic' })
  response.clone = () => basic(body, type, status, cacheControl)
  return response
}
const html = `<html><script type="module" src="/assets/app-new.js"></script>
<link rel="stylesheet" href="/assets/app-new.css">
<link rel="modulepreload" href="/assets/shared-new.js">
<link href="https://external.example/assets/foreign.js"><link href="/api/private.js">
<link rel="icon" href="/icon-192.png"></html>`
function runtime({ brokenAsset = false, noStore = false } = {}) {
  const handlers = {}, entries = new Map([['/', basic('<html>old working app</html>', 'text/html')]])
  const requests = [], lifecycle = { skipWaiting: 0 }
  const path = request => new URL(typeof request === 'string' ? request : request.url, origin).pathname
  const cache = {
    match: async request => entries.get(path(request)),
    put: async (request, response) => { entries.set(path(request), response) },
  }
  runInNewContext(source, {
    URL, Request, Response,
    self: { location: { origin }, addEventListener: (name, fn) => { handlers[name] = fn },
      skipWaiting: async () => { lifecycle.skipWaiting++ } },
    caches: { open: async () => cache, match: request => cache.match(request) },
    fetch: async request => {
      const url = path(request)
      requests.push(url)
      if (url === '/') return basic(html, 'text/html')
      if (url === '/assets/app-new.css') return basic('body{color:blue}', 'text/css')
      if (url === '/assets/app-new.js') return brokenAsset
        ? basic('<html>SPA fallback</html>', 'text/html')
        : basic('export const ready=true', 'text/javascript', 200, noStore ? 'no-store' : '')
      if (url === '/assets/shared-new.js') return basic('export const shared=true', 'application/javascript')
      // Optional icons are intentionally absent: valid entry files are enough.
      throw Error('optional asset unavailable')
    },
  })
  return { handlers, entries, requests, lifecycle }
}

test('first PWA install saves the exact HTML entries before skipWaiting; optional icons can fail', async () => {
  const runtimeState = runtime()
  let installed
  runtimeState.handlers.install({ waitUntil: promise => { installed = promise } })
  await installed
  assert.equal(runtimeState.lifecycle.skipWaiting, 1)
  for (const path of ['/assets/app-new.js', '/assets/app-new.css', '/assets/shared-new.js']) assert.ok(runtimeState.entries.has(path), path)
  assert.equal(await runtimeState.entries.get('/').text(), html)
  assert.ok(!runtimeState.requests.includes('/assets/foreign.js'))
  assert.ok(!runtimeState.requests.includes('/api/private.js'))
})

for (const option of ['brokenAsset', 'noStore']) {
  test(`failed ${option} install preserves the previously usable shell and does not claim clients`, async () => {
    const runtimeState = runtime({ [option]: true })
    let installed
    runtimeState.handlers.install({ waitUntil: promise => { installed = promise } })
    await assert.rejects(installed, /Invalid app entry/)
    assert.equal(runtimeState.lifecycle.skipWaiting, 0)
    assert.equal(await runtimeState.entries.get('/').text(), '<html>old working app</html>')
  })
}

test('an incomplete new online release cannot overwrite the last complete offline document', async () => {
  const runtimeState = runtime({ brokenAsset: true })
  const pending = []
  let response
  runtimeState.handlers.fetch({
    request: { url: origin + '/', method: 'GET', mode: 'navigate' },
    waitUntil: task => pending.push(task), respondWith: task => { response = task },
  })
  assert.equal(await (await response).text(), html, 'online navigation still receives its network response')
  await Promise.all(pending)
  assert.equal(await runtimeState.entries.get('/').text(), '<html>old working app</html>')
  assert.equal(runtimeState.lifecycle.skipWaiting, 0)
})
