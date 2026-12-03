import test from 'node:test'
import assert from 'node:assert/strict'
import { readdirSync, readFileSync } from 'node:fs'
import { DatabaseSync } from 'node:sqlite'
import { attachFeSourcePresentations } from '../worker/fe-source-presentations.ts'

const migrationDir = new URL('../migrations/', import.meta.url)
const batch = '0238_fe_exemption_20200726_20220724_complete.sql'
const allPositions = Array.from({ length: 80 }, (_, i) => i + 1)

// IPA FE 科目A免除 修了認定試験, official answer sheets, p.2.
// https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf
// https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf
const keys = {
  '2020-07-26': {32:'d',33:'a',34:'c',36:'a',38:'c',39:'a',43:'c',47:'c',49:'a',52:'d',53:'b',67:'b',71:'d',74:'c',76:'b'},
  '2022-07-24': {22:'b',44:'d',50:'d',51:'d',52:'d',60:'c',66:'b',67:'b',75:'b',76:'d',77:'a',78:'c',79:'b',80:'a'},
}
const loadRows = (db, sitting) => db.prepare(
  'SELECT o.*, q.id, q.prompt, q.options_json, q.answer_json FROM fe_exemption_occurrences o JOIN questions q ON q.id=o.canonical_question_id WHERE o.sitting_date=? ORDER BY original_question',
).all(sitting)
const readDb = (db, sql) => db.prepare(sql).all()

test('July exemption papers add only 29 source positions and keep all pre-existing questions and learner history', async t => {
  const db = new DatabaseSync(':memory:')
  t.after(() => db.close())
  const prior = readdirSync(migrationDir).filter(name => name.endsWith('.sql') && name < batch).sort()
  for (const name of prior) db.exec(readFileSync(new URL(name, migrationDir), 'utf8'))
  db.exec('PRAGMA foreign_keys=ON')
  db.prepare(`INSERT INTO study_attempts (id, question_id, user_answer_json, is_correct) VALUES ('restore-fixture-attempt','fe-ipa-2019-spring-am-adapt-34','"a"',1)`).run()
  const history0 = readDb(db, 'SELECT * FROM study_attempts ORDER BY id')
  const questions0 = readDb(db, 'SELECT * FROM questions ORDER BY id')
  const ids0 = new Set(questions0.map(row => row.id))
  const occurrence0 = readDb(db, 'SELECT * FROM fe_exemption_occurrences ORDER BY sitting_date, original_question')
  const baseline = new Set(occurrence0.map(row => `${row.sitting_date}:${row.original_question}`))
  assert.deepEqual(Object.keys(keys).map(d => occurrence0.filter(row => row.sitting_date === d).length), [65, 66])
  const migration = readFileSync(new URL(batch, migrationDir), 'utf8')
  db.exec(migration)
  const questions1 = readDb(db, 'SELECT * FROM questions ORDER BY id')
  assert.deepEqual(questions1.filter(row => ids0.has(row.id)), questions0)
  assert.equal(questions1.length - questions0.length, 5)
  assert.deepEqual(readDb(db, 'SELECT * FROM study_attempts ORDER BY id'), history0)
  for (const [sitting, expectedKeys] of Object.entries(keys)) {
    const rows = loadRows(db, sitting)
    assert.deepEqual(rows.map(row => row.original_question), allPositions)
    assert.equal(new Set(rows.map(row => row.id)).size, 80)
    const additions = rows.filter(row => !baseline.has(`${sitting}:${row.original_question}`))
    assert.deepEqual(Object.fromEntries(additions.map(row => [row.original_question, row.official_answer])), expectedKeys)
    const sourceDate = sitting.replaceAll('-', '')
    for (const row of additions) {
      assert.equal(JSON.parse(row.answer_json), row.official_answer)
      assert.equal(JSON.parse(row.options_json).length, 4)
      assert.equal(new URL(row.question_url).pathname.endsWith(`tokurei_Mondai_${sourceDate}_FE.pdf`), true)
      assert.match(new URL(row.question_url).hash, /^#page=[1-9][0-9]*$/)
      assert.equal(new URL(row.answer_url).pathname.endsWith(`tokurei_ans_${sourceDate}_FE.pdf`), true)
    }
    const binding = {
      prepare(sql) { return { bind: (...params) => ({ all: async () => ({ results: db.prepare(sql).all(...params) }) }) } },
    }
    const presented = await attachFeSourcePresentations(binding, additions, { source: 'exemption', sitting })
    assert.deepEqual(presented.map(row => row.id), additions.map(row => row.id))
    for (const [i, row] of presented.entries()) {
      const original = additions[i]
      assert.equal(row.original_question, original.original_question)
      assert.equal(row.source_view_verified, Boolean(original.presentation_json))
      if (original.presentation_json) {
        assert.equal(row.option_label_map[JSON.parse(row.answer_json)], 'アイウエ'['abcd'.indexOf(original.official_answer)])
        assert.match(row.prompt, /学習用改編/)
      }
    }
  }
  const occurrence1 = readDb(db, 'SELECT * FROM fe_exemption_occurrences ORDER BY sitting_date, original_question')
  assert.deepEqual(occurrence1.filter(row => baseline.has(`${row.sitting_date}:${row.original_question}`)), occurrence0)
  assert.equal(occurrence1.length - occurrence0.length, 29)
  db.exec(migration)
  assert.deepEqual(readDb(db, 'SELECT * FROM questions ORDER BY id'), questions1)
  assert.deepEqual(readDb(db, 'SELECT * FROM fe_exemption_occurrences ORDER BY sitting_date, original_question'), occurrence1)
  assert.deepEqual(readDb(db, 'PRAGMA foreign_key_check'), [])
})

test('figure/table adaptations calculate the same result as the official answer', () => {
  const nand = (a, b) => Number(!(a && b))
  const inv = a => nand(a, a)
  for (let n = 0; n < 16; n += 1) {
    const [a,b,c,d] = [3,2,1,0].map(i => (n >> i) & 1)
    assert.equal(nand(inv(nand(a,b)),inv(nand(c,d))), n === 15 ? 0 : 1)
  }
  const times = { A: [7,3], B: [5,6], C: [4,2] }
  const duration = order => [...order].reduce(([m1,m2], job) => {
    const [a,b] = times[job]
    return [m1+a,Math.max(m1+a,m2)+b]
  }, [0,0])[1]
  assert.deepEqual(['ACB','BAC','BCA','CBA'].map(duration), [22,18,19,19])
  assert.equal(Math.max(2+2+2+2+4,2+1+3+1+4,2+4+3), 12)
  assert.equal(Math.ceil((20*1+10*3+5*9)*9/95), 9)
  assert.equal((2000+2*2000)/(5-6000/(10000/5)), 3000)
})
