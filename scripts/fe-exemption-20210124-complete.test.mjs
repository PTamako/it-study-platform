import test from 'node:test'
import assert from 'node:assert/strict'
import { readdirSync, readFileSync } from 'node:fs'
import { DatabaseSync } from 'node:sqlite'
import { attachFeSourcePresentations } from '../worker/fe-source-presentations.ts'

const migrations = new URL('../migrations/', import.meta.url)
const batch = '0240_fe_exemption_20210124_complete.sql'
const sitting = '2021-01-24'
// Official IPA 2021-01-24 answer table, page 2, checked from the original PDF:
// https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2
const officialKey = [
  'dacacdbaddbdccabbdda',
  'daddadaccdadbdaddbdb',
  'accaabddccdacdcdcabc',
  'dabcacbaadcbdccaccdc',
].join('')
const pages = {"1":3,"2":3,"3":4,"4":5,"5":5,"6":6,"7":6,"8":7,"9":7,"10":8,"11":8,"12":9,"13":9,"14":9,"15":10,"16":10,"17":11,"18":11,"19":11,"20":12,"21":12,"22":12,"23":13,"24":13,"25":13,"26":14,"27":15,"28":16,"29":17,"30":17,"31":17,"32":18,"33":18,"34":18,"35":19,"36":19,"37":19,"38":20,"39":20,"40":21,"41":21,"42":22,"43":22,"45":23,"46":23,"47":24,"48":24,"49":25,"50":25,"51":25,"52":25,"53":26,"54":27,"55":27,"56":28,"57":28,"58":28,"59":29,"60":29,"61":30,"62":30,"63":31,"64":31,"65":31,"66":32,"67":32,"68":32,"69":33,"70":33,"71":33,"72":34,"73":34,"74":35,"75":35,"76":35,"77":36,"78":36,"79":37,"80":37}
const reused = {"1":"fe-exempt-2022-20230122-q01","3":"fe-exempt-2022-20220612-q04","4":"fe-exempt-2022-20220612-q06","7":"fe-exempt-2022-20220724-q07","11":"fe-exempt-2022-20220612-q11","15":"fe-exempt-2022-20230122-q15","23":"fe-ipa-sample-2022-a-020","29":"fe-exempt-2022-20220724-q27","35":"fe-exempt-2022-20220612-q35","39":"fe-exempt-2022-20220612-q40","41":"fe-ipa-sample-2022-a-036","43":"fe-exempt-2022-20220612-q43","49":"fe-exempt-2022-20220612-q49","50":"fe-exempt-2020-20200726-q50","51":"fe-ipa-sample-2022-a-042","52":"fe-exempt-2022-20220612-q52","53":"fe-exempt-2022-20230122-q52","56":"fe-exempt-2022-20221211-q57","57":"fe-exempt-2022-20220612-q57","59":"fe-exempt-2022-20220724-q58","60":"fe-exempt-2022-20220612-q60","61":"fe-exempt-2020-20201213-q62","62":"fe-exempt-2022-20220612-q63","63":"fe-exempt-2022-20220724-q63","64":"fe-exempt-2022-20220724-q64","65":"fe-exempt-2021-20210613-q64","66":"fe-exempt-2022-20230122-q66","68":"fe-exempt-2022-20230122-q68","70":"fe-exempt-2022-20220612-q72","72":"fe-exempt-2020-20200614-q74","73":"fe-exempt-2022-20220724-q74","74":"fe-exempt-2022-20221211-q74","75":"fe-exempt-2022-20220612-q76","80":"fe-exempt-2022-20220612-q79"}

test('January paper adopts the published keys and preserves canonical questions and study history', async t => {
  const db = new DatabaseSync(':memory:')
  t.after(() => db.close())
  for (const name of readdirSync(migrations).filter(n => n.endsWith('.sql') && n < batch).sort()) {
    db.exec(readFileSync(new URL(name, migrations), 'utf8'))
  }
  db.exec('PRAGMA foreign_keys=ON')
  db.prepare('INSERT INTO study_attempts(id,question_id,user_answer_json,is_correct) VALUES (?,?,?,?)')
    .run('jan-fixture', 'fe-exempt-2020-20210124-q44', JSON.stringify('a'), 1)
  const query = sql => db.prepare(sql).all()
  const q = () => query('SELECT * FROM questions ORDER BY id')
  const o = () => query('SELECT * FROM fe_exemption_occurrences ORDER BY sitting_date,original_question')
  const history = () => query('SELECT * FROM study_attempts ORDER BY id')
  const origQ = q(), origO = o(), origH = history()
  const origIds = new Set(origQ.map(x => x.id))
  const origKeys = new Set(origO.map(x => `${x.sitting_date}/${x.original_question}`))
  assert.deepEqual(origO.filter(x => x.sitting_date === sitting).map(x => x.original_question), [44])
  assert.equal(origO.filter(x => x.sitting_date === '2022-06-12').length, 80, 'requires verified June migration 0239')
  const delta = readFileSync(new URL(batch, migrations), 'utf8')
  db.exec(delta)
  const newQ = q(), newO = o()
  assert.equal(newQ.length - origQ.length, 45)
  assert.equal(newO.length - origO.length, 79)
  assert.deepEqual(newQ.filter(x => origIds.has(x.id)), origQ)
  assert.deepEqual(newO.filter(x => origKeys.has(`${x.sitting_date}/${x.original_question}`)), origO)
  assert.deepEqual(history(), origH)
  const paper = db.prepare(`SELECT e.*,q.id,q.prompt,q.options_json,q.answer_json,q.explanation
    FROM fe_exemption_occurrences e JOIN questions q ON q.id=e.canonical_question_id
    WHERE sitting_date=? ORDER BY original_question`).all(sitting)
  assert.deepEqual(paper.map(x => x.original_question), Array.from({length:80}, (_,i)=>i+1))
  assert.equal(new Set(paper.map(x=>x.id)).size, 80)
  assert.equal(paper.map(x=>x.official_answer).join(''), officialKey)
  const additions = paper.filter(x=>!origKeys.has(`${sitting}/${x.original_question}`))
  assert.deepEqual(additions.map(x=>x.original_question), Object.keys(pages).map(Number))
  for (const row of additions) {
    const n = row.original_question
    const expectedId = reused[n] || `fe-exempt-2020-20210124-q${String(n).padStart(2,'0')}`
    assert.equal(row.id, expectedId)
    assert.equal(row.fiscal_year, 2020)
    assert.equal(JSON.parse(row.answer_json), officialKey[n-1])
    assert.deepEqual(JSON.parse(row.options_json).map(x=>x.id), [...'abcd'])
    assert.equal(new URL(row.question_url).hash, `#page=${pages[n]}`)
    assert.equal(new URL(row.question_url).pathname.endsWith('/tokurei_Mondai_20210124_FE.pdf'), true)
    assert.equal(new URL(row.answer_url).pathname.endsWith('/tokurei_ans_20210124_FE.pdf'), true)
    if (!reused[n]) {
      assert.match(row.prompt, /2021-01-24 .*学習用改編/)
      assert.match(row.explanation, /中文解析：/)
    }
  }
  const bindDb = { prepare(statement) { return { bind: (...params) => ({ all: async () => ({ results: db.prepare(statement).all(...params) }) }) } } }
  const presented = await attachFeSourcePresentations(bindDb, additions, { source: 'exemption', sitting })
  assert.deepEqual(presented.map(x=>x.id), additions.map(x=>x.id))
  assert.deepEqual(presented.filter(x=>x.source_view_verified).map(x=>x.original_question), [4,50,61,63,65,72,80])
  for (const item of presented.filter(x=>x.source_view_verified)) {
    assert.match(item.prompt, /2021-01-24 .*学習用改編/)
    assert.equal(item.option_label_map[JSON.parse(item.answer_json)], 'アイウエ'['abcd'.indexOf(officialKey[item.original_question-1])])
  }
  const changes = db.prepare('SELECT total_changes() n').get().n
  db.exec(delta)
  assert.equal(db.prepare('SELECT total_changes() n').get().n, changes)
  assert.deepEqual(query('PRAGMA foreign_key_check'), [])
})

test('visual, numeric, and tabular adaptations reproduce the original answer choices', () => {
  assert.equal(2/16 + 4/16**2 + 8/16**3, 73/512) // Q1
  for (const a of [false,true]) for(const b of [false,true]) for(const c of [false,true]) {
    assert.equal(!((!a || b) && (a || !c)), (a && !b) || (!a && c)) // Q2
  }
  const accept = bits => bits.reduce((state,n)=>n === 1 ? 1-state : state, 0)===0
  assert.equal(accept([1,0,1,0]),true)
  assert.equal(accept([1,0,1,1]),false) // Q5
  const insert = new Array(10).fill(0)
  for(const n of [16,43,73,24,85]){
    const dest = [0,1,4].map(d=>(n+d)%10).find(i=>insert[i]===0)
    insert[dest]=n
  }
  assert.equal(insert.indexOf(85),9) // Q9
  let a=876,b=204, comparisons=1
  while(a!==b){if(a>b)a-=b;else b-=a;comparisons++}
  assert.deepEqual([a,comparisons],[12,11]) // Q10
  let lru=[]
  const evict = n => {
    if(lru.includes(n)){lru=lru.filter(x=>x!==n);lru.push(n);return null}
    const gone=lru.length===4 ? lru.shift() : null
    lru.push(n)
    return gone
  }
  for(const n of [1,2,3,4,5,2,1,3,2])evict(n)
  assert.equal(evict(6),5) // Q18
  assert.equal(2.5/128,0.01953125) // Q20
  const options = ['P2','P1','P4','P8','P1','P3']
  const inventory = new Set(['P1','P2','P3','P4','P5','P6','P7'])
  assert.deepEqual(options.filter(x=>inventory.has(x)),['P2','P1','P4','P1','P3']) // Q28
  assert.equal((1*8*1.2)/(10*10)*100,9.6) // Q30
  assert.equal(19&240,16) // Q33
  const conditions = [[4,1],[5,0],[7,0],[8,2]].map(([a,b])=>[a>6,b===0].join(','))
  assert.equal(new Set(conditions).size,4) // Q48
  assert.equal(6/2+12/3+12/2-(6/3+12/4+12/3),4) // Q54
  assert.equal((5*10-1)/(5*10),.98) // Q55
  assert.equal(2*10+1*11+2*12+3*13+4*14,150) // Q78
})
