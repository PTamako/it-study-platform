import test from 'node:test'
import assert from 'node:assert/strict'
import { copyFileSync, existsSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { pathToFileURL } from 'node:url'
import { DatabaseSync } from 'node:sqlite'
import { randomUUID, webcrypto } from 'node:crypto'
import ts from 'typescript'
import { inlineChineseDictionary } from './inline-chinese-dictionary.mjs'

if (!globalThis.crypto) globalThis.crypto = webcrypto
const directory = mkdtempSync(join(tmpdir(), 'study-sg-official-aliases-'))
test.after(() => rmSync(directory, { recursive: true, force: true }))
const origin = 'https://study.example.test'
const actor = { user_id: 'sg-review-user', household_id: 'sg-review-household', role: 'owner' }
writeFileSync(join(directory, 'identity.mts'), `
export {BodyTooLargeError,readBoundedText} from './request-safety.mts'
export const homeflowStudyReady=()=>true
export const verifiedStudyActor=async(_request,env)=>env.testActor
`)
copyFileSync(new URL('../worker/request-safety.ts', import.meta.url), join(directory, 'request-safety.mts'))
const policyPath = new URL('../worker/exam-question-policy.ts', import.meta.url)
if (existsSync(policyPath)) copyFileSync(policyPath, join(directory, 'exam-question-policy.mts'))
for (const name of ['homeflow-mock', 'homeflow-exams']) {
  writeFileSync(join(directory, name + '.mts'), readFileSync(new URL('../worker/' + name + '.ts', import.meta.url), 'utf8')
    .replace("from './homeflow-identity'", "from './identity.mts'")
    .replace("from './exam-question-policy'", "from './exam-question-policy.mts'"))
}
const { homeflowMockExam } = await import(pathToFileURL(join(directory, 'homeflow-mock.mts')))
const { homeflowExams } = await import(pathToFileURL(join(directory, 'homeflow-exams.mts')))
const { sgSameSittingAliasExclusionSql, hasEquivalentSgQuestions } = await import(pathToFileURL(join(directory, 'exam-question-policy.mts')))
let legacySource = readFileSync(new URL('../worker/index.ts', import.meta.url), 'utf8')
  .replace("import { checkWriteRateLimit, handleAuthRequest, requireAuth } from './auth'",
    "const checkWriteRateLimit=async()=>null; const handleAuthRequest=async()=>null; const requireAuth=async req=>req.headers.get('x-auth')==='yes'?null:new Response('{}',{status:401});")
  .replace("import { feSeeds, seedUrl } from './fe-question-bank'", "const feSeeds=[]; const seedUrl=()=>''")
const legacyWorker = (await import('data:text/javascript;base64,' + Buffer.from(ts.transpile(inlineChineseDictionary(legacySource), {
  target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.ESNext,
})).toString('base64'))).default

// Full source rows from the migration chain, including both representations.
// This fixture never substitutes manufactured question prompts or answers.
const template = join(directory, 'template.sqlite')
const seed = new DatabaseSync(template)
seed.exec('PRAGMA foreign_keys=ON')
for (const name of readdirSync(new URL('../migrations/', import.meta.url)).filter(name => name.endsWith('.sql')).sort()) {
  seed.exec(readFileSync(new URL('../migrations/' + name, import.meta.url), 'utf8'))
}
seed.prepare('INSERT INTO homeflow_identity_links(homeflow_user_id,homeflow_household_id,role,display_name,state,created_at) VALUES(?,?,?,?,?,?)')
  .run(actor.user_id, actor.household_id, actor.role, 'Synthetic test owner', 'active', 0)
seed.close()
const pairs = [2023, 2024, 2025].flatMap(year => Array.from({ length: 12 }, (_, i) => ({
  short: `sg-official-${year}-${String(i + 1).padStart(2, '0')}`,
  full: `sg-official-r0${year - 2018}-${year}-q${String(i + 1).padStart(2, '0')}`,
})))
const excluded = new Set(pairs.map(pair => pair.short))
const sameSittingKey = id => pairs.find(pair => pair.short === id)?.full || id
const mockKey = id => id === 'sg-official-h29a-2017-q31' ? 'sg-official-r06-2024-q07' : sameSittingKey(id)

function fixture(t) {
  const path = join(directory, randomUUID() + '.sqlite')
  copyFileSync(template, path)
  const raw = new DatabaseSync(path)
  raw.exec('PRAGMA foreign_keys=ON')
  t.after(() => raw.close())
  const measures = { maxBindings: 0, questions: [] }
  const DB = {
    prepare(sql) {
      const bound = args => ({
        first: async () => raw.prepare(sql).get(...args) || null,
        all: async () => ({ results: raw.prepare(sql).all(...args) }),
        run: async () => ({ meta: { changes: Number(raw.prepare(sql).run(...args).changes) } }),
        execute: () => ({ meta: { changes: Number(raw.prepare(sql).run(...args).changes) } }),
      })
      return { ...bound([]), bind: (...args) => {
        measures.maxBindings = Math.max(measures.maxBindings, args.length)
        assert.ok(args.length <= 100, 'D1 permits at most 100 bound parameters per statement')
        return bound(args)
      } }
    },
    async batch(statements) {
      raw.exec('BEGIN')
      try {
        const results = statements.map(statement => statement.execute())
        raw.exec('COMMIT')
        return results
      } catch (error) { raw.exec('ROLLBACK'); throw error }
    },
  }
  return { raw, measures, env: { DB, testActor: actor, HOMEFLOW_STUDY_EXAMS_ENABLED: 'true', HOMEFLOW_STUDY_MOCK_ENABLED: 'true' } }
}

function question(f, id) { return f.raw.prepare('SELECT * FROM questions WHERE id=?').get(id) }
function request(path, body) {
  return new Request(origin + path, { method: body ? 'POST' : 'GET',
    headers: { origin, 'x-auth': 'yes', 'content-type': 'application/json' },
    ...(body ? { body: JSON.stringify(body) } : {}),
  })
}
function call(f, scope, path, body) {
  return scope === 'personal' ? homeflowMockExam(request('/api/homeflow-study/exams/mock/' + path, body), f.env)
    : legacyWorker.fetch(request(path === 'submit' ? '/api/mock-exam/submit' : '/api/mock-exam-questions?' + path.split('?')[1], body), f.env)
}
function body(f, ids, scope) {
  return { submission_id: randomUUID(), track: 'exam-sg', section: 'SG', study_date: '2026-12-02', duration_seconds: 1800,
    ...(scope === 'personal' ? { expected_user_id: actor.user_id } : {}),
    answers: ids.map(id => ({ question_id: id, answer: JSON.parse(question(f, id).answer_json) })),
  }
}
function sgIds(f, first = []) {
  const chosen = new Set(first.map(mockKey))
  const a = f.raw.prepare("SELECT id FROM questions WHERE track_id='exam-sg' AND exam_section='A' ORDER BY id").all()
    .filter(row => !excluded.has(row.id) && row.id !== 'sg-official-h29a-2017-q31' && !chosen.has(mockKey(row.id)))
    .slice(0, 48 - first.length).map(row => row.id)
  const b = f.raw.prepare("SELECT id FROM questions WHERE track_id='exam-sg' AND exam_section='B' ORDER BY id LIMIT 12").all().map(row => row.id)
  return [...first, ...a, ...b]
}

test('all 36 SG aliases have the same official PDF, sitting, question number, A section and answer as the full row', t => {
  const f = fixture(t)
  assert.equal(pairs.length, 36)
  for (const pair of pairs) {
    const a = question(f, pair.short), b = question(f, pair.full)
    assert.ok(a && b, JSON.stringify(pair))
    assert.equal(a.track_id, 'exam-sg'); assert.equal(b.track_id, 'exam-sg')
    assert.equal(a.source_type, 'official'); assert.equal(b.source_type, 'official')
    assert.equal(a.source_reference, b.source_reference)
    assert.match(a.source_reference, /^https:\/\/www\.ipa\.go\.jp\/.*_sg_qs\.pdf$/)
    assert.equal(a.exam_section, 'A'); assert.equal(b.exam_section, 'A')
    assert.equal(a.answer_json, b.answer_json)
    assert.match(a.prompt, new RegExp('問' + Number(pair.short.slice(-2)) + '】'))
  }
})

test('personal and legacy mock submissions reject different IDs for the same reviewed official question before writes', async t => {
  const f = fixture(t)
  for (const scope of ['personal', 'legacy']) {
    const ids = sgIds(f, [pairs[0].short, pairs[0].full])
    assert.equal(ids.length, 60)
    assert.equal(new Set(ids).size, 60, 'ordinary duplicate-ID checking cannot catch this case')
    const response = await call(f, scope, 'submit', body(f, ids, scope))
    assert.equal(response.status, 400, await response.clone().text())
  }
  for (const table of ['study_attempts', 'homeflow_study_attempts', 'mock_exam_submissions', 'homeflow_mock_exam_submissions']) {
    assert.equal(f.raw.prepare('SELECT COUNT(*) n FROM ' + table).get().n, 0, table)
  }
})

test('both draw APIs avoid all 36 same-source aliases and the existing cross-year mirror over indexed wrap windows', async t => {
  const f = fixture(t)
  f.raw.prepare("UPDATE mock_question_pool SET draw_key=1000000 WHERE track_id='exam-sg'").run()
  let key = 0
  for (const pair of pairs) for (const id of [pair.short, pair.full]) {
    f.raw.prepare('UPDATE mock_question_pool SET draw_key=? WHERE question_id=?').run(++key, id)
  }
  const originalRandom = Math.random
  try {
    for (const scope of ['personal', 'legacy']) for (const pivot of [0, 1, 20, 45, 72, 1000000, 2147483647]) {
      Math.random = () => pivot / 2147483648
      const response = await call(f, scope, 'questions?track=exam-sg&section=SG')
      assert.equal(response.status, 200, await response.clone().text())
      const paper = await response.json()
      assert.equal(paper.items.length, 60)
      assert.equal(paper.items.filter(row => row.exam_section === 'A').length, 48)
      assert.equal(paper.items.filter(row => row.exam_section === 'B').length, 12)
      assert.equal(new Set(paper.items.map(row => mockKey(row.id))).size, 60)
      assert.ok(paper.items.every(row => !excluded.has(row.id) && row.id !== 'sg-official-h29a-2017-q31'))
      assert.ok(paper.items.every(row => !('answer' in row || 'answer_json' in row || 'explanation' in row)))
    }
  } finally { Math.random = originalRandom }
  assert.ok(f.measures.maxBindings <= 100)
})

test('a pre-update paper containing one short version still submits; old equivalent-duplicate receipts replay unchanged', async t => {
  const f = fixture(t)
  for (const scope of ['personal', 'legacy']) {
    const payload = body(f, sgIds(f, [pairs[0].short]), scope)
    const first = await call(f, scope, 'submit', payload)
    assert.equal(first.status, 201, await first.clone().text())
    const result = await first.json()
    assert.equal(result.correct_count, 60)
    const repeat = await call(f, scope, 'submit', payload)
    assert.equal(repeat.status, 200)
    assert.deepEqual(await repeat.json(), result)

    const old = body(f, sgIds(f, [pairs[1].short, pairs[1].full]), scope)
    const savedPayload = JSON.stringify({ track: old.track, section: old.section, date: old.study_date,
      duration: old.duration_seconds, answers: old.answers })
    const oldResult = { ok: true, ...(scope === 'personal' ? { scope: 'user' } : {}), submission_id: old.submission_id,
      historical: 'saved before source-equivalence rule', total: 60, correct_count: 60 }
    if (scope === 'personal') f.raw.prepare('INSERT INTO homeflow_mock_exam_submissions(homeflow_user_id,id,track_id,exam_section,study_date,payload_json,result_json,created_at) VALUES(?,?,?,?,?,?,?,?)')
      .run(actor.user_id, old.submission_id, 'exam-sg', 'SG', old.study_date, savedPayload, JSON.stringify(oldResult), '2026-12-01T00:00:00Z')
    else f.raw.prepare('INSERT INTO mock_exam_submissions(id,track_id,exam_section,payload_json,result_json) VALUES(?,?,?,?,?)')
      .run(old.submission_id, 'exam-sg', 'SG', savedPayload, JSON.stringify(oldResult))
    const replay = await call(f, scope, 'submit', old)
    assert.equal(replay.status, 200)
    assert.deepEqual(await replay.json(), oldResult)
  }
})

test('ordinary practice suppresses only same-sitting aliases with matching count and pages; historical wrong rows remain readable', async t => {
  const f = fixture(t)
  const originalRows = f.raw.prepare("SELECT id,prompt,source_reference FROM questions WHERE track_id='exam-sg' ORDER BY id").all()
  const ids = []
  for (let offset = 0; offset < originalRows.length; offset += 50) {
    const response = await legacyWorker.fetch(request('/api/questions?track=exam-sg&mode=ordered&limit=50&offset=' + offset), f.env)
    assert.equal(response.status, 200, await response.clone().text())
    const page = await response.json()
    assert.equal(page.total, originalRows.length - 36)
    ids.push(...page.items.map(row => row.id))
    assert.equal(page.has_more, offset + page.items.length < page.total)
    if (!page.has_more) break
  }
  assert.equal(ids.length, originalRows.length - 36)
  assert.equal(new Set(ids).size, ids.length)
  assert.ok(ids.every(id => !excluded.has(id)))
  assert.ok(ids.includes('sg-official-h29a-2017-q31'), 'different historical sittings remain available in practice')

  const own = []
  let after = ''
  do {
    const response = await homeflowExams(request('/api/homeflow-study/exams/questions?track=exam-sg&limit=30&after=' + after), f.env)
    assert.equal(response.status, 200, await response.clone().text())
    const page = await response.json()
    own.push(...page.items.map(row => row.id))
    after = page.next_cursor
  } while (after)
  assert.deepEqual(own, ids)
  const oldId = pairs[0].short
  f.raw.prepare("INSERT INTO study_attempts(id,question_id,user_answer_json,is_correct,duration_seconds) VALUES('old-wrong',?,'\"a\"',0,1)").run(oldId)
  f.raw.prepare("INSERT INTO homeflow_study_attempts(homeflow_user_id,id,question_id,user_answer_json,is_correct,duration_seconds,answered_at) VALUES(?,'old-own-wrong',?,'\"a\"',0,1,'2026-12-01T00:00:00Z')")
    .run(actor.user_id, oldId)
  const legacyWrong = await legacyWorker.fetch(request('/api/wrong-questions?track=exam-sg'), f.env)
  assert.equal(legacyWrong.status, 200)
  assert.ok((await legacyWrong.json()).items.some(row => row.id === oldId))
  const ownWrong = await homeflowExams(request('/api/homeflow-study/exams/wrong?track=exam-sg'), f.env)
  assert.equal(ownWrong.status, 200)
  assert.ok((await ownWrong.json()).items.some(row => row.id === oldId))
  assert.deepEqual(f.raw.prepare("SELECT id,prompt,source_reference FROM questions WHERE track_id='exam-sg' ORDER BY id").all(), originalRows)
})

test('source identity guards do not collapse changed metadata, missing counterparts, unrelated IDs or different sittings', t => {
  const f = fixture(t)
  const pair = pairs[0]
  const keep = id => Boolean(f.raw.prepare('SELECT id FROM questions WHERE id=? AND ' + sgSameSittingAliasExclusionSql('id')).get(id))
  assert.equal(keep(pair.short), false)
  const original = question(f, pair.short)
  for (const [field, changed] of [
    ['source_type', 'generated'], ['source_reference', 'https://www.ipa.go.jp/a-different-reviewed-paper.pdf'],
    ['exam_section', 'B'], ['answer_json', JSON.stringify('a')],
  ]) {
    f.raw.prepare('UPDATE questions SET ' + field + '=? WHERE id=?').run(changed, pair.short)
    assert.equal(keep(pair.short), true, field + ' cannot be inferred from the stable ID alone')
    assert.equal(hasEquivalentSgQuestions([question(f, pair.short), question(f, pair.full)]), false, field)
    f.raw.prepare('UPDATE questions SET ' + field + '=? WHERE id=?').run(original[field], pair.short)
  }
  assert.equal(hasEquivalentSgQuestions([question(f, pairs[0].short), question(f, pairs[12].full)]), false,
    'same question number in different annual papers is not an equivalence')
  const lookalike = { ...question(f, pair.short), id: 'sg-unreviewed-source-lookalike' }
  const columns = Object.keys(lookalike)
  f.raw.prepare('INSERT INTO questions(' + columns.join(',') + ') VALUES(' + columns.map(() => '?').join(',') + ')')
    .run(...columns.map(column => lookalike[column]))
  assert.equal(keep(lookalike.id), true)
  assert.equal(hasEquivalentSgQuestions([lookalike, question(f, pair.full)]), false,
    'matching text/URL without a reviewed sitting/question identity never triggers fuzzy collapse')
  f.raw.prepare('DELETE FROM questions WHERE id=?').run(pair.full)
  assert.equal(keep(pair.short), true, 'a missing full counterpart cannot hide the only available source row')
  assert.equal(keep('sg-official-h29a-2017-q31'), true, 'cross-year history stays available in ordinary practice')

  const query = "SELECT id FROM questions WHERE track_id='exam-sg' AND " + sgSameSittingAliasExclusionSql('id') + ' ORDER BY id LIMIT 50'
  const plan = f.raw.prepare('EXPLAIN QUERY PLAN ' + query).all().map(row => row.detail)
  for (const alias of ['alias', 'canonical']) {
    assert.ok(plan.some(detail => detail.startsWith('SEARCH ' + alias + ' ') && detail.includes('id=?')),
      'reviewed source lookups must seek individual IDs rather than scanning both SG tracks: ' + plan.join('\n'))
  }
})

test('legacy FE B also grades all 26 actual reviewed samples while retaining precise study topics', async t => {
  const f = fixture(t)
  const algorithm = [
    ...Array.from({ length: 5 }, (_, i) => 'fe-ipa-sample-2022-april-b-' + String(i + 1).padStart(3, '0')),
    ...Array.from({ length: 16 }, (_, i) => 'fe-ipa-sample-2022-b-' + String(i + 1).padStart(3, '0')),
  ]
  const security = ['fe-ipa-sample-2022-april-b-006',
    ...Array.from({ length: 4 }, (_, i) => 'fe-ipa-sample-2022-b-' + String(i + 17).padStart(3, '0'))]
  const seen = new Set()
  for (const ids of [[...algorithm.slice(0, 16), ...security.slice(0, 4)],
    [...algorithm.slice(-16), ...security.slice(-4)]]) {
    const payload = { ...body(f, ids, 'legacy'), track: 'exam-fe', section: 'B' }
    const response = await call(f, 'legacy', 'submit', payload)
    assert.equal(response.status, 201, await response.clone().text())
    assert.equal((await response.json()).correct_count, 20)
    ids.forEach(id => seen.add(id))
    assert.equal((await call(f, 'legacy', 'submit', payload)).status, 200)
  }
  assert.equal(seen.size, 26)
  const valid = [...algorithm.slice(0, 16), ...security.slice(0, 4)]
  f.raw.prepare("UPDATE questions SET question_kind='standard' WHERE id=?").run(valid[0])
  assert.equal((await call(f, 'legacy', 'submit', { ...body(f, valid, 'legacy'), track: 'exam-fe', section: 'B' })).status, 409)
  assert.equal(f.raw.prepare('SELECT COUNT(*) n FROM mock_exam_submissions').get().n, 2)
  assert.equal(f.raw.prepare('SELECT COUNT(*) n FROM study_attempts').get().n, 40)
})
