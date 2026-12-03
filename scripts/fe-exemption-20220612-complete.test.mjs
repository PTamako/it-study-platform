import test from 'node:test'
import assert from 'node:assert/strict'
import { readdirSync, readFileSync } from 'node:fs'
import { DatabaseSync } from 'node:sqlite'
import { attachFeSourcePresentations } from '../worker/fe-source-presentations.ts'

const migrations = new URL('../migrations/', import.meta.url)
const batch = '0239_fe_exemption_20220612_complete.sql'
const sitting = '2022-06-12'
// IPA 科目A免除修了認定、2022-06-12 official key PDF, page 2, checked visually.
// https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2
const officialKey = [
  'acccbacbacbdbaaadddd',
  'dcccbbcadddbddabccad',
  'bbccbccbcddaadbacacc',
  'bdaddabccdbdadcccbcd',
].join('')
const additionPages = {"4":4,"7":6,"8":7,"10":8,"13":9,"14":9,"15":9,"16":10,"18":11,"19":11,"21":12,"22":12,"23":13,"24":13,"25":14,"26":14,"27":14,"28":15,"30":15,"31":16,"32":16,"33":16,"34":16,"35":17,"38":18,"40":18,"41":19,"42":19,"43":20,"44":20,"45":21,"46":21,"48":22,"49":22,"51":23,"52":23,"53":24,"54":24,"55":25,"56":25,"57":25,"58":26,"60":27,"61":27,"62":27,"63":28,"64":28,"65":28,"68":30,"69":30,"70":31,"71":31,"72":32,"75":33,"76":33,"77":34,"78":34,"79":34,"80":35}
const reusedIds = {"7":"fe-exempt-2020-20200726-q07","8":"fe-ipa-sample-2022-a-007","32":"fe-exempt-2020-20200614-q34","46":"fe-ipa-2019-spring-am-adapt-48","64":"fe-exempt-2020-20201213-q69","80":"fe-exempt-2020-20200726-q80"}

test('June 2022 IPA paper adds 59 positions with independent key verification and history preservation', async t => {
  const db = new DatabaseSync(':memory:')
  t.after(() => db.close())
  for (const name of readdirSync(migrations).filter(n => n.endsWith('.sql') && n < batch).sort()) {
    db.exec(readFileSync(new URL(name, migrations), 'utf8'))
  }
  db.exec('PRAGMA foreign_keys=ON')
  db.prepare("INSERT INTO study_attempts(id,question_id,user_answer_json,is_correct) VALUES ('june-recovery-fixture','fe-exempt-2020-20200726-q07','\"c\"',1)").run()
  const query = sql => db.prepare(sql).all()
  const allQuestions = () => query('SELECT * FROM questions ORDER BY id')
  const allOccurrences = () => query('SELECT * FROM fe_exemption_occurrences ORDER BY sitting_date,original_question')
  const oldQ = allQuestions()
  const oldO = allOccurrences()
  const oldIds = new Set(oldQ.map(q => q.id))
  const oldPositions = new Set(oldO.map(o => `${o.sitting_date}/${o.original_question}`))
  const oldHistory = query('SELECT * FROM study_attempts ORDER BY id')
  assert.equal(oldO.filter(o => o.sitting_date === sitting).length, 21)
  const sql = readFileSync(new URL(batch, migrations), 'utf8')
  db.exec(sql)
  const newQ = allQuestions()
  const newO = allOccurrences()
  assert.deepEqual(newQ.filter(q => oldIds.has(q.id)), oldQ)
  assert.deepEqual(newO.filter(o => oldPositions.has(`${o.sitting_date}/${o.original_question}`)), oldO)
  assert.deepEqual(query('SELECT * FROM study_attempts ORDER BY id'), oldHistory)
  assert.equal(newQ.length - oldQ.length, 53)
  assert.equal(newO.length - oldO.length, 59)
  const all = db.prepare(`SELECT o.*,q.id,q.prompt,q.options_json,q.answer_json,q.explanation
    FROM fe_exemption_occurrences o JOIN questions q ON q.id=o.canonical_question_id
    WHERE o.sitting_date=? ORDER BY o.original_question`).all(sitting)
  assert.deepEqual(all.map(o => o.original_question), Array.from({ length: 80 }, (_, i) => i + 1))
  assert.equal(new Set(all.map(o => o.id)).size, 80)
  assert.equal(all.map(o => o.official_answer).join(''), officialKey)
  const additions = all.filter(o => !oldPositions.has(`${sitting}/${o.original_question}`))
  assert.deepEqual(additions.map(o => o.original_question), Object.keys(additionPages).map(Number))
  for (const row of additions) {
    const n = row.original_question
    const expectedId = reusedIds[n] || `fe-exempt-2022-20220612-q${String(n).padStart(2, '0')}`
    assert.equal(row.id, expectedId)
    assert.equal(JSON.parse(row.answer_json), officialKey[n-1])
    assert.deepEqual(JSON.parse(row.options_json).map(o => o.id), [...'abcd'])
    assert.equal(new URL(row.question_url).hash, `#page=${additionPages[n]}`)
    assert.equal(new URL(row.question_url).pathname.endsWith('/tokurei_Mondai_20220612_FE.pdf'), true)
    assert.equal(new URL(row.answer_url).pathname.endsWith('/tokurei_ans_20220612_FE.pdf'), true)
    if (!reusedIds[n]) {
      assert.match(row.prompt, /2022-06-12 .*学習用改編/)
      assert.match(row.explanation, /中文解析：/)
    }
  }
  const binding = {
    prepare(statement) { return { bind: (...params) => ({ all: async () => ({ results: db.prepare(statement).all(...params) }) }) } },
  }
  const displayed = await attachFeSourcePresentations(binding, additions, { source: 'exemption', sitting })
  assert.deepEqual(displayed.map(o => o.id), additions.map(o => o.id))
  assert.deepEqual(displayed.map(o => o.original_question), additions.map(o => o.original_question))
  assert.deepEqual(displayed.filter(o => o.source_view_verified).map(o => o.original_question), [64])
  const q64 = displayed.find(o => o.original_question === 64)
  assert.match(q64.prompt, /学習用改編/)
  assert.equal(q64.option_label_map[JSON.parse(q64.answer_json)], 'エ')
  const priorChanges = db.prepare('SELECT total_changes() AS n').get().n
  db.exec(sql)
  assert.equal(db.prepare('SELECT total_changes() AS n').get().n, priorChanges)
  assert.deepEqual(query('PRAGMA foreign_key_check'), [])
})

test('transcribed figure/table inputs give the independently verified choices', () => {
  const vertices = [...'abcdef']
  const matrix = ['010000','101100','010110','011000','001001','000010']
  const edges = matrix.flatMap((row, i) => [...row].flatMap((bit, j) => bit === '1' && j > i ? [vertices[i] + vertices[j]] : []))
  assert.deepEqual(edges, ['ab','bc','bd','cd','ce','ef']) // Q4
  const tree = ['+',['a'],['*',['-',['b'],['c']],['d']]]
  const postorder = ([label,left,right]) => (left ? postorder(left) : '') + (right ? postorder(right) : '') + label
  assert.equal(postorder(tree), 'abc-d*+') // Q7
  assert.equal([5,4,3,2,1].reduce((a,b)=>a+b,0) % 13, 2) // Q8
  for (const m of [1,2,5,7]) {
    let descending = 1, ascending = 1, n = 1
    for (let i=m; i>=1; i--) descending *= i
    do { ascending *= n++ } while (n <= m)
    assert.equal(descending, ascending) // Q10
  }
  const jobs = [[0,5],[2,6],[3,3]]
  assert.equal(jobs.reduce((end, [at,dt]) => Math.max(end,at)+dt,0) - 3, 11) // Q15
  assert.deepEqual([Math.floor((1+0+1)/2),(1+0+1)%2], [1,0]) // Q22
  assert.equal((12*8)/(1.5*.50), 128) // Q30
  assert.equal(42/(36/48)-42, 14) // Q48
  const old = Math.max(5+8+7+7,5+8+9+4+2,5+7+5+4+2)
  const next = Math.max(5+8+7+7,5+8+Math.max(3,4)+2+4+2,5+7+5+4+2)
  assert.deepEqual([old,next,old-next], [28,27,1]) // Q53
  assert.equal(16*15/2*.5,60) // Q54
  assert.equal(26+30+30-(37+15+9)-2*300*.02,13) // Q56
  assert.deepEqual([[1600,1000,1000,12000],[1600,1000,5000,20000],[2400,1000,1000,6000],[2400,5000,1000,8000]].map(([p,a,b,n]) => (p-1000)*n/1000-a-b), [5200,6000,6400,5200]) // Q68
  assert.equal((30+18)/(1-.6),120) // Q78
})
