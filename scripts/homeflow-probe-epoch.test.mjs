import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { stripTypeScriptTypes } from 'node:module'
import vm from 'node:vm'

// Execute the real Vue identity transition and probe functions. Network/body
// promises resolve independently so a late rejection cannot look synchronous.
const app = readFileSync(new URL('../src/App.vue', import.meta.url), 'utf8')
const begin = app.indexOf('function quarantineLegacyStudy(userId:string)')
const end = app.indexOf('const authConfigured =', begin)
assert.ok(begin >= 0 && end > begin)
const source = stripTypeScriptTypes(app.slice(begin, end), { mode: 'strip' })
const actorA = '11111111-1111-4111-8111-111111111111'
const actorB = '22222222-2222-4222-8222-222222222222'
const deferred = () => {
  let resolve, reject
  const promise = new Promise((yes, no) => { resolve = yes; reject = no })
  return { promise, resolve, reject }
}
function runtime(initialActor = null) {
  const effects = [], originalStorage = new Map([['zhixue:actor:' + actorB + ':zhixue:mock-pending-v1', 'original unanswered submission']])
  const refs = {
    homeflowIdentityUser: initialActor, authenticated: !initialActor, legacyRequiresPassword: Boolean(initialActor),
    authConnectionUnavailable: false, authPassword: 'unfinished legacy input',
    mockStarted: false, mockSyncing: false, practiceSaving: false, scenarioSubmitting: false, examHistorySyncing: false,
  }
  const sandbox = {
    ...Object.fromEntries(Object.entries(refs).map(([key, value]) => [key, { value }])),
    homeflowProbeGeneration: 0, legacyOperationGeneration: 7,
    dailyHydrationRun: 1, masterySyncGeneration: 2, dailyWordHydrationRun: 3,
    mockTimer: undefined, LEGACY_QUARANTINE: 'zhixue:legacy-cache-quarantine-v1',
    localStorage: { setItem: (key, value) => { effects.push(['storage', key, value]); originalStorage.set(key, value) } },
    clearInterval: () => effects.push(['clearTimer']),
    classicStudyTransport: { clear: () => effects.push(['clearTransport']) },
    resetVisiblePersonalStudyState: () => effects.push(['resetVisibleState']),
    hydrateClassicActorData: actor => effects.push(['hydrate', actor]),
  }
  vm.createContext(sandbox)
  vm.runInContext(source + '\nthis.probe=probeHomeflowIdentity;this.identityChanged=onHomeflowIdentityChanged;', sandbox)
  const snapshot = () => ({
    refs: Object.fromEntries(Object.keys(refs).map(key => [key, sandbox[key].value])),
    epochs: [sandbox.homeflowProbeGeneration, sandbox.legacyOperationGeneration, sandbox.dailyHydrationRun, sandbox.masterySyncGeneration, sandbox.dailyWordHydrationRun],
    effects: structuredClone(effects), storage: [...originalStorage],
  })
  return { sandbox, snapshot }
}
const response = actor => ({ status: 200, ok: true, json: async () => ({ identity: { user_id: actor } }) })

for (const failure of ['fetch rejects', 'JSON decoding rejects']) {
  test(`older probe ${failure} after a newer successful probe cannot change the new actor or epochs`, async () => {
    const { sandbox, snapshot } = runtime()
    const pending = deferred(), reading = deferred()
    sandbox.fetch = failure === 'fetch rejects' ? () => pending.promise : async () => ({ status: 200, ok: true,
      json: () => { reading.resolve(); return pending.promise } })
    const older = sandbox.probe()
    if (failure === 'JSON decoding rejects') await reading.promise
    sandbox.fetch = async () => response(actorB)
    assert.equal(await sandbox.probe(), true)
    sandbox.mockStarted.value = true
    const current = snapshot()
    pending.reject(new SyntaxError('late response failure'))
    assert.equal(await older, true)
    assert.deepEqual(snapshot(), current, 'late failures cannot mutate the freshly verified identity or its active exam')
  })
}

for (const result of [response(actorA), { status: 409, ok: false }, { status: 401, ok: false }]) {
  test(`independent identity change invalidates a pending ${result.status} probe response`, async () => {
    const { sandbox, snapshot } = runtime()
    const pending = deferred()
    sandbox.fetch = () => pending.promise
    const older = sandbox.probe()
    sandbox.identityChanged(actorB)
    sandbox.mockStarted.value = true
    const current = snapshot()
    pending.resolve(result)
    assert.equal(await older, true)
    assert.deepEqual(snapshot(), current, 'an old success or transport ACCOUNT_CHANGED response must not replace/clear the new actor')
  })
}

test('logout invalidates a pending successful probe so an earlier account cannot reopen', async () => {
  const { sandbox, snapshot } = runtime(actorA)
  const pending = deferred()
  sandbox.fetch = () => pending.promise
  const older = sandbox.probe()
  sandbox.identityChanged(null)
  assert.equal(sandbox.homeflowIdentityUser.value, null)
  assert.equal(sandbox.authenticated.value, false)
  const signedOut = snapshot()
  pending.resolve(response(actorA))
  assert.equal(await older, false)
  assert.deepEqual(snapshot(), signedOut)
})

test('same-actor revalidation also invalidates an older failing identity request', async () => {
  const { sandbox, snapshot } = runtime(actorA)
  const pending = deferred()
  sandbox.fetch = () => pending.promise
  const older = sandbox.probe()
  sandbox.identityChanged(actorA)
  const revalidated = snapshot()
  pending.reject(Error('older connectivity failure'))
  assert.equal(await older, true)
  assert.deepEqual(snapshot(), revalidated)
})

test('a rejected old JSON body after a separately verified identity event preserves that identity', async () => {
  const { sandbox, snapshot } = runtime()
  const pending = deferred(), reading = deferred()
  sandbox.fetch = async () => ({ status: 200, ok: true, json: () => { reading.resolve(); return pending.promise } })
  const older = sandbox.probe()
  await reading.promise
  sandbox.identityChanged(actorB)
  const current = snapshot()
  pending.reject(new SyntaxError('truncated earlier identity body'))
  assert.equal(await older, true)
  assert.deepEqual(snapshot(), current)
})

for (const failure of ['network', 'malformed JSON']) {
  test(`the current ${failure} failure still closes unverified legacy data and retains the stored submission`, async () => {
    const { sandbox, snapshot } = runtime()
    sandbox.fetch = failure === 'network' ? async () => { throw Error('offline') }
      : async () => ({ status: 200, ok: true, json: async () => { throw new SyntaxError('invalid current body') } })
    assert.equal(await sandbox.probe(), false)
    assert.equal(sandbox.authenticated.value, false)
    assert.equal(sandbox.legacyRequiresPassword.value, true)
    assert.equal(sandbox.authConnectionUnavailable.value, true)
    assert.equal(sandbox.legacyOperationGeneration, 8)
    assert.ok(snapshot().storage.some(([key, value]) => key.endsWith('mock-pending-v1') && value === 'original unanswered submission'))
    assert.ok(snapshot().storage.some(([key, value]) => key === sandbox.LEGACY_QUARANTINE && value === '1'))
  })
}
