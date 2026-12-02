import test from 'node:test'
import assert from 'node:assert/strict'
import { DatabaseSync } from 'node:sqlite'
import { stripTypeScriptTypes } from 'node:module'
import { readFileSync } from 'node:fs'
import { inlineChineseDictionary } from './inline-chinese-dictionary.mjs'
const base = readFileSync(new URL('../worker/index.ts',import.meta.url),'utf8')
let source = base.replace("import { checkWriteRateLimit, handleAuthRequest, requireAuth } from './auth'",
  "const checkWriteRateLimit=async()=>null;const handleAuthRequest=async()=>null;const requireAuth=async()=>null")
  .replace("import { feSeeds, seedUrl } from './fe-question-bank'","const feSeeds=[];const seedUrl=()=>''")
source = inlineChineseDictionary(source)
const worker=(await import('data:text/javascript;base64,'+Buffer.from(stripTypeScriptTypes(source,{mode:'transform'})).toString('base64'))).default
function fixture() {
 const db=new DatabaseSync(':memory:')
 db.exec(`CREATE TABLE questions (
   id TEXT PRIMARY KEY, track_id TEXT, topic TEXT, difficulty TEXT, question_type TEXT,
   prompt TEXT, options_json TEXT, answer_json TEXT, explanation TEXT,
   source_type TEXT, source_reference TEXT, language TEXT,
   exam_section TEXT, exam_section_method TEXT, question_kind TEXT DEFAULT 'standard',
   exam_origin TEXT DEFAULT 'general');
   CREATE TABLE fe_official_papers(paper_id TEXT PRIMARY KEY,calendar_year INTEGER,season TEXT,title TEXT,question_url TEXT,answer_url TEXT);
   CREATE TABLE fe_official_occurrences(paper_id TEXT,original_question INTEGER,calendar_year INTEGER,canonical_question_id TEXT,official_answer TEXT,question_url TEXT,presentation_json TEXT);
   CREATE TABLE fe_exemption_occurrences(sitting_date TEXT,original_question INTEGER,fiscal_year INTEGER,canonical_question_id TEXT,official_answer TEXT,question_url TEXT,answer_url TEXT,presentation_json TEXT);
   CREATE TABLE question_review_state(question_id TEXT PRIMARY KEY,review_count INTEGER,correct_streak INTEGER,last_result TEXT,next_review_at TEXT,mastered INTEGER);
   CREATE TABLE study_attempts(id TEXT PRIMARY KEY,question_id TEXT,is_correct INTEGER,answered_at TEXT);`)
 const opts=[{id:'a',text:'old a'},{id:'b',text:'old b'},{id:'c',text:'old c'},{id:'d',text:'old d'}]
 const add=db.prepare(`INSERT INTO questions
   (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method)
   VALUES (?,'exam-fe','source-review','medium','single_choice',?,?,'"b"','correct: b',?,'https://www.ipa.go.jp/shiken/mondai-kaiotu/2019h31.html','ja','A','explicit')`)
 add.run('fe-ipa-adapt-2022-source','2022 canonical',JSON.stringify(opts),'licensed')
 add.run('fe-ipa-official-2019-a-01','2019 official',JSON.stringify(opts),'official')
 db.prepare(`INSERT INTO fe_official_papers VALUES ('2019-autumn',2019,'autumn','2019 autumn','https://www.ipa.go.jp/original-question.pdf','https://www.ipa.go.jp/official-answer.pdf')`).run()
 const insert=db.prepare(`INSERT INTO fe_official_occurrences VALUES('2019-autumn',?,2019,?,'a','https://www.ipa.go.jp/original-question.pdf',?)`)
 const original={prompt:'From original paper, answer ア maps to canonical b',options:[
   {id:'b',text:'original answer ア'}, {id:'a',text:'original distractor イ'},
   {id:'d',text:'original distractor ウ'}, {id:'c',text:'original distractor エ'}],
   media:[{src:'/ipa/2019/autumn/q03.png',alt:'Original diagram'}]}
 insert.run(3,'fe-ipa-adapt-2022-source',JSON.stringify(original))
 insert.run(1,'fe-ipa-official-2019-a-01',null)
 const env={DB:{prepare(sql){return {bind(...args){return {
  all:async()=>({results:db.prepare(sql).all(...args)}),
  first:async()=>db.prepare(sql).get(...args)
 }},all:async()=>({results:db.prepare(sql).all()})}}}}
 const get=async path=>{const r=await worker.fetch(new Request('https://local.test'+path),env);return {status:r.status,body:await r.json()}}
 return {db,env,get}
}
test('original paper selection uses occurrence year, not reused canonical ID year',async()=>{
 const {get}=fixture()
 const paper=await get('/api/questions?track=exam-fe&source=official&year=2019&paper=2019-autumn&mode=ordered')
 assert.equal(paper.status,200)
 assert.equal(paper.body.total,2)
 assert.deepEqual(paper.body.items.map(x=>x.original_question),[1,3])
 const reused=paper.body.items[1]
 assert.equal(reused.id,'fe-ipa-adapt-2022-source')
 assert.equal(reused.prompt,'From original paper, answer ア maps to canonical b')
 assert.equal(reused.answer,'b')
 assert.equal(reused.options[0].id,'b')
 assert.equal(reused.option_label_map.b,'ア')
 assert.equal(reused.source_view_verified,true)
 assert.equal(reused.media[0].src,'/ipa/2019/autumn/q03.png')
 const year=await get('/api/questions?track=exam-fe&source=official&year=2019&mode=ordered')
 assert.equal(year.status,200)
 assert.equal(year.body.total,2)
 const category=await get('/api/question-categories?track=exam-fe&source=official&year=2019&paper=2019-autumn')
 assert.equal(category.status,200)
 assert.equal(category.body.items[0].question_count,2)
})
test('paper metadata counts only imported source positions, not unimported PDF slots',async()=>{
 const {get}=fixture()
 const meta=await get('/api/fe-official-papers?year=2019')
 assert.equal(meta.status,200)
 assert.equal(meta.body.items.length,1)
 assert.equal(meta.body.items[0].available_positions,2)
 assert.equal(meta.body.items[0].distinct_questions,2)
})
test('paper filter fails closed for unknown source, wrong year and malformed paper names',async()=>{
 const {get}=fixture()
 for (const route of [
   '/api/questions?track=exam-fe&source=generated&paper=2019-autumn',
   '/api/questions?track=exam-fe&source=official&year=2020&paper=2019-autumn',
   '/api/questions?track=exam-sg&source=official&paper=2019-autumn',
   '/api/questions?track=exam-fe&source=official&paper=2019-autumn%27',
   '/api/question-categories?track=exam-fe&source=all&paper=2019-autumn',
   '/api/fe-official-papers?year=2020%27'
 ]) assert.equal((await get(route)).status,400,route)
})
test('unreviewed or malicious presentation is not displayed as an original paper',async()=>{
 const {get,db}=fixture()
 const bad=[
   {prompt:'Bad answer mapping would change original paper key',options:[
     {id:'a',text:'wrong ア'}, {id:'b',text:'correct イ'}, {id:'c',text:'c'}, {id:'d',text:'d'}]},
   {prompt:'External media is forbidden; do not inject URLs',options:[
     {id:'b',text:'a'}, {id:'a',text:'b'}, {id:'c',text:'c'}, {id:'d',text:'d'}],media:[{src:'https://attacker.example/foo.png',alt:'bad'}]},
 ]
 for(const payload of bad){
   db.prepare('UPDATE fe_official_occurrences SET presentation_json=? WHERE original_question=3').run(JSON.stringify(payload))
   const response=await get('/api/questions?track=exam-fe&source=official&paper=2019-autumn')
   assert.equal(response.status,503)
 }
})
test('exemption official-answer presentation uses internal answer ID without rewriting user identity',async()=>{
 const {get,db}=fixture()
 const view={prompt:'Original exemption question with reordered choices',options:[
   {id:'b',text:'ア 正答'}, {id:'a',text:'イ'}, {id:'c',text:'ウ'}, {id:'d',text:'エ'}]}
 db.prepare(`INSERT INTO fe_exemption_occurrences VALUES('2021-01-24',31,2020,'fe-ipa-adapt-2022-source','a','https://www.ipa.go.jp/q.pdf','https://www.ipa.go.jp/a.pdf',?)`).run(JSON.stringify(view))
 const r=await get('/api/questions?track=exam-fe&source=exemption&sitting=2021-01-24&year=2020')
 assert.equal(r.status,200)
 assert.equal(r.body.total,1)
 assert.equal(r.body.items[0].answer,'b')
 assert.equal(r.body.items[0].original_question,31)
 assert.equal(r.body.items[0].option_label_map.b,'ア')
})
