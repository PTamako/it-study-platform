/** Read a bounded UTF-8 body before JSON parsing or signature verification.
 * Content-Length is not trusted: browsers and service bindings can stream a
 * body without it. Cancel as soon as the actual byte limit is exceeded.
 */
export class BodyTooLargeError extends Error {
  constructor() { super('Request body exceeds its byte limit'); this.name = 'BodyTooLargeError' }
}

export async function readBoundedText(
  source: Request | Response, maxBytes: number, signal?: AbortSignal,
): Promise<string> {
  const reader = source.body?.getReader()
  if (!reader) return ''
  const chunks: Uint8Array[] = []
  let size = 0
  const aborted = () => { void reader.cancel().catch(() => {}) }
  signal?.addEventListener('abort', aborted, { once: true })
  try {
    if (signal?.aborted) throw new Error('Body read aborted')
    while (true) {
      const { value, done } = await reader.read()
      if (signal?.aborted) throw new Error('Body read aborted')
      if (done) break
      size += value.byteLength
      if (size > maxBytes) throw new BodyTooLargeError()
      chunks.push(value)
    }
    const bytes = new Uint8Array(size)
    let offset = 0
    for (const chunk of chunks) { bytes.set(chunk, offset); offset += chunk.byteLength }
    return new TextDecoder('utf-8', { fatal: true, ignoreBOM: false }).decode(bytes)
  } catch (error) {
    void reader.cancel().catch(() => {})
    throw error
  } finally {
    signal?.removeEventListener('abort', aborted)
    reader.releaseLock()
  }
}

export async function readJsonObject(source: Request | Response, maxBytes = 96000): Promise<Record<string, unknown>> {
  const value: unknown = JSON.parse(await readBoundedText(source, maxBytes))
  if (!value || typeof value !== 'object' || Array.isArray(value)) throw new Error('JSON object required')
  return value as Record<string, unknown>
}

/** A service binding must satisfy the whole response contract by the deadline,
 * including streamed body completion. Never follow a redirect with credentials.
 */
export async function serviceJson(
  service: Fetcher, request: Request, timeoutMs = 5000, maxBytes = 16384,
): Promise<Record<string, unknown> | null> {
  const controller = new AbortController()
  let timer: ReturnType<typeof setTimeout> | undefined
  const timeout = new Promise<null>(resolve => {
    timer = setTimeout(() => { controller.abort(); resolve(null) }, timeoutMs)
  })
  try {
    const work = (async () => {
      const response = await service.fetch(new Request(request, { signal: controller.signal, redirect: 'manual' }))
      if (response.status !== 200 || !response.ok || response.headers.has('location')) {
        void response.body?.cancel().catch(() => {})
        return null
      }
      const value: unknown = JSON.parse(await readBoundedText(response, maxBytes, controller.signal))
      return value && typeof value === 'object' && !Array.isArray(value)
        ? value as Record<string, unknown> : null
    })().catch(() => null)
    return await Promise.race([work, timeout])
  } finally {
    if (timer !== undefined) clearTimeout(timer)
  }
}
