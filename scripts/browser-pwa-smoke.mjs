#!/usr/bin/env node
// Exercise the actual production bundle and Service Worker. Only the local
// identity/API endpoints are fixtures; this never contacts a production API.
import assert from 'node:assert/strict'
import { mkdir, readFile, writeFile } from 'node:fs/promises'
import { preview } from 'vite'
import { chromium } from 'playwright'

const actor = '11111111-1111-4111-8111-111111111111'
const otherActor = '22222222-2222-4222-8222-222222222222'
const identity = { user_id: actor, household_id: 'test-household', role: 'owner', display_name: 'PWA测试学习者' }
const scope = { scope: 'user', actor_user_id: actor }
const actorKey = key => `zhixue:actor:${actor}:zhixue:${key}`
const out = 'quality-reports/pwa-browser'
await mkdir(out, { recursive: true })
const html = await readFile('dist/index.html', 'utf8').catch(() => { throw Error('Run npm run build before the PWA browser test.') })
assert.doesNotMatch(html, /\/@vite\/client|\/src\/main\.ts/, 'the PWA test must run the production bundle')
const initialWorker = await readFile('dist/sw.js', 'utf8')
const initialVersion = JSON.parse(await readFile('dist/version.json', 'utf8')).version
const entryAssets = [...new Set([...html.matchAll(/(?:src|href)="(\/assets\/[^"?]+\.(?:js|css))"/g)].map(match => match[1]))]
assert.ok(entryAssets.some(path => path.endsWith('.js')) && entryAssets.some(path => path.endsWith('.css')), 'built JS and CSS entries must be present')
const state = { version: initialVersion, worker: initialWorker, apiReads: 0, apiWrites: 0, submitRequests: [], workerRequests: 0 }
const events = { responses: [], pageErrors: [], consoleErrors: [], failedRequests: [], navigations: 0 }
const report = {
  generatedAt: new Date().toISOString(), environment: 'actual dist + Vite preview; Chromium simulation with local synthetic HomeFlow/API data',
  limitations: ['Not physical iPhone/iPad/Android acceptance', 'Not a real HomeFlow login or production network test'],
  entryAssets, cases: [],
}
const reply = (res, data, status = 200, type = 'application/json') => {
  res.writeHead(status, { 'content-type': type, 'cache-control': 'no-store' })
  res.end(typeof data === 'string' ? data : JSON.stringify(data))
}
const question = (i, track, section) => ({
  id: `pwa-${track}-${i}`, track_id: track, exam_section: section,
  topic: '基礎理論', question_type: 'single_choice', difficulty: 'basic', source_type: 'generated',
  prompt: `PWA 保存テスト ${i + 1}。2 と 3 の合計はどれか。`,
  options: [{ id: 'a', text: '5' }, { id: 'b', text: '4' }, { id: 'c', text: '6' }, { id: 'd', text: '7' }],
})
// Serve fixtures at the HTTP server, so requests still pass through the real
// Service Worker. Playwright route interception would hide this boundary.
// Keep this same-origin fixture server free of Vite's development CORS policy:
// its default Vary: Origin would distinguish precache fetches from module loads.
const server = await preview({ logLevel: 'error', preview: { host: '127.0.0.1', port: 0, strictPort: false, cors: false }, plugins: [{
  name: 'local-pwa-api-fixtures',
  configurePreviewServer(server) {
    server.middlewares.use((req, res, next) => {
      const url = new URL(req.url, 'http://localhost'), path = url.pathname
      if (path === '/sw.js') { state.workerRequests++; return reply(res, state.worker, 200, 'text/javascript') }
      if (path === '/version.json') return reply(res, { version: state.version })
      if (!path.startsWith('/api/')) return next()
      if (path === '/api/pwa-personal-probe') {
        if (req.method === 'GET') state.apiReads++; else state.apiWrites++
        return reply(res, { ...scope, read: state.apiReads, write: state.apiWrites, private_fixture: 'never-cache-this' })
      }
      if (path === '/api/homeflow-study/exams/mock/submit' || path === '/api/mock-exam/submit') {
        let body = ''
        req.on('data', chunk => { body += chunk })
        req.on('end', () => {
          state.submitRequests.push({ actor: req.headers['x-zhixue-expected-actor'], body: JSON.parse(body) })
          // A missing receipt must leave the actor's exact queue intact.
          reply(res, { code: 'TEMPORARILY_UNAVAILABLE', error: 'PWA测试：未生成云端回执', ...scope }, 503)
        })
        return
      }
      let data = { ok: true, ...scope, items: [], next_cursor: null }
      if (path === '/api/homeflow-sso/me') data = { identity, ...scope }
      else if (path === '/api/auth/session') data = { authenticated: false, configured: true }
      else if (path.endsWith('/status')) data = { enabled: true, ...scope, legacy_access: false }
      else if (path === '/api/tracks') data = { items: ['sg', 'fe'].map(code => ({ id: 'exam-' + code, kind: 'exam', title: code.toUpperCase(), subtitle: 'PWA测试题库', question_count: 4000 })) }
      else if (path.endsWith('/dashboard')) data = { ...scope, exam: { attempted_questions: 0, correct_answers: 0, accuracy_percent: null }, practical: { completed_scenarios: 0, average_score: 0 }, language: { mastered_cards: 0, tracked_cards: 10000 }, vocabulary: { saved_terms: 0 }, today: { tasks_completed: 0, tasks_tracked: 4 } }
      else if (path === '/api/mock-exam-questions') {
        const track = url.searchParams.get('track') || 'exam-sg', section = track === 'exam-sg' ? 'SG' : url.searchParams.get('section') || 'A'
        const count = section === 'B' ? 20 : 60
        data = { total: count, section, section_counts: section === 'SG' ? { A: 48, B: 12 } : undefined, duration_minutes: section === 'SG' ? 120 : section === 'A' ? 90 : 100,
          items: Array.from({ length: count }, (_, i) => question(i, track, section === 'SG' ? i < 48 ? 'A' : 'B' : section)) }
      }
      reply(res, data)
    })
  },
}] })
const base = `http://127.0.0.1:${server.httpServer.address().port}`
let browser, context, page
const check = async (name, fn) => {
  const result = { name, status: 'running' }
  report.cases.push(result)
  try { await fn(); result.status = 'passed'; console.log(`PASS PWA: ${name}`) }
  catch (error) { result.status = 'failed'; result.error = error.message; throw error }
}
const storage = keys => page.evaluate(keys => Object.fromEntries(keys.map(key => [key, localStorage.getItem(key)])), keys)
const cachePaths = () => page.evaluate(async () => {
  const rows = []
  for (const name of await caches.keys()) {
    for (const request of await (await caches.open(name)).keys()) rows.push({ cache: name, path: new URL(request.url).pathname })
  }
  return rows
})
try {
  const custom = process.env.CHROMIUM_LAUNCH_MODULE ? (await import(process.env.CHROMIUM_LAUNCH_MODULE)).default : null
  browser = await chromium.launch({ headless: true, ...(custom ? { executablePath: await custom.executablePath(), args: custom.args } : {}) })
  report.browserVersion = browser.version()
  context = await browser.newContext({ viewport: { width: 393, height: 852 }, isMobile: true, hasTouch: true, serviceWorkers: 'allow' })
  context.setDefaultTimeout(15000)
  // Font-provider availability is unrelated to the local cache lifecycle.
  // All same-origin API and static requests still cross the real HTTP/SW path.
  await context.route('https://fonts.googleapis.com/**', route => route.fulfill({ contentType: 'text/css', body: '' }))
  page = await context.newPage()
  page.on('pageerror', error => events.pageErrors.push(error.message))
  page.on('console', message => { if (message.type() === 'error') events.consoleErrors.push(message.text()) })
  page.on('requestfailed', request => events.failedRequests.push({ path: new URL(request.url()).pathname, error: request.failure()?.errorText }))
  page.on('framenavigated', frame => { if (frame === page.mainFrame()) events.navigations++ })
  page.on('response', response => events.responses.push({ path: new URL(response.url()).pathname, status: response.status(), fromServiceWorker: response.fromServiceWorker() }))
  const devtools = await context.newCDPSession(page)
  await devtools.send('Network.enable')

  await check('production worker installs and controls the first visit', async () => {
    await page.goto(base)
    await page.locator('.app-shell').waitFor()
    await page.waitForFunction(() => Boolean(navigator.serviceWorker.controller))
    assert.ok(state.workerRequests > 0, 'served the actual production sw.js')
    assert.equal(await page.evaluate(async () => (await navigator.serviceWorker.getRegistration()).active.state), 'activated')
  })

  await check('first-visit offline reload restores shell and built JS/CSS without the HTTP cache', async () => {
    // HTTP memory/disk cache is not PWA evidence. Clear it before disconnecting
    // so a script loaded before the first SW claimed the page cannot mask gaps.
    await devtools.send('Network.clearBrowserCache')
    await context.setOffline(true)
    const start = events.responses.length
    const response = await page.reload({ waitUntil: 'domcontentloaded' })
    assert.equal(response.status(), 200)
    assert.equal(response.fromServiceWorker(), true)
    await page.locator('.auth-screen').waitFor()
    await page.locator('.auth-screen .legacy-recovery').waitFor()
    await page.getByTestId('offline-login-notice').waitFor()
    assert.equal(await page.locator('.app-shell').count(), 0, 'offline shell must not bypass the identity gate')
    const cached = await cachePaths()
    for (const asset of entryAssets) {
      assert.ok(cached.some(item => item.path === asset), `${asset} must be cached on the first installation`)
      assert.ok(events.responses.slice(start).some(item => item.path === asset && item.status === 200 && item.fromServiceWorker), `${asset} must actually load from the SW offline`)
    }
    assert.deepEqual(events.pageErrors, [], 'offline shell must run without missing-module errors')
    await page.screenshot({ path: `${out}/first-offline-login-gate.png`, fullPage: true })
    await context.setOffline(false)
    await page.reload()
    await page.locator('.app-shell').waitFor()
  })

  await check('personal API GET/POST and timestamped version probes never enter Cache Storage', async () => {
    const receipts = await page.evaluate(async () => {
      const results = []
      for (let i = 0; i < 2; i++) results.push(await (await fetch('/api/pwa-personal-probe', { cache: 'no-store' })).json())
      results.push(await (await fetch('/api/pwa-personal-probe', { method: 'POST', headers: { 'content-type': 'application/json' }, body: '{}' })).json())
      await fetch('/version.json?ts=pwa-cache-boundary', { cache: 'no-store' })
      return results
    })
    assert.deepEqual(receipts.map(row => row.read), [1, 2, 2])
    assert.equal(receipts[2].write, 1)
    await context.setOffline(true)
    assert.equal(await page.evaluate(async () => {
      try { await fetch('/api/pwa-personal-probe', { cache: 'no-store' }); return 'unexpected-cached-response' }
      catch { return 'network-unavailable' }
    }), 'network-unavailable')
    await context.setOffline(false)
    assert.ok((await cachePaths()).every(item => !item.path.startsWith('/api/') && item.path !== '/version.json'))
  })

  const activeKey = actorKey('mock-active-v1'), pendingKey = actorKey('mock-pending-v1'), reviewKey = actorKey('mock-review-v1')
  const preservedKeys = [
    `zhixue:actor:${otherActor}:zhixue:mock-pending-v1`,
    `zhixue:actor:${otherActor}:zhixue:saved-words`, 'zhixue:exam-records',
  ]
  let preserved, activeSnapshot, pendingSnapshot
  await check('published-version notice does not auto-reload or lose an active actor exam', async () => {
    await page.getByRole('button', { name: '开始练习', exact: true }).click()
    await page.locator('.exam-card').filter({ hasText: 'FE' }).click()
    await page.getByRole('button', { name: '开始限时模拟', exact: true }).click()
    await page.locator('.mock-exam-active').waitFor()
    await page.locator('.mock-exam-active .question-option').first().click()
    activeSnapshot = await storage([activeKey])
    assert.equal(Object.keys(JSON.parse(activeSnapshot[activeKey]).answers).length, 1)
    await page.evaluate(keys => keys.forEach((key, index) => localStorage.setItem(key, JSON.stringify({ original_owner: true, fixture: index }))), preservedKeys)
    preserved = await storage(preservedKeys)
    const before = events.navigations
    state.version = `${initialVersion}-pwa-next-release`
    await page.evaluate(() => window.dispatchEvent(new Event('online')))
    await page.getByRole('button', { name: '更新并刷新', exact: true }).waitFor()
    assert.equal(events.navigations, before, 'the notice must await the learner rather than reload')
    assert.deepEqual(await storage([activeKey]), activeSnapshot)
    assert.deepEqual(await storage(preservedKeys), preserved)
    await page.screenshot({ path: `${out}/update-active-exam.png`, fullPage: true })
    await Promise.all([page.waitForEvent('load'), page.getByRole('button', { name: '更新并刷新', exact: true }).click()])
    await page.locator('.app-shell').waitFor()
    await page.getByRole('button', { name: '开始练习', exact: true }).click()
    await page.locator('.mock-exam-active').waitFor()
    assert.deepEqual(await storage([activeKey]), activeSnapshot)
    assert.deepEqual(await storage(preservedKeys), preserved)
  })

  await check('an actual service-worker upgrade keeps the original pending submission and owner caches', async () => {
    await page.getByRole('button', { name: '交卷并查看结果', exact: true }).click()
    await page.getByRole('button', { name: '重试同步', exact: true }).waitFor()
    pendingSnapshot = await storage([pendingKey, reviewKey])
    assert.ok(pendingSnapshot[pendingKey] && pendingSnapshot[reviewKey], 'the failed cloud receipt must retain the queued exam')
    const pending = JSON.parse(pendingSnapshot[pendingKey])
    assert.equal(pending.answers[0].answer, 'a')
    assert.equal(await page.evaluate(key => localStorage.getItem(key), activeKey), null, 'submission moves active work to the retry queue')
    await page.evaluate(async () => {
      const obsolete = await caches.open('zhixue-app-obsolete-browser-fixture')
      await obsolete.put('/obsolete-pwa-test', new Response('old static asset'))
      const unrelated = await caches.open('another-app-browser-fixture')
      await unrelated.put('/unrelated-pwa-test', new Response('preserve unrelated origin cache'))
    })
    // Simulate a release with a new static cache key using the exact deployed
    // worker source. No app code, registration callback, or caches are mocked.
    assert.match(initialWorker, /const CACHE_NAME = '[^']+'/)
    state.worker = initialWorker.replace(/const CACHE_NAME = '([^']+)'/, "const CACHE_NAME = '$1-browser-release-2'")
    const before = events.navigations
    await page.evaluate(async () => {
      const registration = await navigator.serviceWorker.getRegistration()
      const changed = new Promise((resolve, reject) => {
        const timeout = setTimeout(() => reject(Error('Service Worker did not take over the update')), 20000)
        navigator.serviceWorker.addEventListener('controllerchange', () => { clearTimeout(timeout); resolve() }, { once: true })
      })
      await registration.update()
      await changed
    })
    // controllerchange can precede completion of activate.waitUntil(). The
    // cache cleanup contract applies when the new worker is fully activated.
    await page.waitForFunction(() => navigator.serviceWorker.controller?.state === 'activated')
    await page.getByRole('button', { name: '更新并刷新', exact: true }).waitFor()
    assert.equal(events.navigations, before)
    assert.deepEqual(await storage([pendingKey, reviewKey]), pendingSnapshot)
    assert.deepEqual(await storage(preservedKeys), preserved)
    const names = await page.evaluate(() => caches.keys())
    assert.ok(names.some(name => name.endsWith('-browser-release-2')))
    assert.ok(!names.includes('zhixue-app-obsolete-browser-fixture'), 'obsolete static cache removed by real activate handler')
    assert.ok(names.includes('another-app-browser-fixture'), 'unrelated caches remain')
    await Promise.all([page.waitForEvent('load'), page.getByRole('button', { name: '更新并刷新', exact: true }).click()])
    await page.locator('.app-shell').waitFor()
    await page.getByRole('button', { name: '开始练习', exact: true }).click()
    await page.getByRole('button', { name: '重试同步', exact: true }).waitFor()
    assert.deepEqual(await storage([pendingKey, reviewKey]), pendingSnapshot)
    assert.deepEqual(await storage(preservedKeys), preserved)
    assert.ok(state.submitRequests.length >= 2, 'reload retries the original queued submission')
    for (const request of state.submitRequests) {
      assert.equal(request.actor, actor)
      assert.equal(request.body.expected_user_id, actor)
      assert.equal(request.body.submission_id, pending.submission_id, 'retries must not invent a second submission')
      assert.deepEqual(request.body.answers, pending.answers)
    }
    await page.screenshot({ path: `${out}/updated-pending-exam.png`, fullPage: true })
  })

  await check('the upgraded worker can reopen offline while keeping the queued actor data', async () => {
    await devtools.send('Network.clearBrowserCache')
    await context.setOffline(true)
    const start = events.responses.length
    const response = await page.reload({ waitUntil: 'domcontentloaded' })
    assert.equal(response.fromServiceWorker(), true)
    await page.locator('.auth-screen .legacy-recovery').waitFor()
    await page.getByTestId('offline-login-notice').waitFor()
    assert.equal(await page.locator('.app-shell').count(), 0)
    for (const asset of entryAssets) assert.ok(events.responses.slice(start).some(row => row.path === asset && row.status === 200 && row.fromServiceWorker), `${asset} survives a cache-version change`)
    assert.deepEqual(await storage([pendingKey, reviewKey]), pendingSnapshot)
    assert.deepEqual(await storage(preservedKeys), preserved)
    assert.ok((await cachePaths()).every(item => !item.path.startsWith('/api/') && item.path !== '/version.json'))
    assert.deepEqual(events.pageErrors, [])
  })
  report.status = 'passed'
} catch (error) {
  report.status = 'failed'
  report.error = error.stack || error.message
  console.error(error)
  if (page) {
    await page.screenshot({ path: `${out}/failure.png`, fullPage: true }).catch(() => {})
    report.failureCacheEntries = await page.evaluate(async () => {
      const rows = []
      for (const name of await caches.keys()) {
        const cache = await caches.open(name)
        for (const request of await cache.keys()) {
          const response = await cache.match(request)
          rows.push({ cache: name, path: new URL(request.url).pathname, requestHeaders: [...request.headers], headers: [...response.headers] })
        }
      }
      return rows
    }).catch(() => [])
  }
  process.exitCode = 1
} finally {
  report.observations = { apiReads: state.apiReads, apiWrites: state.apiWrites, submissionAttempts: state.submitRequests.length, workerRequests: state.workerRequests, pageErrors: events.pageErrors, consoleErrors: events.consoleErrors, failedRequests: events.failedRequests }
  report.responses = events.responses
  await writeFile(`${out}/report.json`, JSON.stringify(report, null, 2) + '\n')
  await context?.close()
  await browser?.close()
  server.httpServer?.closeAllConnections()
  await server.close()
}
