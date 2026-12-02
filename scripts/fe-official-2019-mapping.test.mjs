import test from 'node:test'
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {DatabaseSync} from 'node:sqlite'
const sql=readFileSync(new URL('../migrations/0236_fe_2019_spring_80_positions.sql',import.meta.url),'utf8')+readFileSync(new URL('../migrations/0237_fe_2019_autumn_verified6_positions.sql',import.meta.url),'utf8')
const schema=readFileSync(new URL('../migrations/0235_fe_official_paper_occurrences.sql',import.meta.url),'utf8')
// Independently transcribed from IPA 2019 spring and autumn official morning
// answer PDFs. All 80 spring positions are already in the 2026-12-02 snapshot.
const spring=[
 'ccdcbadacbdcdddbadad',
 'dbaccbbbcdaddacacaaa',
 'baacbabcaabddbbadadd',
 'bdbbadbbbbdddcbdaddc',
].join('')
const autumn={1:'d',2:'c',4:'a',5:'a',6:'c',7:'d'}
function data(){
 const db=new DatabaseSync(':memory:')
 db.exec(`PRAGMA foreign_keys=ON; CREATE TABLE questions(id TEXT PRIMARY KEY,answer_json TEXT);
   CREATE TABLE fe_exemption_occurrences(sitting_date TEXT,original_question INTEGER,fiscal_year INTEGER,canonical_question_id TEXT);`)
 const ins=db.prepare('INSERT INTO questions VALUES(?,?)')
 for(let n=1;n<=80;n++){
   const id=n<=6?`fe-ipa-official-2019-spring-a-${String(n).padStart(2,'0')}`:`fe-ipa-2019-spring-am-adapt-${String(n).padStart(2,'0')}`
   ins.run(id,JSON.stringify(spring[n-1]))
 }
 for(const [n,a] of Object.entries(autumn))ins.run(`fe-ipa-official-2019-autumn-a-${String(n).padStart(2,'0')}`,JSON.stringify(a))
 db.exec(schema)
 db.exec(sql)
 return db
}
test('IPA spring has exactly 80 original question positions and autumn only the 6 verified positions',()=>{
 const db=data()
 assert.equal(db.prepare('SELECT COUNT(*) n FROM fe_official_occurrences').get().n,86)
 for(const [paper,n] of [['2019-spring',80],['2019-autumn',6]]){
   const row=db.prepare('SELECT COUNT(*) total, COUNT(DISTINCT canonical_question_id) distinct_ids,MIN(original_question) first_question, MAX(original_question) last_question FROM fe_official_occurrences WHERE paper_id=?').get(paper)
   assert.equal(row.total,n)
   assert.equal(row.distinct_ids,n)
   assert.equal(row.first_question,1)
 }
 const missing=db.prepare(`SELECT original_question FROM fe_official_occurrences WHERE paper_id='2019-autumn' ORDER BY original_question`).all()
 assert.deepEqual(missing.map(x=>x.original_question),[1,2,4,5,6,7])
 assert.deepEqual(db.prepare('PRAGMA foreign_key_check').all(),[])
})
test('all imported source answers match canonical answers and IPA independently reviewed key',()=>{
 const db=data()
 for(const row of db.prepare('SELECT * FROM fe_official_occurrences ORDER BY paper_id,original_question').all()){
   const expected=row.paper_id==='2019-spring'?spring[row.original_question-1]:autumn[row.original_question]
   assert.equal(row.official_answer,expected,row.paper_id+':'+row.original_question)
   assert.equal(JSON.parse(db.prepare('SELECT answer_json FROM questions WHERE id=?').get(row.canonical_question_id).answer_json),expected)
   assert.equal(row.presentation_json,null,'source text must not be labelled verbatim without separate text/figure review')
 }
})
test('source metadata migration remains additive and does not write any learner data',()=>{
 assert.match(schema,/CREATE TABLE IF NOT EXISTS fe_official_occurrences/)
 assert.doesNotMatch(schema,/DROP TABLE|DELETE FROM|UPDATE questions|INSERT INTO (study_attempts|homeflow_)/i)
 assert.doesNotMatch(sql,/UPDATE questions|DELETE FROM questions|study_attempts|vocabulary|language_progress/i)
})
