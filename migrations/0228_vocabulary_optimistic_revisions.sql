-- Add optimistic revisions without replacing words, tombstones or audit rows.
-- A revision is independent of wall-clock precision and survives A -> B -> A.
ALTER TABLE saved_vocabulary_entries_v2 ADD COLUMN revision INTEGER NOT NULL DEFAULT 1 CHECK(revision >= 1);
ALTER TABLE homeflow_saved_vocabulary ADD COLUMN revision INTEGER NOT NULL DEFAULT 1 CHECK(revision >= 1);

-- Older deployed Workers and signed imports can omit the new column. If they
-- change content, advance the revision once; newer CAS writes advance it
-- explicitly, so these triggers never double-increment their revision.
CREATE TRIGGER IF NOT EXISTS trg_legacy_vocabulary_revision
AFTER UPDATE OF entry_json ON saved_vocabulary_entries_v2
WHEN NEW.entry_json <> OLD.entry_json AND NEW.revision = OLD.revision
BEGIN
  UPDATE saved_vocabulary_entries_v2 SET revision = OLD.revision + 1
  WHERE language = NEW.language AND term = NEW.term;
END;

CREATE TRIGGER IF NOT EXISTS trg_homeflow_vocabulary_revision
AFTER UPDATE OF entry_json,is_deleted ON homeflow_saved_vocabulary
WHEN (NEW.entry_json <> OLD.entry_json OR NEW.is_deleted <> OLD.is_deleted)
  AND NEW.revision = OLD.revision
BEGIN
  UPDATE homeflow_saved_vocabulary SET revision = OLD.revision + 1
  WHERE homeflow_user_id = NEW.homeflow_user_id AND language = NEW.language AND term = NEW.term;
END;
