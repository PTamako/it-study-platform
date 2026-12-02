#!/usr/bin/env node
// A generated-output cache is an optimization, never a substitute for the
// complete tests, local D1 migration validation, or artifact integrity checks.
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { readFileSync, statSync } from 'node:fs'
import { join } from 'node:path'
import { gunzipSync } from 'node:zlib'

const sourceManifest = JSON.parse(readFileSync('data/tatoeba/manifest.json', 'utf8'))
assert.match(sourceManifest.sha256, /^[a-f0-9]{64}$/)
assert.equal(sourceManifest.file, 'tatoeba.' + sourceManifest.sha256 + '.json.gz')
const compressedSource = readFileSync(join('data/tatoeba', sourceManifest.file))
assert.equal(createHash('sha256').update(compressedSource).digest('hex'), sourceManifest.sha256)
const rawSource = gunzipSync(compressedSource)
assert.equal(createHash('sha256').update(rawSource).digest('hex'), sourceManifest.content_sha256)
const frozenSource = JSON.parse(rawSource)
const frozenCards = new Map(frozenSource.cards.map(card => [card.id, card]))
assert.equal(frozenCards.size, 10000, 'Frozen sentence selection must have 10,000 unique IDs')

for (const name of [
  '0081_language_sentence_cards.sql',
  '0082_refresh_language_sentence_annotations.sql',
  '0084_refresh_contextual_bilingual_annotations.sql',
  '0087_rebuild_contextual_bilingual_sentence_cards.sql',
  '0115_refresh_precise_bilingual_annotations.sql',
]) {
  const path = join('migrations', name)
  assert.ok(statSync(path).size > 4096, 'Missing or truncated language migration: ' + path)
}

for (const [folder, count] of [['language-cards', 5000], ['learner-lexicon', 3000]]) {
  const manifest = JSON.parse(readFileSync(join('public', folder, 'manifest.json'), 'utf8'))
  assert.equal(manifest.version, 1, 'Unexpected ' + folder + ' manifest version')
  assert.equal(manifest.source_snapshot_sha256, sourceManifest.sha256, 'Stale source snapshot in ' + folder)
  for (const lang of ['ja', 'en']) {
    const route = manifest[lang]
    assert.equal(typeof route, 'string', 'Missing asset route for ' + lang)
    assert.match(route, new RegExp('^/' + folder + '/' + lang + '\\.[a-f0-9]{16}\\.json$'))
    const path = join('public', route.slice(1))
    const raw = readFileSync(path, 'utf8')
    assert.ok(raw.endsWith('\n'), 'Missing final newline: ' + path)
    const checksum = createHash('sha256').update(raw.slice(0, -1)).digest('hex').slice(0, 16)
    assert.equal(route, '/' + folder + '/' + lang + '.' + checksum + '.json',
      'Asset filename fingerprint does not match content: ' + path)
    const data = JSON.parse(raw)
    assert.ok(Array.isArray(data.items), 'Invalid items payload: ' + path)
    if (folder === 'language-cards') {
      assert.equal(data.items.length, count, 'Sentence count mismatch: ' + path)
      assert.equal(new Set(data.items.map(card => card.id)).size, count, 'Duplicate sentence IDs: ' + path)
      for (const card of data.items) {
        const frozen = frozenCards.get(card.id)
        assert.ok(frozen, 'Sentence ID not in the reviewed snapshot: ' + card.id)
        assert.equal(card.language, lang, 'Sentence served under the wrong language: ' + card.id)
        assert.equal(card.language, frozen.language)
        assert.equal(card.term, frozen.text, 'Sentence source text drifted: ' + card.id)
        assert.equal(card.meaning_zh, frozen.translation_text, 'Chinese source text drifted: ' + card.id)
        assert.equal(card.category, frozen.category)
        assert.equal(card.source_url, 'https://tatoeba.org/en/sentences/show/' + frozen.sentence_id)
      }
    } else {
      assert.ok(data.items.length >= count, 'Truncated learner dictionary: ' + path)
      for (const word of data.items) {
        if (word.example_provenance !== 'tatoeba-direct-chinese-link') continue
        const key = lang === 'en' ? word.term.trim().toLowerCase() : word.term.trim()
        const frozen = frozenSource.lexicon_examples[lang][key]
        assert.ok(frozen, 'Dictionary example absent from source snapshot: ' + key)
        assert.equal(frozen.link_verification, 'direct-link-verified')
        assert.equal(word.example, frozen.text)
        assert.equal(word.example_meaning_zh, frozen.translation_text)
        assert.equal(word.example_source_url, 'https://tatoeba.org/en/sentences/show/' + frozen.sentence_id)
        assert.deepEqual(word.example_translation_source_urls,
          frozen.translation_sentence_ids.map(id => 'https://tatoeba.org/en/sentences/show/' + id))
        assert.equal(word.example_review_status, 'source-linked-unreviewed-sense')
      }
    }
  }
}
console.log('Generated language SQL and four content-addressed public datasets verified.')
