// Reviewed identity rules, not fuzzy deduplication. Both stored source records
// and every historical attempt remain intact. See the source-pair regression
// against the complete migration chain in sg-official-aliases.test.mjs.
const sgSourceEditions = [
  { year: 2023, era: 'r05', directory: 't6hhco0000003zx0-att' },
  { year: 2024, era: 'r06', directory: 'eid2eo0000007g1d-att' },
  { year: 2025, era: 'r07', directory: 'tbl5kb0000005r9r-att' },
] as const

const reviewedSgAliases = sgSourceEditions.flatMap(edition =>
  Array.from({ length: 12 }, (_, index) => {
    const number = String(index + 1).padStart(2, '0')
    return {
      alias: `sg-official-${edition.year}-${number}`,
      canonical: `sg-official-${edition.era}-${edition.year}-q${number}`,
      source: `https://www.ipa.go.jp/shiken/mondai-kaiotu/sg_fe/koukai/${edition.directory}/${edition.year}${edition.era}_sg_qs.pdf`,
    }
  }))

// These values are source-code constants. They never contain client input and
// introduce no D1 bound parameters (60-answer submissions already need 60).
const reviewedSgSqlValues = reviewedSgAliases.map(pair =>
  `('${pair.alias}','${pair.canonical}','${pair.source}')`).join(',')

export function sgSameSittingAliasExclusionSql(questionId: 'p.question_id' | 'q.id' | 'id'): string {
  // The short version is hidden from new practice/draws only while its full
  // counterpart exists and both records still match the reviewed provenance,
  // section and answer. Unknown IDs or different sittings are never inferred.
  // CROSS JOIN fixes the 36 reviewed keys as the outer loop: SQLite otherwise
  // may scan both entire SG tracks before applying their key equality.
  // https://www.sqlite.org/optoverview.html#manual_control_of_query_plans_using_cross_join
  return `${questionId} NOT IN (
    WITH reviewed(alias_id,canonical_id,source_url) AS (VALUES ${reviewedSgSqlValues})
    SELECT alias.id FROM reviewed
    CROSS JOIN questions alias ON alias.id=reviewed.alias_id
    CROSS JOIN questions canonical ON canonical.id=reviewed.canonical_id
    WHERE alias.track_id='exam-sg' AND canonical.track_id='exam-sg'
      AND alias.source_type='official' AND canonical.source_type='official'
      AND alias.source_reference=reviewed.source_url AND canonical.source_reference=reviewed.source_url
      AND alias.exam_section='A' AND canonical.exam_section='A'
      AND alias.answer_json=canonical.answer_json
  )`
}

type SgIdentityQuestion = {
  id: string; track_id: string; source_type: string; source_reference: string;
  exam_section: string; answer_json: string;
}
const reviewedSgIdentity = new Map<string, { canonical: string; source: string }>()
for (const pair of reviewedSgAliases) {
  reviewedSgIdentity.set(pair.alias, { canonical: pair.canonical, source: pair.source })
  reviewedSgIdentity.set(pair.canonical, { canonical: pair.canonical, source: pair.source })
}
// This already-reviewed cross-year repeat stays available in historical
// practice. Only timed mocks disallow seeing it twice in the same paper.
reviewedSgIdentity.set('sg-official-h29a-2017-q31', {
  canonical: 'sg-official-r06-2024-q07',
  source: 'https://www.ipa.go.jp/shiken/mondai-kaiotu/gmcbt8000000fqpm-att/2017h29a_sg_am_qs.pdf',
})

export function hasEquivalentSgQuestions(rows: readonly SgIdentityQuestion[]): boolean {
  const seen = new Set<string>()
  for (const row of rows) {
    const identity = reviewedSgIdentity.get(row.id)
    if (!identity || row.track_id !== 'exam-sg' || row.source_type !== 'official' ||
      row.source_reference !== identity.source || row.exam_section !== 'A') continue
    const key = JSON.stringify([identity.canonical, row.answer_json])
    if (seen.has(key)) return true
    seen.add(key)
  }
  return false
}

// The 26 published 2022 FE samples retain their precise Japanese topics.
// Both draw and submit classify them by the same reviewed IDs and provenance.
export function reviewedFeSampleIds(topic: string): string[] {
  return topic === 'FE信息安全'
    ? ['fe-ipa-sample-2022-april-b-006', ...Array.from({ length: 4 }, (_, index) =>
      'fe-ipa-sample-2022-b-' + String(index + 17).padStart(3, '0'))]
    : topic === 'FE算法与程序设计'
      ? [...Array.from({ length: 5 }, (_, index) =>
        'fe-ipa-sample-2022-april-b-' + String(index + 1).padStart(3, '0')),
      ...Array.from({ length: 16 }, (_, index) =>
        'fe-ipa-sample-2022-b-' + String(index + 1).padStart(3, '0'))]
      : []
}

export function isReviewedFeSample(row: { id: string; question_kind: string }, topic: string): boolean {
  return row.question_kind === 'official_sample' && reviewedFeSampleIds(topic).includes(row.id)
}
