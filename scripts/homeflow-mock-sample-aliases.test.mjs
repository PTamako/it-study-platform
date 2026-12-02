import test from 'node:test'
import assert from 'node:assert/strict'
import { copyFileSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { pathToFileURL } from 'node:url'
import { DatabaseSync } from 'node:sqlite'
import { randomUUID, webcrypto } from 'node:crypto'

if (!globalThis.crypto) globalThis.crypto = webcrypto
const directory = mkdtempSync(join(tmpdir(), 'study-mock-samples-'))
test.after(() => rmSync(directory, { recursive: true, force: true }))
const origin = 'https://study.example.test'
const actor = { user_id: 'sample-review-user', household_id: 'sample-review-household', role: 'owner' }

// This fixture starts at the already-authenticated actor boundary. Existing
// homeflow-sso-isolated tests exercise the real signed-session verification.
writeFileSync(join(directory, 'identity.mts'), `
export {BodyTooLargeError,readBoundedText} from './request-safety.mts'
export const homeflowStudyReady=()=>true
export const verifiedStudyActor=async(_request,env)=>env.testActor
`)
copyFileSync(new URL('../worker/request-safety.ts', import.meta.url), join(directory, 'request-safety.mts'))
copyFileSync(new URL('../worker/exam-question-policy.ts', import.meta.url), join(directory, 'exam-question-policy.mts'))
writeFileSync(join(directory, 'mock.mts'), readFileSync(new URL('../worker/homeflow-mock.ts', import.meta.url), 'utf8')
  .replace("from './homeflow-identity'", "from './identity.mts'")
  .replace("from './exam-question-policy'", "from './exam-question-policy.mts'"))
const { homeflowMockExam } = await import(pathToFileURL(join(directory, 'mock.mts')))

// Use every real migration, not synthetic question topics. These 26 source
// rows keep their Japanese subtopics and official_sample classification.
const template = join(directory, 'template.sqlite')
const seed = new DatabaseSync(template)
seed.exec('PRAGMA foreign_keys=ON')
for (const name of readdirSync(new URL('../migrations/', import.meta.url)).filter(name => name.endsWith('.sql')).sort()) {
  seed.exec(readFileSync(new URL('../migrations/' + name, import.meta.url), 'utf8'))
}
seed.prepare('INSERT INTO homeflow_identity_links(homeflow_user_id,homeflow_household_id,role,display_name,state,created_at) VALUES(?,?,?,?,?,?)')
  .run(actor.user_id, actor.household_id, actor.role, 'Synthetic test owner', 'active', 0)
seed.close()

const algorithmIds = [
  ...Array.from({ length: 5 }, (_, i) => 'fe-ipa-sample-2022-april-b-' + String(i + 1).padStart(3, '0')),
  ...Array.from({ length: 16 }, (_, i) => 'fe-ipa-sample-2022-b-' + String(i + 1).padStart(3, '0')),
]
const securityIds = ['fe-ipa-sample-2022-april-b-006',
  ...Array.from({ length: 4 }, (_, i) => 'fe-ipa-sample-2022-b-' + String(i + 17).padStart(3, '0'))]
const allSampleIds = [...algorithmIds, ...securityIds]

function fixture(t, samplesOnly = false) {
  const path = join(directory, randomUUID() + '.sqlite')
  copyFileSync(template, path)
  const raw = new DatabaseSync(path)
  raw.exec('PRAGMA foreign_keys=ON')
  t.after(() => raw.close())
  if (samplesOnly) {
    raw.prepare("DELETE FROM mock_question_pool WHERE track_id='exam-fe' AND exam_section='B' AND question_id NOT IN (" + allSampleIds.map(() => '?').join(',') + ')')
      .run(...allSampleIds)
    for (const ids of [algorithmIds, securityIds]) ids.forEach((id, index) =>
      raw.prepare('UPDATE mock_question_pool SET draw_key=? WHERE question_id=?').run(index + 1, id))
  }
  const DB = {
    prepare(sql) {
      const bound = args => ({
        first: async () => raw.prepare(sql).get(...args) || null,
        all: async () => ({ results: raw.prepare(sql).all(...args) }),
        run: async () => ({ meta: { changes: Number(raw.prepare(sql).run(...args).changes) } }),
        execute: () => ({ meta: { changes: Number(raw.prepare(sql).run(...args).changes) } }),
      })
      return { ...bound([]), bind: (...args) => {
        assert.ok(args.length <= 100, 'mock queries must respect the D1 bound-parameter limit')
        return bound(args)
      } }
    },
    async batch(statements) {
      raw.exec('BEGIN')
      try {
        const results = statements.map(statement => statement.execute())
        raw.exec('COMMIT')
        return results
      } catch (error) {
        raw.exec('ROLLBACK')
        throw error
      }
    },
  }
  return { raw, env: { DB, testActor: actor, HOMEFLOW_STUDY_EXAMS_ENABLED: 'true', HOMEFLOW_STUDY_MOCK_ENABLED: 'true' } }
}

async function paper(f, track, section, pivots = [0, 0]) {
  const originalRandom = Math.random
  let call = 0
  Math.random = () => (pivots[call++] || 0) / 2147483648
  try {
    const response = await homeflowMockExam(new Request(origin + '/api/homeflow-study/exams/mock/questions?track=' + track + '&section=' + section), f.env)
    assert.equal(response.status, 200, await response.clone().text())
    return await response.json()
  } finally { Math.random = originalRandom }
}

function payload(f, rows, track = 'exam-fe', section = 'B') {
  return {
    submission_id: randomUUID(), track, section, study_date: '2026-12-02', duration_seconds: 1800,
    expected_user_id: actor.user_id,
    answers: rows.map(row => ({ question_id: row.id,
      answer: JSON.parse(f.raw.prepare('SELECT answer_json FROM questions WHERE id=?').get(row.id).answer_json) })),
  }
}

function submit(f, body) {
  return homeflowMockExam(new Request(origin + '/api/homeflow-study/exams/mock/submit', {
    method: 'POST', headers: { origin, 'content-type': 'application/json' }, body: JSON.stringify(body),
  }), f.env)
}

test('all 26 real 2022 FE B sample aliases can be drawn and submitted with 16/4 composition', async t => {
  const f = fixture(t, true)
  const actual = f.raw.prepare("SELECT id,topic,question_kind FROM questions WHERE id IN (" + allSampleIds.map(() => '?').join(',') + ')').all(...allSampleIds)
  assert.equal(actual.length, 26)
  assert.ok(actual.every(row => row.question_kind === 'official_sample'))
  assert.ok(actual.every(row => !['FE算法与程序设计', 'FE信息安全'].includes(row.topic)))
  const seen = new Set()
  for (const pivots of [[0, 0], [17, 5]]) {
    const exam = await paper(f, 'exam-fe', 'B', pivots)
    assert.equal(exam.total, 20)
    assert.equal(exam.duration_minutes, 100)
    assert.equal(new Set(exam.items.map(row => row.id)).size, 20)
    assert.equal(exam.items.filter(row => algorithmIds.includes(row.id)).length, 16)
    assert.equal(exam.items.filter(row => securityIds.includes(row.id)).length, 4)
    assert.ok(exam.items.every(row => !('answer' in row || 'answer_json' in row || 'explanation' in row)))
    exam.items.forEach(row => seen.add(row.id))
    const body = payload(f, exam.items)
    const result = await submit(f, body)
    assert.equal(result.status, 201, await result.clone().text())
    const grade = await result.json()
    assert.equal(grade.correct_count, 20)
    const repeated = await submit(f, body)
    assert.equal(repeated.status, 200)
    assert.deepEqual(await repeated.json(), grade)
  }
  assert.deepEqual([...seen].sort(), allSampleIds.toSorted())
  assert.equal(f.raw.prepare('SELECT COUNT(*) n FROM homeflow_mock_exam_submissions').get().n, 2)
  assert.equal(f.raw.prepare('SELECT COUNT(*) n FROM homeflow_study_attempts').get().n, 40)
  assert.equal(f.raw.prepare('SELECT COUNT(*) n FROM homeflow_exam_history').get().n, 2)
})

test('sample alias recognition does not accept wrong 15/5 composition or a changed source classification', async t => {
  const f = fixture(t, true)
  const wrongRatio = [...algorithmIds.slice(0, 15), ...securityIds].map(id => ({ id }))
  let response = await submit(f, payload(f, wrongRatio))
  assert.equal(response.status, 409)
  assert.equal((await response.json()).code, 'MOCK_SECTION_DISTRIBUTION_INVALID')
  const valid = [...algorithmIds.slice(0, 16), ...securityIds.slice(0, 4)].map(id => ({ id }))
  f.raw.prepare("UPDATE questions SET question_kind='standard' WHERE id=?").run(valid[0].id)
  response = await submit(f, payload(f, valid))
  assert.equal(response.status, 409, 'an ID alone must not bypass the official_sample constraint')
  assert.equal((await response.json()).code, 'MOCK_SECTION_DISTRIBUTION_INVALID')
  assert.equal(f.raw.prepare('SELECT COUNT(*) n FROM homeflow_mock_exam_submissions').get().n, 0)
  assert.equal(f.raw.prepare('SELECT COUNT(*) n FROM homeflow_study_attempts').get().n, 0)
})

test('full migrated FE A and SG pools retain exact counts, timing, private grading and duplicate rejection', async t => {
  const f = fixture(t)
  for (const [track, section, minutes] of [['exam-fe', 'A', 90], ['exam-sg', 'SG', 120]]) {
    const exam = await paper(f, track, section)
    assert.equal(exam.items.length, 60)
    assert.equal(exam.duration_minutes, minutes)
    assert.equal(new Set(exam.items.map(row => row.id)).size, 60)
    assert.equal(exam.items.filter(row => row.exam_section === 'A').length, section === 'A' ? 60 : 48)
    assert.equal(exam.items.filter(row => row.exam_section === 'B').length, section === 'A' ? 0 : 12)
    const body = payload(f, exam.items, track, section)
    const duplicate = { ...body, answers: body.answers.map((answer, i) => i === 59 ? body.answers[0] : answer) }
    assert.equal((await submit(f, duplicate)).status, 400)
    const response = await submit(f, body)
    assert.equal(response.status, 201, await response.clone().text())
    assert.equal((await response.json()).correct_count, 60)
  }
  assert.equal(f.raw.prepare('SELECT COUNT(*) n FROM homeflow_study_attempts').get().n, 120)
})
