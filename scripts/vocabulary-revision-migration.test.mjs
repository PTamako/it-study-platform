import test from 'node:test'
import assert from 'node:assert/strict'
import { DatabaseSync } from 'node:sqlite'
import { readFileSync } from 'node:fs'

const read = name => readFileSync(new URL('../migrations/' + name, import.meta.url), 'utf8')
const migration = read('0228_vocabulary_optimistic_revisions.sql')
function fixture() {
  const db = new DatabaseSync(':memory:')
  db.exec('PRAGMA foreign_keys=ON')
  db.exec(read('0180_homeflow_identity_isolation.sql'))
  db.exec(read('0181_homeflow_user_vocabulary.sql'))
  db.exec(`CREATE TABLE saved_vocabulary_entries_v2 (
    language TEXT NOT NULL,term TEXT NOT NULL,entry_json TEXT NOT NULL,
    saved_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,PRIMARY KEY(language,term));
    INSERT INTO saved_vocabulary_entries_v2(language,term,entry_json) VALUES
    ('ja','保全','{"zh":"保全"}'),('en','deleted','{"_zhixue_deleted_v1":true}');
    INSERT INTO homeflow_identity_links VALUES('actor','family','member','Member','active',1);
    INSERT INTO homeflow_saved_vocabulary(homeflow_user_id,language,term,entry_json,is_deleted,updated_by_user_id)
    VALUES('actor','ja','保全','{"zh":"A"}',0,'actor'),('actor','en','deleted','{}',1,'actor');
    INSERT INTO homeflow_vocabulary_events(event_id,actor_user_id,action,term_sha256,affected_count,created_at)
    VALUES('historical-audit','actor','saved',NULL,1,'2026-01-01');`)
  return db
}

test('revision migration preserves every word, tombstone, owner link and historical audit', () => {
  const db = fixture()
  try {
    const snapshots = Object.fromEntries(['saved_vocabulary_entries_v2','homeflow_saved_vocabulary',
      'homeflow_identity_links','homeflow_vocabulary_events'].map(table => [table,db.prepare('SELECT * FROM ' + table).all()]))
    db.exec(migration)
    for (const [table, before] of Object.entries(snapshots)) {
      const after = db.prepare('SELECT * FROM ' + table).all()
      assert.deepEqual(after.map(row => Object.fromEntries(Object.entries(row).filter(([key]) => key !== 'revision'))),
        before.map(row => ({ ...row })), table)
      if (table.endsWith('vocabulary') || table.endsWith('entries_v2')) assert.ok(after.every(row => row.revision === 1))
    }
    assert.equal(db.prepare('PRAGMA foreign_key_check').all().length,0)
    assert.equal(db.prepare('PRAGMA integrity_check').get().integrity_check,'ok')
    assert.doesNotMatch(migration, /DROP TABLE|DELETE FROM|REPLACE INTO/i)
  } finally { db.close() }
})

test('old content writes advance revisions and new CAS writes increment exactly once', () => {
  const db = fixture()
  try {
    db.exec(migration)
    db.exec(`UPDATE saved_vocabulary_entries_v2 SET entry_json='{"zh":"B"}',saved_at='same-time' WHERE term='保全'`)
    assert.equal(db.prepare("SELECT revision FROM saved_vocabulary_entries_v2 WHERE term='保全'").get().revision,2)
    db.exec(`UPDATE saved_vocabulary_entries_v2 SET entry_json='{"zh":"B"}',saved_at='same-time' WHERE term='保全'`)
    assert.equal(db.prepare("SELECT revision FROM saved_vocabulary_entries_v2 WHERE term='保全'").get().revision,2)
    db.exec(`UPDATE saved_vocabulary_entries_v2 SET entry_json='{"zh":"C"}',revision=revision+1 WHERE term='保全' AND revision=2`)
    assert.equal(db.prepare("SELECT revision FROM saved_vocabulary_entries_v2 WHERE term='保全'").get().revision,3)
    db.exec(`UPDATE homeflow_saved_vocabulary SET entry_json='{"zh":"B"}',saved_at='same-time' WHERE term='保全'`)
    db.exec(`UPDATE homeflow_saved_vocabulary SET entry_json='{"zh":"A"}',saved_at='same-time' WHERE term='保全'`)
    assert.equal(db.prepare("SELECT revision FROM homeflow_saved_vocabulary WHERE term='保全'").get().revision,3)
    db.exec(`UPDATE homeflow_saved_vocabulary SET entry_json='{}',is_deleted=1,revision=revision+1 WHERE term='保全' AND revision=3`)
    assert.equal(db.prepare("SELECT revision FROM homeflow_saved_vocabulary WHERE term='保全'").get().revision,4)
    assert.equal(db.prepare('SELECT COUNT(*) n FROM homeflow_vocabulary_events').get().n,1)
  } finally { db.close() }
})

test('a legacy signed import still inserts once and cannot replace an existing or removed word', () => {
  const db = fixture()
  try {
    db.exec(migration)
    const insert = db.prepare(`INSERT INTO homeflow_saved_vocabulary
      (homeflow_user_id,language,term,entry_json,is_deleted,updated_by_user_id)
      VALUES('actor','ja',?,?,0,'actor') ON CONFLICT(homeflow_user_id,language,term) DO NOTHING`)
    assert.equal(insert.run('new-import','{"zh":"导入"}').changes,1)
    assert.equal(insert.run('new-import','{"zh":"重放改写"}').changes,0)
    assert.equal(insert.run('保全','{"zh":"错误覆盖"}').changes,0)
    const imported = db.prepare("SELECT entry_json,revision FROM homeflow_saved_vocabulary WHERE term='new-import'").get()
    assert.equal(imported.entry_json,'{"zh":"导入"}')
    assert.equal(imported.revision,1)
    assert.equal(db.prepare("SELECT is_deleted FROM homeflow_saved_vocabulary WHERE term='deleted'").get().is_deleted,1)
  } finally { db.close() }
})
