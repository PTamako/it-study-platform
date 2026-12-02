// Validation of saved active mock exams is intentionally independent of Vue.
// Never silently resume an incomplete or mismatched question list.
export type MockSnapshot<T> = {
  track: 'exam-sg' | 'exam-fe'
  section: 'SG' | 'A' | 'B'
  questions: T[]
  answers: Record<string, string>
  started_at: number
  deadline: number
  duration_minutes: number
}
export function parseMockSnapshot<T>(raw: unknown): MockSnapshot<T> | null {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return null
  const s = raw as Record<string, unknown>
  if (s.track !== 'exam-sg' && s.track !== 'exam-fe') return null
  if (s.track === 'exam-sg' ? s.section !== 'SG' : s.section !== 'A' && s.section !== 'B') return null
  const required = s.section === 'B' ? 20 : 60
  const expectedMinutes = s.track === 'exam-sg' ? 120 : s.section === 'A' ? 90 : 100
  if (s.duration_minutes !== expectedMinutes
    || !Number.isSafeInteger(s.started_at) || Number(s.started_at) <= 0 || !Number.isSafeInteger(s.deadline)
    || (s.deadline as number) !== (s.started_at as number) + expectedMinutes * 60_000
    || !Array.isArray(s.questions) || s.questions.length !== required
    || !s.answers || typeof s.answers !== 'object' || Array.isArray(s.answers)) return null
  const questions = s.questions as Array<Record<string, unknown>>
  const ids = new Set<string>()
  const optionIds = new Map<string, Set<string>>()
  for (const q of questions) {
    if (!q || typeof q !== 'object' || Array.isArray(q) || typeof q.id !== 'string' || !q.id.trim()
      || typeof q.prompt !== 'string' || !q.prompt.trim()
      || (q.answer !== undefined && typeof q.answer !== 'string')
      || q.track_id !== s.track || !Array.isArray(q.options) || q.options.length < 2
      || (q.answer !== undefined && !q.options.some((option: unknown) => option && typeof option === 'object' &&
        (option as { id?: unknown }).id === q.answer))
      || ids.has(q.id)) return null
    const choices = new Set<string>()
    for (const option of q.options) {
      if (!option || typeof option !== 'object' || Array.isArray(option)
        || typeof option.id !== 'string' || !option.id || option.id.length > 10
        || typeof option.text !== 'string' || !option.text.trim() || choices.has(option.id)) return null
      choices.add(option.id)
    }
    // Older compatible snapshots may omit section metadata. When present it
    // must agree with the saved paper; never relabel a B paper as an A paper.
    if (q.exam_section !== undefined && (q.exam_section !== 'A' && q.exam_section !== 'B'
      || s.section !== 'SG' && q.exam_section !== s.section)) return null
    ids.add(q.id)
    optionIds.set(q.id, choices)
  }
  if (s.section === 'SG' && questions.every(q => q.exam_section !== undefined)
    && (questions.filter(q => q.exam_section === 'A').length !== 48
      || questions.filter(q => q.exam_section === 'B').length !== 12)) return null
  const answers = s.answers as Record<string, unknown>
  for (const [id, answer] of Object.entries(answers)) {
    if (!ids.has(id) || typeof answer !== 'string' || answer.length > 10
      || answer !== '' && !optionIds.get(id)?.has(answer)) return null
  }
  return s as unknown as MockSnapshot<T>
}
