/** Strict source-sitting presentations for FE public legacy and exemption papers.
 * The actor's stable canonical question ID and answer ID must NEVER change:
 * both exam history and per-user review state depend on them.
 */
export type PresentationFilter = { source?: string; year?: string; paper?: string; sitting?: string }
export type FeQuestionRow = Record<string, unknown>

type Image = { src: string; alt: string; caption?: string }
type Option = { id: string; text: string }

type Overlay = { prompt: string; options: Option[]; explanation?: string; media?: Image[] }

function sourceView(source: unknown, answer: string, officialAnswer: string, canonicalOptions: Option[]):
  { overlay: Overlay; labels: Record<string,string> } | null {
  if (!source || typeof source !== 'string' || source.length > 32000) return null
  let overlay: unknown
  try { overlay = JSON.parse(source) } catch { return null }
  if (!overlay || typeof overlay !== 'object' || Array.isArray(overlay)) return null
  const view = overlay as Record<string,unknown>
  if (typeof view.prompt !== 'string' || view.prompt.trim().length < 6 || view.prompt.length > 10000 ||
      !Array.isArray(view.options) || view.options.length !== canonicalOptions.length || view.options.length < 2 || view.options.length > 10) return null
  const ids = canonicalOptions.map(o=>o.id)
  const options = view.options as Option[]
  if (options.some(o=>!o || typeof o.id !== 'string' || typeof o.text !== 'string' ||
      !o.text.trim() || o.text.length > 2500 || !ids.includes(o.id)) ||
      new Set(options.map(o=>o.id)).size !== ids.length) return null
  const officialIndex = 'abcd'.indexOf(officialAnswer)
  if (officialIndex < 0 || options[officialIndex]?.id !== answer) return null
  if (view.explanation !== undefined && (typeof view.explanation !== 'string' || view.explanation.length > 8000)) return null
  let media: Image[] = []
  if (view.media !== undefined) {
    if (!Array.isArray(view.media) || view.media.length > 4) return null
    for (const item of view.media as Image[]) {
      if (!item || typeof item.src !== 'string' || !/^\/ipa\/[a-zA-Z0-9_\-\/]+\.png$/.test(item.src) ||
          typeof item.alt !== 'string' || !item.alt.trim() || item.alt.length > 160 ||
          (item.caption !== undefined && (typeof item.caption !== 'string' || item.caption.length > 400))) return null
    }
    media = view.media as Image[]
  }
  const labels: Record<string,string> = {}
  options.forEach((option,index)=> { labels[option.id] = 'アイウエオカキクケコ'[index] })
  return { overlay: { prompt: view.prompt, options, media, ...(typeof view.explanation === 'string' ? {explanation: view.explanation} : {}) }, labels }
}

export async function officialPapers(db: D1Database,year: string) {
  if (year && !/^20[0-2][0-9]$/.test(year)) throw new Error('INVALID_YEAR')
  const data = await db.prepare(
    `SELECT p.paper_id, p.calendar_year, p.season, p.title, p.question_url, p.answer_url,
       COUNT(o.original_question) AS available_positions,
       COUNT(DISTINCT o.canonical_question_id) AS distinct_questions
     FROM fe_official_papers p
     LEFT JOIN fe_official_occurrences o ON o.paper_id=p.paper_id
     WHERE (?='' OR p.calendar_year=CAST(? AS INTEGER))
     GROUP BY p.paper_id ORDER BY p.calendar_year DESC,p.season DESC`
  ).bind(year,year).all()
  return data.results
}

export async function attachFeSourcePresentations(db:D1Database,rows:FeQuestionRow[],filter:PresentationFilter): Promise<FeQuestionRow[]> {
  if (!rows.length || !(filter.paper && filter.source==='official') && !(filter.sitting && filter.source==='exemption')) return rows
  const ids=rows.map(row=>String(row.id))
  const placeholders=ids.map(()=>'?').join(',')
  const paper=Boolean(filter.paper)
  const table=paper?'fe_official_occurrences':'fe_exemption_occurrences'
  const selector=paper?'paper_id':'sitting_date'
  const orderBy=paper?'original_question':'original_question'
  const data=await db.prepare(
    `SELECT original_question,canonical_question_id,official_answer,question_url,presentation_json
     FROM ${table} WHERE ${selector}=? AND canonical_question_id IN (${placeholders})
     ORDER BY ${orderBy}`
  ).bind(paper?filter.paper:filter.sitting,...ids).all()
  const found=new Map<string,FeQuestionRow>()
  for(const row of data.results as FeQuestionRow[]) if (!found.has(String(row.canonical_question_id))) found.set(String(row.canonical_question_id),row)
  return rows.map(row=>{
    const source=found.get(String(row.id))
    if (!source) throw new Error('MISSING_SOURCE_OCCURRENCE')
    const originalQuestion=Number(source.original_question)
    const options=JSON.parse(String(row.options_json||'[]')) as Option[]
    const answer=JSON.parse(String(row.answer_json||'null')) as string
    const view=sourceView(source.presentation_json,answer,String(source.official_answer),options)
    // Do not pretend to show an original-paper transcript unless all option IDs
    // and the official key agree with the stored canonical correct answer.
    if (source.presentation_json && !view) throw new Error('INVALID_SOURCE_PRESENTATION')
    return {
      ...row,original_question:originalQuestion,
      original_source_url:String(source.question_url),
      original_paper_id:paper?filter.paper:filter.sitting,
      source_view_verified:Boolean(view),
      ...(view?{
        prompt:view.overlay.prompt,
        options_json:JSON.stringify(view.overlay.options),
        option_label_map:view.labels,
        media:view.overlay.media,
        ...(view.overlay.explanation?{explanation:view.overlay.explanation}:{})
      }:{})
    }
  })
}
