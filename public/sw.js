const CACHE_NAME = 'zhixue-app-v5'
const APP_SHELL = ['/', '/manifest.webmanifest', '/icon-192.png', '/icon-512.webp']
const API_PREFIX = '/api/'

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    // The first page's scripts loaded before this worker could control it.
    // Save the built entry files as part of installation; caching only HTML
    // would make the first offline reload a blank page.
    await cacheAppDocument(await fetch('/', { cache: 'reload' }))
    const cache = await caches.open(CACHE_NAME)
    // An optional icon failure must not discard a complete offline shell.
    await Promise.all(APP_SHELL.filter(url => url !== '/').map(async (url) => {
      try {
        const response = await fetch(url, { cache: 'reload' })
        if (response.ok && response.type === 'basic') await cache.put(url, response)
      } catch {
        // A failed optional shell resource must not prevent the worker from installing.
      }
    }))
    await self.skipWaiting()
  })())
})

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const keys = await caches.keys()
    await Promise.all(keys.filter((key) => key.startsWith('zhixue-') && key !== CACHE_NAME)
      .map((key) => caches.delete(key)))
    // Remove stale timestamped version probes cached by older service workers.
    const currentCache = await caches.open(CACHE_NAME)
    const cachedRequests = await currentCache.keys()
    await Promise.all(cachedRequests.filter(request =>
      new URL(request.url).pathname === '/version.json')
      .map(request => currentCache.delete(request)))
    await self.clients.claim()
  })())
})

async function cacheSuccessfulResponse(request, response) {
  if (!response || !response.ok || response.type !== 'basic') return
  if (response.headers.get('cache-control')?.toLowerCase().includes('no-store')) return
  // An absent fingerprinted JSON asset may be rewritten to index.html with
  // HTTP 200. That is not a valid lesson and must never poison the PWA cache.
  const path = new URL(request.url).pathname
  if (!hasExpectedStaticType(path, response)) return
  const cache = await caches.open(CACHE_NAME)
  await cache.put(request, response.clone())
}

function hasExpectedStaticType(path, response) {
  const type = response.headers.get('content-type') || ''
  if (path.endsWith('.json')) return /\bapplication\/json\b/i.test(type)
  if (path.endsWith('.js') || path.endsWith('.mjs')) return /\b(?:text|application)\/(?:java|ecma)script\b/i.test(type)
  if (path.endsWith('.css')) return /\btext\/css\b/i.test(type)
  return true
}

async function cacheAppDocument(response) {
  if (!response.ok || response.type !== 'basic' ||
      !/\btext\/html\b/i.test(response.headers.get('content-type') || '')) {
    throw Error('Invalid app shell')
  }
  const html = await response.clone().text()
  const urls = new Set()
  // Vite emits same-origin, fingerprinted script/stylesheet/modulepreload
  // references in index.html. Do not prefetch arbitrary links or third parties.
  for (const match of html.matchAll(/<(?:script|link)\b[^>]*\b(?:src|href)\s*=\s*["']([^"']+)["'][^>]*>/gi)) {
    const url = new URL(match[1], self.location.origin)
    if (url.origin === self.location.origin && url.pathname.startsWith('/assets/') &&
        /\.(?:m?js|css)$/.test(url.pathname)) {
      url.hash = ''
      urls.add(url.href)
    }
  }
  if (![...urls].some(url => /\.m?js$/.test(new URL(url).pathname))) throw Error('Missing app entry')
  const cache = await caches.open(CACHE_NAME)
  await Promise.all([...urls].map(async url => {
    const request = new Request(url)
    const saved = await cache.match(request)
    if (saved?.ok && hasExpectedStaticType(new URL(url).pathname, saved)) return
    const asset = await fetch(request, { cache: 'reload' })
    if (!asset.ok || asset.type !== 'basic' ||
        asset.headers.get('cache-control')?.toLowerCase().includes('no-store') ||
        !hasExpectedStaticType(new URL(url).pathname, asset)) throw Error('Invalid app entry')
    await cache.put(request, asset)
  }))
  // Publish the shell only after every entry is durable. A failed install or
  // interrupted release cannot replace the previous working offline document.
  await cache.put('/', response)
}

self.addEventListener('fetch', (event) => {
  const request = event.request
  const url = new URL(request.url)

  // Never cache API responses, authenticated/personal data, writes, or third-party requests.
  if (request.method !== 'GET' || url.origin !== self.location.origin || url.pathname.startsWith(API_PREFIX)) return
  // version.json?ts=<timestamp> is fetched on every PWA resume. Never put those
  // unbounded cache-busting URLs into Cache Storage; the caller uses no-store.
  if (url.pathname === '/version.json') return

  if (request.mode === 'navigate') {
    // Prefer the newest app shell online; use the last cached shell when offline.
    event.respondWith((async () => {
      try {
        const response = await fetch(request)
        if (response.ok) {
          event.waitUntil(cacheAppDocument(response.clone()).catch(() => {}))
        }
        return response
      } catch {
        return (await caches.match('/')) || new Response('目前处于离线状态，应用页面尚未缓存。请联网打开一次后重试。', {
          status: 503,
          headers: { 'content-type': 'text/plain; charset=utf-8' },
        })
      }
    })())
    return
  }

  // Network-first manifests prevent yesterday's hashes from being served
  // after a deployment. Only reuse an offline manifest when its paired
  // immutable card file is already cached on this device.
  if (url.pathname === '/language-cards/manifest.json' ||
      url.pathname === '/learner-lexicon/manifest.json') {
    event.respondWith((async () => {
      try {
        const response=await fetch(request,{cache:'no-store'})
        if (!response.ok || !/\bapplication\/json\b/i.test(response.headers.get('content-type')||''))
          throw Error('not-a-static-manifest')
        event.waitUntil(cacheSuccessfulResponse(request,response.clone()).catch(()=>{}))
        return response
      } catch {
        const saved=await caches.match(request)
        if (saved) {
          try {
            const data=await saved.clone().json()
            const dir=url.pathname.split('/')[1]
            const complete=await Promise.all(['ja','en'].map(lang=>
              typeof data[lang]==='string' &&
              data[lang].startsWith('/'+dir+'/'+lang+'.') ? caches.match(data[lang]) : null))
            if (complete.some(Boolean)) return saved
          } catch { /* stale or corrupted manifest: never serve */ }
        }
        return Response.error()
      }
    })())
    return
  }

  // Cache-first for immutable JS and well-formed hashed lesson/lexicon JSON.
  if (url.pathname.startsWith('/assets/') ||
      /^\/(?:language-cards|learner-lexicon)\/(?:ja|en)\.[a-f0-9]{16}\.json$/.test(url.pathname)) {
    event.respondWith((async () => {
      const cached = await caches.match(request)
      if (cached && hasExpectedStaticType(url.pathname, cached)) return cached
      const response = await fetch(request)
      if (response.ok) await cacheSuccessfulResponse(request, response.clone()).catch(() => {})
      return response
    })())
    return
  }

  event.respondWith((async () => {
    try {
      const response = await fetch(request)
      if (response.ok) event.waitUntil(cacheSuccessfulResponse(request, response.clone()).catch(() => {}))
      return response
    } catch {
      return (await caches.match(request)) || Response.error()
    }
  })())
})
