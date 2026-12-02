/** Parameterized exam-source filtering shared by legacy and SSO review APIs.
 * Source-paper occurrences refer to their own year rather than the year in a
 * stable canonical question ID, which can precede a later reprint.
 */
export function questionSourceFilter(
  track: string, source: string, year: string, sitting: string, paper: string,
  idColumn: 'id' | 'q.id' = 'id',
): { sql: string; bindings: Array<string | number> } {
  const prefix = idColumn === 'q.id' ? 'q.' : ''
  const kind = source || 'all'
  if (!['all', 'official', 'generated', 'licensed', 'sample', 'exemption'].includes(kind)) throw Error('INVALID_SOURCE')
  if (year && !/^20[0-2][0-9]$/.test(year)) throw Error('INVALID_YEAR')
  if (sitting && (track !== 'exam-fe' || kind !== 'exemption' ||
      !/^202[0-3]-(0[1-9]|1[0-2])-([0-2][0-9]|3[01])$/.test(sitting))) throw Error('INVALID_SITTING')
  if (paper && sitting) throw Error('INVALID_COMBINED_PAPER_FILTER')
  if (paper && (track !== 'exam-fe' || kind !== 'official' ||
      !/^20[0-2][0-9]-(spring|autumn)$/.test(paper) ||
      year && paper.slice(0,4) !== year)) throw Error('INVALID_PAPER')
  const clauses: string[] = []
  const bindings: Array<string | number> = []
  const exempt = (fy: string, date: string) => {
    const conditions: string[] = []
    const params: Array<string | number> = []
    if (fy) { conditions.push('fiscal_year=?'); params.push(Number(fy)) }
    if (date) { conditions.push('sitting_date=?'); params.push(date) }
    return {
      sql: `${idColumn} IN (SELECT canonical_question_id FROM fe_exemption_occurrences` +
        (conditions.length ? ' WHERE ' + conditions.join(' AND ') : '') + ')',
      bindings: params,
    }
  }
  const officialPaper = (id: string, fy: string) => ({
    sql: `${idColumn} IN (SELECT canonical_question_id FROM fe_official_occurrences WHERE ${id ? 'paper_id=?' : 'calendar_year=?'})`,
    bindings: [id || Number(fy)],
  })
  if (kind === 'exemption') {
    if (track !== 'exam-fe') return { sql: '0', bindings: [] }
    const e = exempt(year, sitting)
    clauses.push(e.sql); bindings.push(...e.bindings)
  } else if (paper) {
    const p = officialPaper(paper, year)
    clauses.push(p.sql); bindings.push(...p.bindings)
  } else {
    if (kind === 'sample') clauses.push(`${prefix}question_kind = 'official_sample'`)
    else if (kind === 'licensed') clauses.push(`${prefix}source_type = 'licensed' AND ${prefix}question_kind = 'standard' AND ${prefix}exam_origin = 'general'`)
    else if (kind !== 'all' && !(track === 'exam-fe' && kind === 'official')) {
      clauses.push(`${prefix}source_type = ?`); bindings.push(kind)
    }
    if (year) {
      const pattern = track === 'exam-sg' ? `sg-official-%${year}%` : `%-${year}-%`
      if (track === 'exam-fe' && kind === 'all') {
        const e = exempt(year, '')
        clauses.push(`((${idColumn} LIKE ? AND ${prefix}exam_origin <> 'fe_exemption') OR ${e.sql} OR ${officialPaper('', year).sql})`)
        bindings.push(pattern, ...e.bindings, Number(year))
      } else if (track === 'exam-fe' && kind === 'official') {
        // An original IPA paper can reuse a licensed/canonical practice ID from
        // another year. Membership is the reviewed occurrence, never the ID.
        const p = officialPaper('', year)
        clauses.push(`((${prefix}source_type='official' AND ${idColumn} LIKE ?) OR ${p.sql})`)
        bindings.push(pattern, ...p.bindings)
      } else if (track === 'exam-sg' && kind === 'all') {
        clauses.push(`${prefix}source_type='official' AND ${idColumn} LIKE ?`)
        bindings.push(pattern)
      } else {
        clauses.push(`${idColumn} LIKE ?`)
        bindings.push(pattern)
      }
    } else if (track === 'exam-fe' && kind === 'official') {
      clauses.push(`(${prefix}source_type='official' OR ${idColumn} IN (SELECT canonical_question_id FROM fe_official_occurrences))`)
    }
  }
  return { sql: clauses.length ? '(' + clauses.join(' AND ') + ')' : '1', bindings }
}
