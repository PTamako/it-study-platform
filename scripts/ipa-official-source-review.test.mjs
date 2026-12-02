import test from 'node:test'
import assert from 'node:assert/strict'
import { copyFileSync, mkdtempSync, readFileSync, readdirSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { DatabaseSync } from 'node:sqlite'
import { randomUUID } from 'node:crypto'

const directory = mkdtempSync(join(tmpdir(), 'study-ipa-source-review-'))
test.after(() => rmSync(directory, { recursive: true, force: true }))
const repairName = '0234_fix_sg_2018_spring_source_links.sql'
const repair = readFileSync(new URL('../migrations/' + repairName, import.meta.url), 'utf8')
const oldUrl = 'https://www.ipa.go.jp/shiken/mondai-kaiotu/gmcbt8000000f01f-att/2018h30h_sg_am_qs.pdf'
const newUrl = 'https://www.ipa.go.jp/shiken/mondai-kaiotu/gmcbt8000000fabr-att/2018h30h_sg_am_qs.pdf'
const answers = JSON.parse(readFileSync(new URL('./data/ipa-official-answer-keys-2026-12-02.json', import.meta.url), 'utf8'))
const template = join(directory, 'template.sqlite')
const seed = new DatabaseSync(template)
seed.exec('PRAGMA foreign_keys=ON')
for (const name of readdirSync(new URL('../migrations/', import.meta.url)).filter(name => name.endsWith('.sql') && name < repairName).sort()) {
  seed.exec(readFileSync(new URL('../migrations/' + name, import.meta.url), 'utf8'))
}
seed.close()

function fixture(t) {
  const path = join(directory, randomUUID() + '.sqlite')
  copyFileSync(template, path)
  const db = new DatabaseSync(path)
  db.exec('PRAGMA foreign_keys=ON')
  t.after(() => db.close())
  return db
}

test('all 116 FE and 448 SG physical official records match their independently checked IPA answer PDF', t => {
  const db = fixture(t)
  db.exec(repair)
  const rows = db.prepare("SELECT id,track_id,answer_json FROM questions WHERE source_type='official' AND track_id IN('exam-fe','exam-sg') ORDER BY id").all()
  assert.equal(rows.filter(row => row.track_id === 'exam-fe').length, 116)
  assert.equal(rows.filter(row => row.track_id === 'exam-sg').length, 448)
  assert.deepEqual(rows.map(row => row.id), Object.keys(answers.expected_answers).sort())
  for (const row of rows) assert.equal(JSON.parse(row.answer_json), answers.expected_answers[row.id], row.id)
  const sourcedIds = answers.source_pdfs.flatMap(source => source.question_ids).sort()
  assert.equal(answers.source_pdfs.length, 22)
  assert.deepEqual(sourcedIds, rows.map(row => row.id), 'every checked record must have one specific source PDF')
  for (const source of answers.source_pdfs) {
    assert.match(source.answer_url, /^https:\/\/www\.ipa\.go\.jp\/.*_ans\.pdf$/)
    assert.match(source.sha256, /^[a-f0-9]{64}$/)
    assert.ok(source.bytes > 1000)
  }
})

test('source-link CAS repairs exactly 45 question URLs, is idempotent and preserves every question field and personal history', t => {
  const db = fixture(t)
  const oldId = 'sg-official-2018-spring-am-01'
  db.prepare("INSERT INTO study_attempts(id,question_id,user_answer_json,is_correct,duration_seconds) VALUES('source-keep-attempt',?,'\"a\"',0,5)").run(oldId)
  db.prepare("INSERT INTO question_review_state(question_id,track_id,review_count,correct_streak,last_result,next_review_at,mastered) VALUES(?,'exam-sg',4,0,'again','2026-12-03T00:00:00Z',0)").run(oldId)
  db.prepare("INSERT INTO homeflow_identity_links(homeflow_user_id,homeflow_household_id,role,display_name,state,created_at) VALUES('source-review-user','source-review-house','owner','Synthetic owner','active',0)").run()
  db.prepare("INSERT INTO homeflow_study_attempts(homeflow_user_id,id,question_id,user_answer_json,is_correct,duration_seconds,answered_at) VALUES('source-review-user','source-own-keep',?,'\"a\"',0,5,'2026-12-01T00:00:00Z')").run(oldId)
  db.prepare("INSERT INTO homeflow_exam_history(homeflow_user_id,id,study_date,exam_name,question_count,correct_count,created_at) VALUES('source-review-user','source-history-keep','2026-12-01','SG history',60,30,'2026-12-01T00:00:00Z')").run()
  db.prepare("INSERT INTO question_sources(id,exam_code,year_label,title,source_url,notes) VALUES('source-sg-test','SG','2018','Synthetic 2018 SG source catalog',?,'preserve this note')").run(oldUrl)
  const beforeQuestions = db.prepare('SELECT * FROM questions ORDER BY id').all()
  const targets = beforeQuestions.filter(row => row.source_reference === oldUrl)
  assert.equal(targets.length, 45)
  const historyTables = ['study_attempts', 'question_review_state', 'homeflow_study_attempts', 'homeflow_exam_history']
  const beforeHistory = historyTables.map(table => db.prepare('SELECT * FROM ' + table).all())
  const beforeChanges = db.prepare('SELECT total_changes() n').get().n
  db.exec(repair)
  assert.equal(db.prepare('SELECT total_changes() n').get().n - beforeChanges, 46, '45 question references and one existing matching catalog reference')
  const afterQuestions = db.prepare('SELECT * FROM questions ORDER BY id').all()
  assert.equal(afterQuestions.length, beforeQuestions.length)
  assert.deepEqual(afterQuestions.map(row => ({ ...row })), beforeQuestions.map(row => ({
    ...row, source_reference: row.source_reference === oldUrl ? newUrl : row.source_reference,
  })))
  assert.deepEqual(historyTables.map(table => db.prepare('SELECT * FROM ' + table).all()), beforeHistory)
  const catalog = db.prepare("SELECT source_url,checked_at,notes FROM question_sources WHERE id='source-sg-test'").get()
  assert.deepEqual({ ...catalog }, { source_url: newUrl, checked_at: '2026-12-02', notes: 'preserve this note' })
  const afterChanges = db.prepare('SELECT total_changes() n').get().n
  db.exec(repair)
  assert.equal(db.prepare('SELECT total_changes() n').get().n, afterChanges, 'a replay must not rewrite rows')
  assert.deepEqual(db.prepare('PRAGMA foreign_key_check').all(), [])
  assert.equal(db.prepare('PRAGMA integrity_check').get().integrity_check, 'ok')
})

test('source-link CAS leaves separately reviewed URLs, nonofficial rows and other tracks untouched', t => {
  const db = fixture(t)
  const cases = [
    ['sg-official-2018-spring-am-01', 'source_reference', 'https://www.ipa.go.jp/separately-reviewed-reference.pdf'],
    ['sg-official-2018-spring-am-02', 'source_type', 'generated'],
    ['sg-official-2018-spring-am-03', 'track_id', 'exam-fe'],
  ]
  for (const [id, field, value] of cases) db.prepare('UPDATE questions SET ' + field + '=? WHERE id=?').run(value, id)
  const before = cases.map(([id]) => db.prepare('SELECT * FROM questions WHERE id=?').get(id))
  db.exec(repair)
  assert.deepEqual(cases.map(([id]) => db.prepare('SELECT * FROM questions WHERE id=?').get(id)), before)
  assert.equal(db.prepare('SELECT COUNT(*) n FROM questions WHERE source_reference=?').get(newUrl).n, 42)
  assert.equal(db.prepare("SELECT COUNT(*) n FROM question_sources WHERE exam_code='SG' AND source_url=?").get(newUrl).n, 0,
    'an absent SG catalog is not created')
})
