-- Metadata-only, compare-and-set correction of 45 stored 2018 spring SG links.
-- IPA official index: https://www.ipa.go.jp/shiken/mondai-kaiotu/2018h30.html
-- The f01f (autumn) directory returned HTTP 404 for the spring paper on 2026-12-02.
-- Correct spring paper SHA-256: 85f0f53a578a6cb3a93df27694183138786fd9efada58dc133ed7e3e26e3c6fa
-- Correct spring answer PDF SHA-256: 29b9749b1e6f0eaddc5b6c737421b64b17d2486490ebd6a95c73a0bdcd8b00a0
-- No question text, options, answer, provenance category, ID or personal record changes.
UPDATE questions
SET source_reference='https://www.ipa.go.jp/shiken/mondai-kaiotu/gmcbt8000000fabr-att/2018h30h_sg_am_qs.pdf'
WHERE track_id='exam-sg'
  AND source_type='official'
  AND id GLOB 'sg-official-2018-spring-am-[0-9][0-9]'
  AND source_reference='https://www.ipa.go.jp/shiken/mondai-kaiotu/gmcbt8000000f01f-att/2018h30h_sg_am_qs.pdf';

-- There is currently no matching SG catalog row in the migrated source tree.
-- Repair one if present remotely; never create a redundant source catalog.
UPDATE question_sources
SET source_url='https://www.ipa.go.jp/shiken/mondai-kaiotu/gmcbt8000000fabr-att/2018h30h_sg_am_qs.pdf',
    checked_at='2026-12-02'
WHERE exam_code='SG' AND year_label='2018'
  AND source_url='https://www.ipa.go.jp/shiken/mondai-kaiotu/gmcbt8000000f01f-att/2018h30h_sg_am_qs.pdf';
