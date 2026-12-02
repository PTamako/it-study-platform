import { inlineChineseDictionary } from './inline-chinese-dictionary.mjs'
import test from 'node:test'
import assert from 'node:assert/strict'
import { DatabaseSync } from 'node:sqlite'
import { readFile, writeFile, mkdtemp, rm } from 'node:fs/promises'
import { readFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { pathToFileURL } from 'node:url'

const dir = await mkdtemp(join(tmpdir(), 'vocabulary-worker-'))
const source = (await readFile(new URL('../worker/index.ts', import.meta.url), 'utf8'))
  .replace("import { checkWriteRateLimit, handleAuthRequest, requireAuth } from './auth'", 'const checkWriteRateLimit = async () => null; const handleAuthRequest = async () => null; const requireAuth = async () => null')
  .replace("import { homeflowStudyIdentity } from './homeflow-identity'", 'const homeflowStudyIdentity = async () => new Response("SSO disabled", {status:503})')
  .replace("import { feSeeds, seedUrl } from './fe-question-bank'", "const feSeeds = []; const seedUrl = () => ''")
const workerFile = join(dir, 'worker.mts'); await writeFile(workerFile, inlineChineseDictionary(source))
const worker = (await import(pathToFileURL(workerFile))).default
process.on('exit', () => { void rm(dir, { recursive: true, force: true }) })
function dbAdapter() {
  const db = new DatabaseSync(':memory:')
  db.exec('CREATE TABLE saved_vocabulary_entries_v2 (language TEXT NOT NULL, term TEXT NOT NULL, entry_json TEXT NOT NULL, saved_at TEXT DEFAULT CURRENT_TIMESTAMP, PRIMARY KEY(language,term))')
  db.exec('CREATE TABLE homeflow_saved_vocabulary (homeflow_user_id TEXT, language TEXT, term TEXT, entry_json TEXT, is_deleted INTEGER, PRIMARY KEY(homeflow_user_id,language,term))')
  db.exec(readFileSync(new URL('../migrations/0228_vocabulary_optimistic_revisions.sql',import.meta.url),'utf8'))
  return { raw: db, prepare(sql) {
    const prepare = args => ({
      all: async () => ({results: db.prepare(sql).all(...args)}),
      first: async () => db.prepare(sql).get(...args),
      run: async () => ({ meta: { changes: db.prepare(sql).run(...args).changes } }),
    })
    return { ...prepare([]), bind: (...args) => prepare(args) }
  } }
}
async function request(db, body, query='') {
  return worker.fetch(new Request('https://unit.test/api/vocabulary/saved'+query, body ? {method:'POST',headers:{origin:'https://unit.test','content-type':'application/json'},body:JSON.stringify(body)} : undefined), {DB:db})
}
test('old automatic save cannot resurrect deletion; explicit save can restore', async () => {
  const db=dbAdapter()
  assert.equal((await request(db,{term:'a',entry:{term:'a'}})).status,409)
  assert.equal((await request(db,{term:'a',entry:{term:'a'},explicit:true})).status,200)
  assert.equal((await request(db,{term:'a',language:'auto',action:'remove',expected_revision:1})).status,200)
  assert.equal((await request(db,{term:'a',entry:{term:'a'}})).status,409)
  assert.deepEqual((await (await request(db)).json()).items,[])
  assert.equal((await (await request(db,undefined,'?sync=1')).json()).items[0].deleted,true)
  assert.equal((await request(db,{term:'a',entry:{term:'a'},explicit:true,expected_revision:2})).status,200)
  assert.equal((await (await request(db)).json()).items[0].term,'a')
})
test('pages all items without exposing tombstones to legacy GET',async()=>{
 const db=dbAdapter()
 for(let i=0;i<260;i++) db.raw.prepare('INSERT INTO saved_vocabulary_entries_v2 (term,language,entry_json,saved_at) VALUES (?,?,?,CURRENT_TIMESTAMP)').run('term'+String(i).padStart(3,'0'),'ja', JSON.stringify(i%2?{term:'x'}:{_zhixue_deleted_v1:true}))
 const page1=await (await request(db,undefined,'?sync=1')).json(); assert.equal(page1.items.length,200); assert.ok(page1.next)
 const page2=await (await request(db,undefined,'?sync=1&after='+encodeURIComponent(page1.next))).json(); assert.equal(page2.items.length,60); assert.equal(page2.next,null)
 assert.equal((await (await request(db)).json()).items.length,130)
})

test('the same spelling in en and ja is saved and deleted independently',async()=>{
 const db=dbAdapter()
 for(const language of ['en','ja']) assert.equal((await request(db,{term:'gift',language,entry:{term:'gift',language,en:'example'},explicit:true})).status,200)
 let rows=(await (await request(db,undefined,'?sync=1')).json()).items
 assert.deepEqual(rows.map(r=>r.language),['en','ja'])
 assert.equal((await request(db,{term:'gift',language:'ja',action:'remove',expected_revision:1})).status,200)
 rows=(await (await request(db,undefined,'?sync=1')).json()).items
 assert.deepEqual(rows.map(r=>r.deleted),[false,true])
 assert.equal((await request(db,{term:'gift',action:'remove'})).status,409)
 db.raw.close()
})

test('two legacy devices cannot overwrite an unseen revision or resurrect a deleted word',async()=>{
 const db=dbAdapter()
 try{
  const entry={term:'revision',zh:'原始释义'}
  const save=(meaning,revision)=>request(db,{term:'revision',language:'ja',entry:{...entry,zh:meaning},explicit:true,expected_revision:revision})
  assert.equal((await save('原始释义',0)).status,200)
  const competing=await Promise.all([save('设备 A 的修改',1),save('设备 B 的修改',1)])
  assert.deepEqual(competing.map(r=>r.status).sort(),[200,409])
  let row=db.raw.prepare("SELECT * FROM saved_vocabulary_entries_v2 WHERE term='revision'").get()
  assert.equal(row.revision,2)
  assert.equal(JSON.parse(row.entry_json).zh,'设备 A 的修改')
  assert.equal((await save('设备 A 的修改',1)).status,200,'identical retry is a no-op')
  assert.equal(db.raw.prepare("SELECT revision FROM saved_vocabulary_entries_v2 WHERE term='revision'").get().revision,2)
  assert.equal((await request(db,{term:'revision',language:'ja',action:'remove',expected_revision:1})).status,409)
  assert.equal((await request(db,{term:'revision',language:'ja',action:'remove',expected_revision:2})).status,200)
  assert.equal((await save('原始释义',1)).status,409)
  assert.equal((await request(db,{term:'revision',language:'ja',entry,explicit:true})).status,409,
   'old explicit clients without a revision must refresh instead of resurrecting a tombstone')
  row=db.raw.prepare("SELECT * FROM saved_vocabulary_entries_v2 WHERE term='revision'").get()
  assert.equal(row.revision,3)
  assert.equal(JSON.parse(row.entry_json)._zhixue_deleted_v1,true)
  const restored=await save('重新确认的释义',3)
  assert.equal(restored.status,200)
  assert.equal((await restored.json()).revision,4)
 }finally{db.raw.close()}
})

test('legacy same-timestamp A-to-B-to-A updates still invalidate an old delete',async()=>{
 const db=dbAdapter()
 try{
  const save=(zh,expected_revision)=>request(db,{term:'aba',language:'en',explicit:true,entry:{term:'aba',zh},expected_revision})
  await save('A',0);await save('B',1);await save('A',2)
  // Timestamp precision cannot identify the version: only the monotonic revision can.
  db.raw.exec("UPDATE saved_vocabulary_entries_v2 SET saved_at='2026-12-02 12:00:00'")
  const stale=await request(db,{term:'aba',language:'en',action:'remove',expected_revision:1})
  assert.equal(stale.status,409)
  const row=db.raw.prepare("SELECT * FROM saved_vocabulary_entries_v2 WHERE term='aba'").get()
  assert.equal(row.revision,3)
  assert.equal(JSON.parse(row.entry_json).zh,'A')
  for(const invalid of [-1,1.5,'3',null])
   assert.equal((await request(db,{term:'aba',language:'en',action:'remove',expected_revision:invalid})).status,400)
 }finally{db.raw.close()}
})
