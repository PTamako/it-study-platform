import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { stripTypeScriptTypes } from 'node:module'
import { DatabaseSync } from 'node:sqlite'

let source=readFileSync(new URL('../worker/homeflow-classic-personal.ts',import.meta.url),'utf8')
source=source.replace("import {readBoundedText,homeflowStudyReady,verifiedStudyActor} from './homeflow-identity'",
  "const readBoundedText=async()=>'';const homeflowStudyReady=()=>true;const verifiedStudyActor=async req=>({user_id:req.headers.get('x-test-actor')||'alice',household_id:'house',role:'owner',display_name:'Test'})")
const {homeflowClassicPersonal}=await import('data:text/javascript;base64,'+
  Buffer.from(stripTypeScriptTypes(source,{mode:'strip'})).toString('base64'))

function fixture(){
 const db=new DatabaseSync(':memory:')
 db.exec(`CREATE TABLE questions(id TEXT PRIMARY KEY,track_id TEXT,topic TEXT,difficulty TEXT,
   question_type TEXT,prompt TEXT,options_json TEXT,answer_json TEXT,explanation TEXT,
   source_type TEXT,source_reference TEXT,language TEXT,question_kind TEXT,exam_origin TEXT,
   exam_section TEXT,exam_section_method TEXT);
   CREATE TABLE fe_exemption_occurrences(sitting_date TEXT,original_question INTEGER,fiscal_year INTEGER,
   canonical_question_id TEXT,official_answer TEXT,question_url TEXT,answer_url TEXT);
   CREATE TABLE homeflow_study_attempts(homeflow_user_id TEXT,question_id TEXT,is_correct INTEGER,answered_at TEXT);
   CREATE TABLE homeflow_question_review_state(homeflow_user_id TEXT,question_id TEXT,track_id TEXT,
   review_count INTEGER,correct_streak INTEGER,last_result TEXT,next_review_at TEXT,mastered INTEGER);`)
 const q=db.prepare(`INSERT INTO questions VALUES (?,'exam-fe','practice','normal','single_choice','prompt',
   '[{"id":"a","text":"Yes"},{"id":"b","text":"No"}]','"a"','Because',?,
   'https://www.ipa.go.jp/','ja','standard',?,'A','explicit')`)
 q.run('fe-ipa-sample-2022-a-001','licensed','general')
 db.prepare("UPDATE questions SET question_kind='official_sample' WHERE id='fe-ipa-sample-2022-a-001'").run()
 q.run('fe-platform-2022-a-001','generated','general')
 q.run('fe-exempt-2020-20200614-q04','licensed','fe_exemption')
 q.run('fe-platform-2021-a-001','generated','general')
 db.prepare("INSERT INTO fe_exemption_occurrences VALUES('2022-06-12',5,2022,'fe-exempt-2020-20200614-q04','a','https://www.ipa.go.jp/q','https://www.ipa.go.jp/a')").run()
 const env={HOMEFLOW_STUDY_EXAMS_ENABLED:'true',HOMEFLOW_STUDY_LANGUAGE_ENABLED:'true',DB:{
  prepare(sql){return{bind(...args){return{all:async()=>({results:db.prepare(sql).all(...args)}),
   first:async()=>db.prepare(sql).get(...args)}}}}}}
 const get=async (query,actor='alice')=>{
  const req=new Request('https://study.test/api/homeflow-classic/review-questions?'+query,
   {headers:{'x-test-actor':actor}})
  const r=await homeflowClassicPersonal(req,env)
  return{status:r.status,body:await r.json()}
 }
 return {db,get}
}
test('SSO FE source=all year includes original, generated, and cross-year canonical occurrences',async()=>{
 const {get}=fixture()
 const result=await get('track=exam-fe&source=all&year=2022&mode=unlearned')
 assert.equal(result.status,200)
 assert.equal(result.body.total,3)
 assert.deepEqual(result.body.items.map(x=>x.id).sort(),[
  'fe-exempt-2020-20200614-q04','fe-ipa-sample-2022-a-001','fe-platform-2022-a-001'])
 assert.equal((await get('track=exam-fe&source=exemption&year=2022&mode=unlearned')).body.total,1)
 assert.equal((await get('track=exam-fe&source=all&year=2021&mode=unlearned')).body.total,1)
})
test('SSO FE year filter never leaks another actor learning data',async()=>{
 const {db,get}=fixture()
 db.prepare("INSERT INTO homeflow_study_attempts VALUES('alice','fe-platform-2022-a-001',0,'2026-12-02')").run()
 const query='track=exam-fe&source=all&year=2022&mode=wrong'
 const alice=await get(query,'alice'),bob=await get(query,'bob')
 assert.equal(alice.status,200)
 assert.equal(alice.body.total,1)
 assert.deepEqual(alice.body.items.map(x=>x.id),['fe-platform-2022-a-001'])
 assert.equal(bob.status,200)
 assert.equal(bob.body.total,0)
})
