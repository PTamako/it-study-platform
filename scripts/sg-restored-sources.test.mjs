import test from 'node:test'
import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'

// Exercise the actual additive SQL against both absent and existing question
// rows, a learner-history FK, and a later editorial change that must survive.
test('reviewed SG historical restoration is idempotent, preserves history and respects later edits', () => {
 const output = execFileSync('python3', ['-c', String.raw`
import sqlite3,json
from pathlib import Path
sql=Path('migrations/0233_restore_reviewed_sg_2017_sources.sql').read_text()
cols=['track_id','topic','difficulty','question_type','prompt','options_json','answer_json','explanation','source_type','source_reference','language','exam_section','exam_section_method','question_kind','exam_origin']
def make():
 db=sqlite3.connect(':memory:');db.execute('PRAGMA foreign_keys=ON')
 db.execute('CREATE TABLE questions (id TEXT PRIMARY KEY,'+','.join(c+' TEXT' for c in cols)+')')
 db.execute('CREATE TABLE history (id TEXT PRIMARY KEY,question_id TEXT REFERENCES questions(id),learner TEXT)')
 return db
fresh=make();fresh.executescript(sql)
assert fresh.execute('SELECT count(*) FROM questions').fetchone()[0]==2
assert dict(fresh.execute('SELECT id,answer_json FROM questions'))=={'sg-official-h29a-2017-q41':'"b"','sg-official-h29a-2017-q44':'"c"'}
assert all('一部省略表記' in r[0] and '_ans.pdf' in r[0] for r in fresh.execute('SELECT source_reference FROM questions'))
snapshot=fresh.execute('SELECT * FROM questions ORDER BY id').fetchall();fresh.executescript(sql)
assert snapshot==fresh.execute('SELECT * FROM questions ORDER BY id').fetchall()
production=make();production.executescript(sql.split('UPDATE questions SET')[0])
production.execute("INSERT INTO history VALUES ('kept','sg-official-h29a-2017-q41','synthetic-actor')")
production.execute("UPDATE questions SET explanation='Later reviewed explanation' WHERE id='sg-official-h29a-2017-q44'")
production.commit();production.executescript(sql)
assert production.execute('SELECT count(*) FROM questions').fetchone()[0]==2
assert production.execute('SELECT * FROM history').fetchall()==[('kept','sg-official-h29a-2017-q41','synthetic-actor')]
assert production.execute("SELECT explanation FROM questions WHERE id='sg-official-h29a-2017-q44'").fetchone()[0]=='Later reviewed explanation'
assert '中文解析' in production.execute("SELECT explanation FROM questions WHERE id='sg-official-h29a-2017-q41'").fetchone()[0]
assert production.execute('PRAGMA foreign_key_check').fetchall()==[]
assert production.execute('PRAGMA integrity_check').fetchone()[0]=='ok'
print('PASS: fresh restoration, official keys, replay, production history and later edits')
`], { encoding: 'utf8' })
 assert.match(output, /PASS: fresh restoration/)
})
