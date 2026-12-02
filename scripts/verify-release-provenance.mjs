#!/usr/bin/env node
import { resolve } from 'node:path'
import { pathToFileURL } from 'node:url'

// A manual dispatch is an authorization to release, not evidence that its ref
// is reviewed. Run this both before the build and immediately before D1 writes.
export async function verifyReleaseProvenance({ repository, sha, ref, token, request = fetch }) {
  if (!/^[\w.-]+\/[\w.-]+$/.test(repository || '')) throw new Error('Invalid release repository')
  if (!/^[a-f0-9]{40}$/.test(sha || '')) throw new Error('An exact 40-character release SHA is required')
  if (ref !== 'refs/heads/main') throw new Error('Production releases must run from refs/heads/main')
  const api = async path => {
    const response = await request(`https://api.github.com/repos/${repository}/${path}`, {
      headers: {
        ...(token ? { authorization: `Bearer ${token}` } : {}),
        accept: 'application/vnd.github+json',
        'x-github-api-version': '2022-11-28',
      },
      signal: AbortSignal.timeout(15000),
    })
    if (!response.ok) throw new Error(`Cannot verify release provenance: HTTP ${response.status}`)
    return response.json()
  }
  const main = await api('branches/main')
  if (main.commit?.sha !== sha) throw new Error('Release SHA is no longer the current main commit; start a fresh release')
  const associated = await api(`commits/${sha}/pulls?per_page=100`)
  const pr = Array.isArray(associated) && associated.find(item => item.merged_at &&
    item.base?.ref === 'main' && item.base?.repo?.full_name === repository && item.merge_commit_sha === sha)
  if (!pr || !/^[a-f0-9]{40}$/.test(pr.head?.sha || '')) {
    throw new Error('Production deployment blocked: exact release commit must originate from a PR merged into main')
  }
  const runs = await api(`actions/workflows/validate-pr.yml/runs?event=pull_request&head_sha=${pr.head.sha}&per_page=100`)
  const candidates = (runs.workflow_runs || []).filter(run =>
    run.head_sha === pr.head.sha && run.event === 'pull_request' &&
    run.repository?.full_name === repository && Array.isArray(run.pull_requests) &&
    // GitHub may remove PR associations after merge. The merged PR's exact head
    // SHA, repository and workflow remain mandatory even when this list is empty.
    (!run.pull_requests.length || run.pull_requests.some(item => item.number === pr.number)))
    .sort((a, b) => b.id - a.id)
  const run = candidates[0]
  // Never silently select an older green run when a newer run failed or is pending.
  if (!run || run.status !== 'completed' || run.conclusion !== 'success') {
    throw new Error('The latest full PR validation for this exact head SHA must have succeeded')
  }
  const result = await api(`actions/runs/${run.id}/jobs?filter=latest&per_page=100`)
  for (const name of ['Fast identity and type checks', 'validate']) {
    const job = result.jobs?.find(item => item.name === name)
    if (!job || job.status !== 'completed' || job.conclusion !== 'success') {
      throw new Error(`Required validation job did not pass: ${name}`)
    }
  }
  return { repository, sha, pullRequest: pr.number, testedHead: pr.head.sha, validationRunId: run.id }
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  verifyReleaseProvenance({
    repository: process.env.GITHUB_REPOSITORY,
    sha: process.env.GITHUB_SHA,
    ref: process.env.GITHUB_REF,
    token: process.env.GH_TOKEN,
  }).then(result => console.log(JSON.stringify(result))).catch(error => {
    console.error(error.message)
    process.exitCode = 1
  })
}
