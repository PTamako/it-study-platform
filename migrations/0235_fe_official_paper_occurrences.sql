-- IPA FE public legacy morning papers: retain original paper positions separately
-- from canonical exercises and all personal progress. This is an additive migration.
CREATE TABLE IF NOT EXISTS fe_official_papers (
  paper_id TEXT PRIMARY KEY,
  calendar_year INTEGER NOT NULL CHECK(calendar_year BETWEEN 2000 AND 2100),
  season TEXT NOT NULL CHECK(season IN ('spring','autumn')),
  title TEXT NOT NULL,
  question_url TEXT NOT NULL,
  answer_url TEXT NOT NULL,
  UNIQUE(calendar_year,season)
);
CREATE TABLE IF NOT EXISTS fe_official_occurrences (
  paper_id TEXT NOT NULL REFERENCES fe_official_papers(paper_id),
  original_question INTEGER NOT NULL CHECK(original_question BETWEEN 1 AND 80),
  calendar_year INTEGER NOT NULL CHECK(calendar_year BETWEEN 2000 AND 2100),
  canonical_question_id TEXT NOT NULL REFERENCES questions(id),
  official_answer TEXT NOT NULL CHECK(official_answer IN ('a','b','c','d')),
  question_url TEXT NOT NULL,
  -- Optional source-view transcriptions: original option text, explicit mapping
  -- to stable canonical answer IDs, and same-origin images/figures.
  presentation_json TEXT,
  PRIMARY KEY(paper_id,original_question)
);
CREATE INDEX IF NOT EXISTS idx_fe_official_year_question
 ON fe_official_occurrences(calendar_year,canonical_question_id);
CREATE INDEX IF NOT EXISTS idx_fe_official_paper_question
 ON fe_official_occurrences(paper_id,canonical_question_id);
-- Exemption papers use the same fail-closed source-view rules; records without
-- an independently verified presentation keep their canonical adapted text.
ALTER TABLE fe_exemption_occurrences ADD COLUMN presentation_json TEXT;
