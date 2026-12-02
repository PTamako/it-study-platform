import test from 'node:test'
import assert from 'node:assert/strict'
import { verifyReleaseProvenance } from './verify-release-provenance.mjs'

const sha = 'a'.repeat(40)
const head = 'b'.repeat(40)
const repository = 'PTamako/it-study-platform'
const base = { repository, sha, ref: 'refs/heads/main' }
function fixture(change = () => {}) {
  const data = {
    main: { commit: { sha } },
    prs: [{ number: 205, merged_at: '2026-12-02T00:00:00Z', base: { ref: 'main', repo: { full_name: repository } }, head: { sha: head }, merge_commit_sha: sha }],
    runs: { workflow_runs: [{ id: 123, event: 'pull_request', head_sha: head, repository: { full_name: repository }, pull_requests: [{ number: 205 }], status: 'completed', conclusion: 'success' }] },
    jobs: { jobs: ['Fast identity and type checks', 'validate'].map(name => ({ name, status: 'completed', conclusion: 'success' })) },
  }
  change(data)
  return async url => {
    const value = url.includes('/branches/') ? data.main : url.includes('/commits/') ? data.prs : url.includes('/jobs?') ? data.jobs : data.runs
    return new Response(JSON.stringify(value), { status: 200 })
  }
}

test('manual release requires current main, merged PR and both successful validation jobs', async () => {
  assert.deepEqual(await verifyReleaseProvenance({ ...base, request: fixture() }), {
    repository, sha, pullRequest: 205, testedHead: head, validationRunId: 123,
  })
  assert.equal((await verifyReleaseProvenance({ ...base, request: fixture(data => { data.runs.workflow_runs[0].pull_requests = [] }) })).testedHead, head)
})

test('branch dispatch, abbreviated SHA and outdated main fail before release', async () => {
  await assert.rejects(verifyReleaseProvenance({ ...base, ref: 'refs/heads/feature', request: fixture() }), /refs\/heads\/main/)
  await assert.rejects(verifyReleaseProvenance({ ...base, sha: 'abc123', request: fixture() }), /exact 40-character/)
  await assert.rejects(verifyReleaseProvenance({ ...base, request: fixture(data => { data.main.commit.sha = head }) }), /current main/)
})

test('unmerged, unrelated and mismatched PRs never authorize deployment', async () => {
  for (const change of [
    data => { data.prs = [] },
    data => { data.prs[0].merged_at = null },
    data => { data.prs[0].base.ref = 'develop' },
    data => { data.prs[0].base.repo.full_name = 'another/repository' },
    data => { data.prs[0].merge_commit_sha = head },
  ]) await assert.rejects(verifyReleaseProvenance({ ...base, request: fixture(change) }), /must originate from a PR/)
})

test('CI of another SHA, another PR, skipped tests or a newer failed run blocks release', async () => {
  for (const change of [
    data => { data.runs.workflow_runs[0].head_sha = sha },
    data => { data.runs.workflow_runs[0].pull_requests = [{ number: 1 }] },
    data => { data.runs.workflow_runs[0].event = 'workflow_dispatch' },
    data => { data.runs.workflow_runs[0].status = 'in_progress' },
    data => { data.runs.workflow_runs.push({ ...data.runs.workflow_runs[0], id: 124, conclusion: 'failure' }) },
    data => { data.jobs.jobs[1].conclusion = 'skipped' },
    data => { data.jobs.jobs.pop() },
  ]) await assert.rejects(verifyReleaseProvenance({ ...base, request: fixture(change) }), /must have succeeded|did not pass/)
})

test('GitHub API failures fail closed without logging credentials', async () => {
  await assert.rejects(verifyReleaseProvenance({ ...base, token: 'private-fixture', request: async () => new Response('', { status: 403 }) }), /HTTP 403/)
})
