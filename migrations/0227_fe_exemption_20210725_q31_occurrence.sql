-- IPA 2021-07-25 Q31 (printed page 18), official key イ/b.
-- The CSMA/CD operation and option order match the already imported
-- 2023-01-22 Q30 adaptation. Preserve one canonical question and both sources.
-- Primary source review metadata: scripts/data/fe-exemption-20210725-q31-review.json
INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url)
SELECT '2021-07-25',31,2021,id,'b',
  'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210725_FE.pdf',
  'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210725_FE.pdf'
FROM questions
WHERE id='fe-exempt-2022-20230122-q30'
  AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';
