import test from 'node:test'
import assert from 'node:assert/strict'
import { readFile } from 'node:fs/promises'
import ts from 'typescript'

// Execute the actual App function, replacing only its network/module boundaries.
// Deferred promises deliberately finish out of order, including a rejected old
// request after the next language has already rendered.
const app = await readFile(new URL('../src/App.vue', import.meta.url), 'utf8')
const script = app.match(/<script setup lang="ts">([\s\S]*?)<\/script>/)[1]
const ast = ts.createSourceFile('App.ts', script, ts.ScriptTarget.Latest, true)
const fn = ast.statements.find(node => ts.isFunctionDeclaration(node) && node.name?.text === 'loadLanguageCards')
assert.ok(fn, 'test must execute the production language loader')
const functionJs = ts.transpile(fn.getText(ast), { target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.ESNext })
  .replaceAll("import('./advanced-language-cards')", "loadModule('original')")
  .replaceAll("import('./advanced-language-cards-batch2')", "loadModule('batch2')")
assert.ok(!functionJs.includes('import('), 'every module boundary must be explicitly controlled')

const modules = {}
for (const [key, file, exported] of [
  ['original', 'advanced-language-cards.ts', 'advancedLanguageCards'],
  ['batch2', 'advanced-language-cards-batch2.ts', 'advancedLanguageCardsBatch2'],
]) {
  const source = await readFile(new URL('../src/' + file, import.meta.url), 'utf8')
  const js = ts.transpile(source, { target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.ESNext })
  modules[key] = { [exported]: (await import('data:text/javascript;base64,' + Buffer.from(js).toString('base64')))[exported] }
}
const makeHarness = new Function('fetchLanguageCorpus', 'loadModule', `
  const studyLanguage = {value:'ja'}, languageCards = {value:[]},
    languageCardsError = {value:''}, languageCardsLoading = {value:false};
  const languageDeckCache = new Map();
  let languageCardsLoadGeneration = 0, languageCardsAbort;
  ${functionJs}
  return {load:loadLanguageCards, studyLanguage, languageCards, languageCardsError,
    languageCardsLoading, cache:languageDeckCache};
`)
const deferred = () => {
  let resolve, reject
  const promise = new Promise((yes, no) => { resolve = yes; reject = no })
  return { promise, resolve, reject }
}
const corpus = language => Array.from({length:5000}, (_, n) => ({id:`${language}-licensed-${n}`, language}))

test('corpus and both lesson chunks load in parallel, retain all 5,072 IDs and use a language cache', async () => {
  const queue = { corpus: deferred(), original: deferred(), batch2: deferred() }, calls = []
  const h = makeHarness((language, signal) => { calls.push(['corpus',language,signal.aborted]); return queue.corpus.promise },
    name => { calls.push([name]); return queue[name].promise })
  const pending = h.load()
  assert.deepEqual(calls, [['corpus','ja',false],['original'],['batch2']])
  assert.equal(h.languageCardsLoading.value, true)
  queue.corpus.resolve(corpus('ja')); queue.batch2.resolve(modules.batch2)
  await Promise.resolve()
  assert.deepEqual(h.languageCards.value, [], 'do not publish a partial lesson deck')
  queue.original.resolve(modules.original)
  await pending
  const cards = h.languageCards.value
  assert.equal(cards.length, 5072)
  assert.equal(new Set(cards.map(card => card.id)).size, 5072)
  assert.ok(cards.every(card => card.language === 'ja'))
  assert.equal(cards[0].id, 'ja-sentence-advanced-023')
  assert.equal(cards[50].id, 'ja-sentence-advanced-001')
  assert.equal(cards[72].id, 'ja-licensed-0')
  assert.equal(h.languageCardsLoading.value, false)
  await h.load()
  assert.equal(calls.length, 3, 'cached language must not fetch the corpus or request chunks again')
  assert.equal(h.languageCards.value, cards)
})

test('a late Japanese response cannot replace the newer English deck or enter the cache', async () => {
  const requests = {}, h = makeHarness((language, signal) => {
    requests[language] = { ...deferred(), signal }; return requests[language].promise
  }, async name => modules[name])
  const ja = h.load()
  h.studyLanguage.value = 'en'
  const en = h.load()
  assert.equal(requests.ja.signal.aborted, true)
  requests.en.resolve(corpus('en')); await en
  assert.equal(h.languageCards.value.length, 5072)
  assert.ok(h.languageCards.value.every(card => card.language === 'en'))
  requests.ja.resolve(corpus('ja')); await ja
  assert.ok(h.languageCards.value.every(card => card.language === 'en'))
  assert.equal(h.cache.has('ja'), false)
  assert.equal(h.cache.has('en'), true)
  assert.equal(h.languageCardsLoading.value, false)
  assert.equal(h.languageCardsError.value, '')
})

test('a delayed rejected request cannot clear the current deck or replace its error state', async () => {
  const requests = {}, h = makeHarness(language => {
    requests[language] = deferred(); return requests[language].promise
  }, async name => modules[name])
  const ja = h.load(); h.studyLanguage.value = 'en'; const en = h.load()
  requests.en.resolve(corpus('en')); await en
  requests.ja.reject(new Error('old network failed')); await ja
  assert.equal(h.languageCardsError.value, '')
  assert.equal(h.languageCardsLoading.value, false)
  assert.equal(h.languageCards.value.length, 5072)
  assert.ok(h.languageCards.value.every(card => card.language === 'en'))
})

test('a lesson chunk failure surfaces an error without caching partial data and can recover', async () => {
  let failed = true
  const h = makeHarness(async language => corpus(language), async name => {
    if (name === 'batch2' && failed) throw new Error('Lesson chunk unavailable')
    return modules[name]
  })
  await h.load()
  assert.equal(h.languageCardsError.value, 'Lesson chunk unavailable')
  assert.deepEqual(h.languageCards.value, [])
  assert.equal(h.languageCardsLoading.value, false)
  assert.equal(h.cache.size, 0)
  failed = false; await h.load()
  assert.equal(h.languageCards.value.length, 5072)
  assert.equal(h.languageCardsError.value, '')
  assert.equal(h.cache.size, 1)
})
