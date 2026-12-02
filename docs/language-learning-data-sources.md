# Language-learning data sources and licensing

The 6,000-card seed migration is generated from pinned open data sources; the generated rows are not placeholders.

## Japanese (3,000 cards)
- **OpenJLPT** at commit \`0d1d3410bec90bd4098a7c72de820543cb4f707c\`, providing Japanese spelling, reading, community JLPT reference level, and Japanese examples. Dataset license: **CC BY-SA 4.0**. Levels are community references, not official JLPT vocabulary lists.
- **Tomoshi open dictionary data**, release \`v2026-10-13\`, provides Chinese glosses for JMdict-derived entries. Its Chinese gloss layer and JMdict-derived data are published under **CC BY-SA 4.0**; attribution includes EDRDG/JMdict and Tomoshi/Y1Z.
- Example sentences are sourced from Tatoeba and retain a per-sentence link using the Tatoeba sentence ID. Tatoeba text is licensed under **CC BY 2.0 FR**; each sentence page links to its individual contributors.
- Sources: https://github.com/evanclan/OpenJLPT, https://github.com/tomoshi-app/tomoshi-dict-data/releases/tag/v2026-10-13, and https://tatoeba.org.
- The language module displays upstream attribution and relevant license links; the derivative Japanese learning data remains under CC BY-SA 4.0.

## English (3,000 cards)
- **ECDICT** at commit \`bc015ed2e24a7abef49fc6dbbb7fe32c1dadaf8b\`, providing headwords, phonetics, Chinese translations, definitions, and frequency/core-vocabulary metadata. The 3,000 selected entries are grouped into three 1,000-word learning bands after core/frequency ranking. License: MIT.
- Source: https://github.com/skywind3000/ECDICT

## Modifications
The generator selects unique headwords, groups them into learning categories, trims long definitions, and imports 3,000 cards per language. Japanese examples remain Japanese; English examples are not mislabeled as Chinese. The Japanese deck is a modified derivative of CC BY-SA data and must retain compatible share-alike terms and upstream attribution when redistributed.


## Sentence-first curriculum
- The language-learning module uses 5,000 Japanese and 5,000 English sentences from Tatoeba, with Chinese translations and a source URL on every card.
- Categories are limited to `日常句子` and `职场语言`. Workplace classification uses explicit keyword rules; unmatched sentences remain in the daily category rather than being falsely labeled.
- Vocabulary and grammar highlights are curated-rule study aids, not authoritative linguistic parsing. Legacy vocabulary rows and progress remain stored, but the language UI shows sentence cards only.

## Reproducible sentence and dictionary examples

`data/tatoeba/manifest.json` pins a compressed, content-addressed public source
snapshot. The snapshot keeps the published 10,000 sentence card IDs, original
Japanese/English text, Chinese text, categories, and the source ID of each
sentence. It also freezes the attributable example pairs used by the learner
dictionary. It contains no account, session, review, or other personal data.

Every pair records the Chinese sentence IDs that actually have a direct link
in the recorded Tatoeba export. If more than one linked Chinese sentence has
the same text, all matching IDs are retained. A missing or changed upstream
record must be marked `published-pair-not-revalidated`, never given an invented
Chinese ID or silently described as verified. Source linkage is distinct from
linguistic or word-sense correctness; dictionary examples remain
`source-linked-unreviewed-sense`.

The manifest includes SHA-256 hashes of the compressed snapshot and its
uncompressed contents, the stable card-ID set, and the source counts. The
snapshot records the original archive URLs, byte sizes, and SHA-256 hashes,
along with its capture time and the source release. Source and Chinese sentence
pages provide contributor attribution. The text retains Tatoeba's
[CC BY 2.0 FR license](https://creativecommons.org/licenses/by/2.0/fr/) and
[terms of use](https://tatoeba.org/en/terms_of_use).

Normal local, CI, and deployment builds run:

```sh
python scripts/generate_language_sentence_seed.py
python scripts/build_static_learner_dictionary.py
node scripts/verify-language-generated-artifacts.mjs
node scripts/audit-language-quality.mjs
```

These commands use the committed snapshot without downloading Tatoeba exports.
A missing or corrupt snapshot fails the build. The generated dictionary index
must match the same snapshot; a stale cached index fails validation. Both public
asset manifests identify their source snapshot. The verifier compares every
sentence ID, text, translation, category, and source URL with that snapshot.

The five historical generated SQL fixtures are created only when missing.
A normal build refuses to overwrite an existing fixture with different bytes.
These fixtures support clean local migration checks; they are not new migration
versions and must not be reapplied to production when their names already exist
in `d1_migrations`. Future source or annotation corrections require a new,
reviewed migration that updates records in place and retains learning history.

### Explicit source updates

To reselect a candidate from the downloaded public exports, use a new directory:

```sh
python scripts/generate_language_sentence_seed.py \
  --refresh-snapshot-output /tmp/tatoeba-candidate-YYYYMMDD \
  --source-cache-dir /tmp/tatoeba-exports-YYYYMMDD
```

This is the only generator mode that may download the moving upstream archives
when they are absent from the selected source cache (by default,
`/tmp/language-sentence-sources`). A new `--source-cache-dir` explicitly fetches
a later export. The resulting hashes
identify the exact inputs even if the upstream URLs change later. The command
writes a candidate snapshot and reports added/removed card IDs. It does not
replace the active manifest, generate deployment assets, modify SQL, or deploy.

`scripts/freeze_tatoeba_snapshot.py` can instead preserve an already reviewed
public selection. It accepts the two public sentence JSON files, two public
dictionary JSON files, the downloaded export directory, the reviewed release
identifier, and a new output directory. It verifies the original text and
Chinese links against those archives before creating the candidate.

Review candidate source statuses, counts, ID changes, attribution, and the
language-quality report before adoption. Keep the prior snapshot for historical
reproduction. Do not replace an old card or reset its spaced-repetition state
to make a new source selection fit a target count. Any deliberate additions or
corrections need their own migration and release verification.
