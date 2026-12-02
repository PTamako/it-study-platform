#!/usr/bin/env node
// Local browser integration tests. All identity/API data below is synthetic;
// this never signs in to, mutates, or proxies the production service.
import assert from 'node:assert/strict'
import { mkdir, writeFile } from 'node:fs/promises'
import { preview } from 'vite'
import { chromium, webkit } from 'playwright'

const actor = '11111111-1111-4111-8111-111111111111'
const identity = { user_id: actor, household_id: 'test-household', role: 'owner', display_name: '测试学习者' }
const scopes = { scope: 'user', actor_user_id: actor }
const hash = '0123456789abcdef'
const wordSamples = {
  ja: [['確認','かくにん','确认'],['実施','じっし','实施'],['相談','そうだん','商量'],['連絡','れんらく','联系'],['準備','じゅんび','准备']],
  en: [['confirm','','确认'],['schedule','','日程'],['project','','项目'],['report','','报告'],['request','','请求']],
}
const trackRows = ['sg', 'fe'].map(code => ({ id: 'exam-' + code, kind: 'exam', title: code.toUpperCase(), subtitle: '测试题库', question_count: 4000 }))
const question = (i, track = 'exam-fe', section = 'B') => ({
  id: `browser-${track}-${i}`, track_id: track, exam_section: section,
  topic: section === 'B' ? 'FE算法与程序设计' : '基礎理論', question_type: 'single_choice', difficulty: 2,
  source_type: 'generated', prompt: `配列の要素番号は1から始まる。次の処理を実行した後のtotalを答えよ。\nA ← {2, 4, 6}\ntotal ← 0\nfor (i を 1 から 3 まで 1 ずつ増やす)\n    total ← total + A[i]\nendfor\n（画面表示テスト ${i + 1}）`,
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
    else if (path.endsWith('/exams/attempts')) data = { ok: true, ...scopes, attempt_id: route.request().postDataJSON().attempt_id }
    else if (path === '/api/translate-explanation') data = { translation: '将三个元素相加得到12。' }
    else if (path === '/api/dictionary') data = { items: [{ term: 'TCP', language: 'en', en: 'Transmission Control Protocol', zh: '传输控制协议：提供可靠、有序的字节流。', ja: '伝送制御プロトコル', technical: true, source: 'synthetic browser fixture' }] }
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
      if (folder === 'learner-lexicon') return route.fulfill({ json: { items: Array.from({ length: count }, (_, i) => ({
        id: `${language}-word-fixture-${i}`, language, term: wordSamples[language][i]?.[0] || `fixture${i}`,
        reading: wordSamples[language][i]?.[1] || '', meaning_zh: wordSamples[language][i]?.[2] || '测试词条',
        explanation: '主题浏览器测试用词条。', category: '实用词汇', source_type: 'generated',
        example: '', example_meaning_zh: '', content_type: 'word',
      })) } })
      return route.fulfill({ json: { items: Array.from({ length: count }, (_, i) => ({ id: `${language}-fixture-${i}`, language, term: language === 'ja' ? `確認します。${i}` : `Please confirm. ${i}`, meaning_zh: '请确认。', content_type: folder === 'language-cards' ? 'sentence' : 'word', category: folder === 'language-cards' ? '日常句子' : '实用词汇', source_type: 'generated', explanation: '浏览器测试用示例', example: '', example_meaning_zh: '', reading: '', highlight_json: '[]', vocabulary_expansion_json: '[]', grammar_expansion_json: '[]' })) } })
    })
  }
}

const out = 'quality-reports/theme'
await mkdir(out, { recursive: true })
// Test the immutable production bundle; live source edits must not trigger a
// development HMR reload in the middle of an answer or handwriting assertion.
const server = await preview({ logLevel: 'error', build: { outDir: process.env.THEME_DIST_DIR || 'dist' },
  preview: { host: '127.0.0.1', port: 0, strictPort: false } })
const base = `http://127.0.0.1:${server.httpServer.address().port}`
const report = { generatedAt: new Date().toISOString(), environment: 'local production bundle, synthetic API; service workers blocked (separate PWA suite); browser simulation, not physical iPhone/iPad/Pencil', cases: [] }

// WCAG relative luminance, computed from rendered CSS rather than token strings.
const luminance = rgb => rgb.map(c => { c /= 255; return c <= .04045 ? c / 12.92 : ((c + .055) / 1.055) ** 2.4 }).reduce((sum, c, i) => sum + c * [.2126, .7152, .0722][i], 0)
async function checkContrast(locator, label, observations, minimum = 4.5) {
  await locator.first().waitFor()
  const colors = await locator.first().evaluate(el => {
    const parse = value => (value.match(/[\d.]+/g) || []).map(Number)
    let node = el, background = [255,255,255]
    // Tested samples have opaque surfaces. Skip transparent descendants to
    // obtain the painted ancestor, including inputs inside search cards.
    while (node) {
      const color = parse(getComputedStyle(node).backgroundColor)
      if (color.length === 3 || color[3] === 1) { background = color.slice(0,3); break }
      node = node.parentElement
    }
    return { color: parse(getComputedStyle(el).color).slice(0,3), background }
  })
  const a = luminance(colors.color), b = luminance(colors.background)
  const ratio = (Math.max(a,b)+.05)/(Math.min(a,b)+.05)
  observations.push({ label, ...colors, contrast: +ratio.toFixed(2) })
  assert.ok(ratio >= minimum, `${label}: text contrast ${ratio.toFixed(2)} < ${minimum}: ${JSON.stringify(colors)}`)
}
async function navigate(page, title) {
  const sidebar = page.locator('.sidebar .nav-item').filter({ hasText: title })
  if (await sidebar.isVisible()) await sidebar.click()
  else {
    await page.getByRole('button', { name: '打开菜单', exact: true }).click()
    await page.locator('.mobile-nav').getByRole('button', {name:title, exact:true}).click()
  }
  await page.getByRole('heading', {name:title === '首页' ? '学习首页' : title, exact:true}).waitFor()
  await page.waitForFunction(()=>scrollY===0)
}
async function checkWidth(page, label) {
  const size = await page.evaluate(() => ({ content: document.documentElement.scrollWidth, screen: innerWidth }))
  assert.ok(size.content <= size.screen + 1, `${label}: horizontal overflow ${JSON.stringify(size)}`)
}
const engines = (process.env.BROWSER_ENGINES || 'chromium,webkit').split(',')
try {
  for (const engine of engines) {
    const custom = engine === 'chromium' && process.env.CHROMIUM_LAUNCH_MODULE
      ? (await import(process.env.CHROMIUM_LAUNCH_MODULE)).default : null
    const browser = await (engine === 'webkit' ? webkit : chromium).launch({ headless: true,
      ...(custom ? { executablePath: await custom.executablePath(), args: custom.args } : {}) })
    try {
      for (const [name,width,height,mobile,colorScheme] of [
        ['desktop-dark',1440,1000,false,'dark'], ['desktop-light',1440,1000,false,'light'],
        ['iphone-dark',393,852,true,'dark'], ['iphone-light',375,667,true,'light'],
        ['ipad-landscape-dark',1024,768,true,'dark'], ['ipad-split-dark',507,768,true,'dark'],
      ]) {
        const context = await browser.newContext({ viewport:{width,height}, isMobile:mobile, hasTouch:mobile, colorScheme, serviceWorkers:'block' })
        context.setDefaultTimeout(15000)
        const state = { signedIn:false }, observations = [], page = await context.newPage(), errors = [], chunks = []
        await fixtures(context,state)
        page.on('pageerror',error=>errors.push(error.message))
        page.on('request', request => { if (/advanced-language-cards/.test(request.url())) chunks.push(request.url()) })
        const screenshot = async label => {
          await page.evaluate(()=>scrollTo({top:0,behavior:'instant'}))
          return page.screenshot({path:`${out}/${engine}-${name}-${label}.png`,fullPage:!['japanese','english'].includes(label)})
        }
        await page.goto(base)
        await page.getByRole('button',{name:'使用 HomeFlow 登录',exact:true}).waitFor()
        assert.equal(chunks.length,0,'login shell must not load the two large lesson modules')
        assert.equal(await page.locator('.app-shell').count(),0)
        const scheme = await page.evaluate(() => getComputedStyle(document.documentElement).colorScheme)
        assert.equal(scheme,colorScheme,'system theme must apply before login')
        const toolbar = await page.evaluate(() => Array.from(document.querySelectorAll('meta[name="theme-color"]'))
          .find(meta => matchMedia(meta.getAttribute('media') || 'all').matches)?.getAttribute('content'))
        assert.equal(toolbar,colorScheme==='dark'?'#101623':'#f7f8fc','browser toolbar theme follows the same preference')
        await checkContrast(page.locator('.hf-description'),'HomeFlow login description',observations)
        await checkContrast(page.locator('.hf-primary'),'HomeFlow login button',observations)
        await page.locator('.legacy-recovery>summary').click()
        await checkContrast(page.locator('.auth-label'),'legacy recovery label',observations)
        await checkContrast(page.locator('.auth-input'),'legacy password input',observations)
        await checkWidth(page,'login'); await screenshot('login')
        state.signedIn=true; await page.reload()
        await page.getByRole('heading',{name:'学习首页',exact:true}).waitFor()
        await page.waitForFunction(() => document.querySelector('.app-shell'))
        const bg = await page.evaluate(()=>getComputedStyle(document.body).backgroundColor)
        if (colorScheme==='dark') assert.equal(bg,'rgb(16, 22, 35)','dark media must change actual page pixels')
        await checkContrast(page.locator('.welcome-subtitle'),'home secondary text',observations)
        await checkContrast(page.locator('.module-card h3'),'home module title',observations)
        await checkContrast(page.locator('.module-card>p'),'home module subtitle',observations)
        await checkContrast(page.locator('.curve-empty-state strong'),'empty chart label',observations)
        await checkContrast(page.locator('.progress-title>b'),'daily progress percentage',observations)
        await checkContrast(page.locator('.primary-button'),'primary call to action',observations)
        await checkWidth(page,'home'); await screenshot('home')
        await navigate(page,'考试备考')
        await page.locator('.exam-card').filter({hasText:'FE'}).click()
        await page.getByRole('button',{name:'开始练习（10 题）',exact:true}).click()
        await page.locator('.question-prompt').first().waitFor()
        assert.ok((await page.locator('.question-prompt').first().innerText()).includes('\n'))
        await checkContrast(page.locator('.question-prompt'),'pseudocode text',observations)
        await checkContrast(page.locator('.question-option strong'),'answer text',observations)
        await page.locator('.question-option').first().click()
        await checkContrast(page.locator('.question-option.selected strong'),'selected answer text',observations)
        await page.getByRole('button',{name:'提交答案',exact:false}).click()
        await page.locator('.answer-explanation.right').waitFor()
        assert.equal(await page.locator('.question-option.correct').evaluate(el=>getComputedStyle(el).opacity),'1','submitted answer content must remain readable')
        await checkContrast(page.locator('.question-option.correct strong'),'submitted answer text',observations)
        await checkContrast(page.locator('.answer-explanation.right>strong'),'correct answer label',observations)
        await checkContrast(page.locator('.answer-explanation.right p'),'correct answer explanation',observations)
        if(colorScheme==='dark') assert.equal(await page.locator('.answer-explanation.right').evaluate(el=>getComputedStyle(el).backgroundColor),'rgb(27, 59, 51)','correct feedback must retain green state')
        let canvasPreserved = null
        if (width>=700 && !mobile) {
          await page.getByRole('button',{name:'草稿白板',exact:true}).click()
          const canvas=page.locator('.scratch-drawing-canvas')
          await canvas.scrollIntoViewIfNeeded()
          const box=await canvas.boundingBox()
          await page.mouse.move(box.x+30,box.y+30); await page.mouse.down()
          await page.mouse.move(box.x+180,box.y+90,{steps:8}); await page.mouse.up()
          const before=await canvas.evaluate(el=>el.toDataURL())
          assert.ok(await canvas.evaluate(el=>{ const data=el.getContext('2d').getImageData(0,0,el.width,el.height).data; return data.some((value,index)=>index%4===3&&value>0) }), 'a real mouse stroke must be painted')
          const storage=await page.evaluate(()=>JSON.stringify(localStorage))
          await page.emulateMedia({colorScheme:colorScheme==='dark'?'light':'dark'})
          await page.emulateMedia({colorScheme})
          assert.equal(await canvas.evaluate(el=>el.toDataURL()),before,'appearance changes must retain handwritten strokes')
          assert.equal(await page.evaluate(()=>JSON.stringify(localStorage)),storage,'appearance changes must not change study storage')
          const style=await canvas.evaluate(el=>({background:getComputedStyle(el).backgroundColor,filter:getComputedStyle(el).filter}))
          assert.equal(style.background,'rgb(255, 255, 255)');assert.equal(style.filter,'none')
          canvasPreserved=true
        }
        await checkWidth(page,'exam'); await screenshot('exam-correct')
        await page.getByRole('button',{name:'下一题',exact:false}).click()
        await page.locator('.question-option').nth(1).click()
        await page.getByRole('button',{name:'提交答案',exact:false}).click()
        await page.locator('.answer-explanation:not(.right)').waitFor()
        await checkContrast(page.locator('.answer-explanation:not(.right)>strong'),'incorrect answer label',observations)
        if(colorScheme==='dark') assert.equal(await page.locator('.answer-explanation:not(.right)').evaluate(el=>getComputedStyle(el).backgroundColor),'rgb(69, 41, 52)')
        await navigate(page,'语言学习')
        await page.waitForFunction(()=>document.querySelector('.language-progress')?.textContent.includes('5072'))
        await page.waitForFunction(()=>document.querySelectorAll('[aria-label="每日实用日语词汇"] .language-study-card').length===5)
        await checkContrast(page.locator('.language-meaning'),'Japanese translation',observations)
        await checkContrast(page.locator('.language-explanation'),'Japanese explanation',observations)
        await checkContrast(page.locator('.language-reading'),'Japanese reading',observations)
        await checkContrast(page.locator('.language-source'),'lesson source/progress label',observations)
        await checkContrast(page.locator('.language-choice button.chosen span'),'selected language',observations)
        await checkWidth(page,'Japanese');await screenshot('japanese')
        await page.locator('.language-choice').getByRole('button',{name:/English/}).click()
        await page.waitForFunction(()=>document.querySelector('.language-banner')?.classList.contains('english')&&document.querySelector('.language-progress')?.textContent.includes('5072'))
        await page.waitForFunction(()=>document.querySelectorAll('[aria-label="每日 TOEIC 商务词汇"] .language-study-card').length===5)
        await checkContrast(page.locator('.language-meaning'),'English translation',observations)
        await checkWidth(page,'English');await screenshot('english')
        assert.equal(new Set(chunks.map(url=>new URL(url).pathname)).size,2,'exactly two shared lesson chunks are requested after sign-in')
        await navigate(page,'词典与 IT 术语')
        await page.getByRole('button',{name:'IT 术语（离线）',exact:true}).click()
        await page.locator('.search-box input').fill('TCP')
        await page.locator('.dictionary-search-button').click()
        await page.locator('.dictionary-card').first().waitFor()
        await checkContrast(page.locator('.search-box input'),'dictionary input',observations)
        await checkContrast(page.locator('.dictionary-card h3'),'dictionary headword',observations)
        await checkContrast(page.locator('.dictionary-translation-zh, .lexical-translation-row p').first(),'dictionary definition',observations)
        await checkWidth(page,'dictionary');await screenshot('dictionary')
        await navigate(page,'考试备考')
        assert.ok((await page.locator('.question-topline').first().innerText()).includes('第 2 / 10 题'),'module navigation retains question position')
        await page.locator('.answer-explanation:not(.right)').waitFor()
        if (!mobile) {
          await page.evaluate(()=>scrollTo({top:400,behavior:'instant'}))
          const position=await page.evaluate(()=>scrollY)
          assert.ok(position>0)
          await page.locator('.sidebar .nav-item').filter({hasText:'考试备考'}).click()
          assert.equal(await page.evaluate(()=>scrollY),position,'same-module navigation retains reading position')
          await page.locator('.answer-explanation:not(.right)').waitFor()
        }
        assert.deepEqual(errors,[],`${engine}/${name}: page errors`)
        report.cases.push({engine,browserVersion:browser.version(),name,width,height,colorScheme,canvasPreserved,
          login:'pass',home:'pass',examStates:'pass',Japanese:'pass',English:'pass',dictionary:'pass',lazyChunks:2,
          horizontalOverflow:false,moduleNavigation:'pass (top on change, retained answers)',pageErrors:errors,contrast:observations})
        await context.close()
        console.log(`PASS ${engine}/${name}: theme, login, exam feedback, languages, dictionary, contrast${canvasPreserved?', canvas persistence':''}`)
      }
    }finally{await browser.close()}
  }
}catch(error){console.error(error);process.exitCode=1}
finally{
  await writeFile(`${out}/report.json`,JSON.stringify(report,null,2)+'\n')
  server.httpServer?.closeAllConnections();await server.close()
}
