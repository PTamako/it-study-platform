#!/usr/bin/env node
// Local browser integration tests. All identity/API data below is synthetic;
// this never signs in to, mutates, or proxies the production service.
import assert from 'node:assert/strict'
import { mkdir, writeFile } from 'node:fs/promises'
import { createServer } from 'vite'
import { chromium, webkit } from 'playwright'

const actor = '11111111-1111-4111-8111-111111111111'
const identity = { user_id: actor, household_id: 'test-household', role: 'owner', display_name: '测试学习者' }
const scopes = { scope: 'user', actor_user_id: actor }
const hash = '0123456789abcdef'
const trackRows = ['sg', 'fe'].map(code => ({ id: 'exam-' + code, kind: 'exam', title: code.toUpperCase(), subtitle: '测试题库', question_count: 4000 }))
const question = (i, track = 'exam-fe', section = 'B') => ({
  id: `browser-${track}-${i}`, track_id: track, exam_section: section,
  topic: section === 'B' ? 'FE算法与程序设计' : '基礎理論', question_type: 'single_choice', difficulty: 2,
  source_type: 'generated', media:[{src:'/icon.svg',alt:'示例题图'}], prompt: `配列の要素番号は1から始まる。次の処理を実行した後のtotalを答えよ。\nA ← {2, 4, 6}\ntotal ← 0\nfor (i を 1 から 3 まで 1 ずつ増やす)\n    total ← total + A[i]\nendfor\n（画面表示テスト ${i + 1}）`,
  options: [{ id: 'a', text: '12' }, { id: 'b', text: '10' }, { id: 'c', text: '6' }, { id: 'd', text: '0' }],
  answer: 'a', explanation: '2＋4＋6＝12。中文：将三个元素相加得到12。',
})

async function fixtures(context, state) {
  await context.route('**/api/**', async route => {
    const url = new URL(route.request().url()), path = url.pathname
    let status = 200, data = { ok: true, ...scopes, items: [], next_cursor: null }
    if (path === '/api/homeflow-sso/me') {
      status = state.signedIn ? 200 : 401
      data = state.signedIn ? { identity, ...scopes } : { code: 'UNAUTHENTICATED' }
    } else if (path === '/api/homeflow-sso/status') data = { enabled: true }
    else if (path === '/api/auth/session') data = { authenticated: false, configured: true }
    else if (path === '/api/tracks') data = { items: trackRows }
    else if (path.endsWith('/dashboard')) data = { ...scopes, generated_from: 'test', exam: { attempted_questions: 0, correct_answers: 0, accuracy_percent: null }, practical: { completed_scenarios: 0, average_score: 0 }, language: { mastered_cards: 0, tracked_cards: 10000 }, vocabulary: { saved_terms: 0 }, today: { tasks_completed: 0, tasks_tracked: 4 } }
    else if (path === '/api/questions') data = { items: Array.from({ length: 10 }, (_, i) => question(i, url.searchParams.get('track') || 'exam-fe')), total: 10, has_more: false }
    else if (path === '/api/mock-exam-questions') {
      const track = url.searchParams.get('track') || 'exam-sg', section = track === 'exam-sg' ? 'SG' : url.searchParams.get('section') || 'A'
      const count = section === 'B' ? 20 : 60
      data = { total: count, section, section_counts: section === 'SG' ? { A: 48, B: 12 } : undefined, duration_minutes: section === 'SG' ? 120 : section === 'A' ? 90 : 100, items: Array.from({ length: count }, (_, i) => {
        const q = question(i, track, section === 'SG' ? (i < 48 ? 'A' : 'B') : section)
        delete q.answer; delete q.explanation
        return q
      }) }
    } else if (path.endsWith('/status')) data = { enabled: true, scope: 'user', legacy_access: false }
    else if (path === '/api/fe-question-bank/install') data = { ok: true, inserted: 0 }
    else if (path.endsWith('/logout')) { state.signedIn = false; data = { ok: true } }
    await route.fulfill({ status, contentType: 'application/json', body: JSON.stringify(data) })
  })
  for (const folder of ['language-cards', 'learner-lexicon']) {
    await context.route(`**/${folder}/manifest.json*`, route => route.fulfill({ json: { version: 1, ja: `/${folder}/ja.${hash}.json`, en: `/${folder}/en.${hash}.json` } }))
    await context.route(`**/${folder}/*.${hash}.json*`, route => {
      const language = route.request().url().includes('/ja.') ? 'ja' : 'en'
      const count = folder === 'language-cards' ? 5000 : 3010
      return route.fulfill({ json: { items: Array.from({ length: count }, (_, i) => ({ id: `${language}-fixture-${i}`, language, term: language === 'ja' ? `確認します。${i}` : `Please confirm. ${i}`, meaning_zh: '请确认。', content_type: 'sentence', category: '日常句子', source_type: 'generated', explanation: '浏览器测试用示例', example: '', example_meaning_zh: '', reading: '', highlight_json: '[]', vocabulary_expansion_json: '[]', grammar_expansion_json: '[]' })) } })
    })
  }
}

const out = 'quality-reports/browser'
await mkdir(out, { recursive: true })
const server = await createServer({ logLevel: 'error', server: { host: '127.0.0.1', port: 0, strictPort: false } })
await server.listen()
const base = `http://127.0.0.1:${server.httpServer.address().port}`
const report = { generatedAt: new Date().toISOString(), environment: 'synthetic API fixtures; browser simulation, not physical devices', cases: [] }
const engines = (process.env.BROWSER_ENGINES || 'chromium,webkit').split(',')
try {
  for (const engine of engines) {
    // Optional local binary supports restricted development hosts; CI uses the
    // matching Playwright browsers installed by its standard install command.
    const custom = engine === 'chromium' && process.env.CHROMIUM_LAUNCH_MODULE
      ? (await import(process.env.CHROMIUM_LAUNCH_MODULE)).default : null
    const browser = await (engine === 'webkit' ? webkit : chromium).launch({ headless: true,
      ...(custom ? { executablePath: await custom.executablePath(), args: custom.args } : {}) })
    try {
      const cases = [
        ['desktop', 1440, 1000, false, 'light'], ['iphone-small', 375, 667, true, 'light'],
        ['iphone-dark', 393, 852, true, 'dark'], ['ipad-landscape', 1024, 768, true, 'light'],
        ['ipad-split', 507, 768, true, 'dark'], ['android', 412, 915, true, 'light'],
      ]
      for (const [name, width, height, mobile, colorScheme] of cases) {
        const context = await browser.newContext({ viewport: { width, height }, isMobile: mobile, hasTouch: mobile, colorScheme })
        context.setDefaultTimeout(10000)
        const state = { signedIn: false }
        await fixtures(context, state)
        const page = await context.newPage(), errors = []
        page.on('pageerror', error => errors.push(error.message))
        await page.goto(base)
        await page.getByRole('button', { name: '使用 HomeFlow 登录', exact: true }).waitFor()
        assert.equal(await page.locator('.app-shell').count(), 0, 'private dashboard must stay behind login')
        state.signedIn = true
        await page.reload()
        await page.locator('.app-shell').waitFor()
        await page.getByRole('heading', { name: '学习首页', exact: true }).waitFor()
        const assertWidth = async label => {
          const dimensions = await page.evaluate(() => ({ content: document.documentElement.scrollWidth, screen: innerWidth }))
          assert.ok(dimensions.content <= dimensions.screen + 1, `${engine}/${name}/${label}: page overflows ${JSON.stringify(dimensions)}`)
        }
        await assertWidth('dashboard')
        await page.screenshot({ path: `${out}/${engine}-${name}-home.png`, fullPage: true })
        await page.getByRole('button', { name: '开始练习', exact: true }).click()
        await page.locator('.exam-card').filter({ hasText: 'FE' }).click()
        const filters=page.getByRole('button',{name:/^筛选 ·/})
        await filters.click()
        const filterSheet=page.getByRole('dialog',{name:'练习筛选'})
        await filterSheet.getByRole('combobox',{name:'FE 年度'}).waitFor()
        await filterSheet.getByRole('button',{name:'完成'}).click()
        assert.equal(await filters.evaluate(el=>el===document.activeElement),true)
        await page.getByRole('button', { name: '开始练习（10 题）', exact: true }).click()
        await page.locator('.question-prompt').first().waitFor()
        assert.ok((await page.locator('.question-prompt').first().innerText()).includes('\n'), 'pseudocode line breaks preserved')
        const enlarge=page.getByRole('button',{name:'放大题图：示例题图'})
        await enlarge.click()
        const imageSheet=page.getByRole('dialog',{name:'查看题图'})
        await imageSheet.getByRole('img',{name:'示例题图'}).waitFor()
        await imageSheet.getByRole('button',{name:'关闭'}).click()
        assert.equal(await enlarge.evaluate(el=>el===document.activeElement),true)
        await assertWidth('pseudocode')
        await page.screenshot({ path: `${out}/${engine}-${name}-exam.png`, fullPage: true })
        // The production UI persists an in-progress paper under the verified
        // actor; refresh must not change the questions or the chosen answer.
        await page.getByRole('button', { name: '开始限时模拟', exact: true }).click()
        await page.locator('.mock-exam-active').waitFor()
        await page.locator('.mock-exam-active .question-option').first().click()
        const activeKey = `zhixue:actor:${actor}:zhixue:mock-active-v1`
        const saved = await page.evaluate(key => localStorage.getItem(key), activeKey)
        assert.ok(saved && Object.keys(JSON.parse(saved).answers).length === 1)
        await page.reload()
        await page.locator('.app-shell').waitFor()
        await page.getByRole('button', { name: '开始练习', exact: true }).click()
        await page.locator('.mock-exam-active').waitFor()
        const resumed = await page.evaluate(key => localStorage.getItem(key), activeKey)
        assert.deepEqual(JSON.parse(resumed).questions.map(q => q.id), JSON.parse(saved).questions.map(q => q.id))
        assert.deepEqual(JSON.parse(resumed).answers, JSON.parse(saved).answers)
        await assertWidth('restored-exam')
        assert.deepEqual(errors, [], `${engine}/${name} JavaScript errors`)
        report.cases.push({ engine, browserVersion: browser.version(), name, width, height, colorScheme, loginGate: 'pass', dashboard: 'pass', pseudocode: 'pass', mockRefreshRecovery: 'pass', horizontalOverflow: false, pageErrors: errors })
        await context.close()
        console.log(`PASS ${engine}/${name}: login, layout, pseudocode, actor-scoped exam recovery`)
      }
    } finally { await browser.close() }
  }
} catch (error) {
  console.error(error)
  process.exitCode = 1
} finally {
  await writeFile(`${out}/report.json`, JSON.stringify(report, null, 2) + '\n')
  server.httpServer?.closeAllConnections()
  await server.close()
}
