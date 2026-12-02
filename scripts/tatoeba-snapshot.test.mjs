import test from 'node:test'
import assert from 'node:assert/strict'
import { spawnSync } from 'node:child_process'

test('frozen public corpus is complete, hash-checked, reproducible offline and cannot rewrite historical fixtures', () => {
  const source = String.raw`
import contextlib
import hashlib
import io
import json
import sys
import tempfile
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path("scripts").resolve()))
import tatoeba_snapshot as snapshots
import generate_language_sentence_seed as generator

payload, manifest = snapshots.load_snapshot()
assert manifest["counts"] == {"ja": 5000, "en": 5000}
assert len({row["id"] for row in payload["cards"]}) == 10000
all_pairs = payload["cards"] + [pair for entries in payload["lexicon_examples"].values() for pair in entries.values()]
unverified = [pair for pair in all_pairs if pair["link_verification"] != "direct-link-verified"]
assert manifest["unverified_source_pairs"] == len(unverified)
assert all(not pair["translation_sentence_ids"] for pair in unverified), "Unknown Chinese IDs must never be invented"
assert all(pair["translation_sentence_ids"] for pair in all_pairs if pair["link_verification"] == "direct-link-verified")
index = snapshots.example_index(payload, manifest)
assert index["matched"] == manifest["verified_lexicon_examples"]
for language, entries in payload["lexicon_examples"].items():
    assert all(term not in index["languages"][language] for term,pair in entries.items()
               if pair["link_verification"] != "direct-link-verified"), "Unverified pairs must not be promoted to attested examples"
assert all(example["example_translation_source_urls"]
           and example["example_review_status"] == "source-linked-unreviewed-sense"
           for entries in index["languages"].values() for example in entries.values())

with tempfile.TemporaryDirectory(prefix="tatoeba-snapshot-test-") as temporary:
    root = Path(temporary)
    copied = root / "snapshot"
    copied.mkdir()
    source_path = snapshots.DEFAULT_MANIFEST.parent / manifest["file"]
    compressed = source_path.read_bytes()
    (copied / manifest["file"]).write_bytes(compressed)
    copied_manifest = copied / "manifest.json"
    copied_manifest.write_text(json.dumps(manifest))
    with patch("urllib.request.urlopen", side_effect=AssertionError("Normal build attempted network access")):
        assert snapshots.load_snapshot(copied_manifest)[1] == manifest
        corrupted = bytearray(compressed)
        corrupted[len(corrupted) // 2] ^= 1
        (copied / manifest["file"]).write_bytes(corrupted)
        try:
            snapshots.load_snapshot(copied_manifest)
        except ValueError as error:
            assert "SHA-256 mismatch" in str(error)
        else:
            raise AssertionError("Corrupt source snapshot was accepted")
        (copied / manifest["file"]).write_bytes(compressed)
        copied_manifest.write_text(json.dumps({**manifest, "file": "../source.json.gz"}))
        try:
            snapshots.load_snapshot(copied_manifest)
        except ValueError as error:
            assert "content-addressed and local" in str(error)
        else:
            raise AssertionError("Manifest path traversal was accepted")
        copied_manifest.write_text(json.dumps(manifest))

        build = root / "build"
        (build / "migrations").mkdir(parents=True)
        generator.ROOT = build
        for name in ("OUT", "OUT_REFRESH", "OUT_REFRESH_LATEST", "OUT_REBUILD", "OUT_PRECISION_REFRESH"):
            setattr(generator, name, build / "migrations" / getattr(generator, name).name)
        def hashes():
            return {str(path.relative_to(build)): hashlib.sha256(path.read_bytes()).hexdigest()
                    for path in build.rglob("*") if path.is_file()}
        with patch.object(sys, "argv", ["generate_language_sentence_seed.py"]), contextlib.redirect_stdout(io.StringIO()):
            generator.main()
            first = hashes()
            generator.main()
            assert hashes() == first, "Same frozen source produced different artifacts"
        assert len([path for path in first if path.startswith("migrations/")]) == 5
        protected = generator.OUT
        original = protected.read_bytes()
        try:
            snapshots.write_immutable_fixture(protected, "different corpus")
        except ValueError as error:
            assert "refusing to rewrite" in str(error)
        else:
            raise AssertionError("Historical generated migration was overwritten")
        assert protected.read_bytes() == original
        try:
            snapshots.write_snapshot(payload, snapshots.DEFAULT_MANIFEST.parent)
        except FileExistsError:
            pass
        else:
            raise AssertionError("Active snapshot manifest was replaced")
print("Verified all 10,000 public sentence identities, explicit Chinese source-link status, offline determinism and immutable fixture protection")
`
  const result = spawnSync('python3', ['-c', source], { encoding: 'utf8', timeout: 120000 })
  assert.equal(result.status, 0, [result.stdout, result.stderr].filter(Boolean).join('\n'))
})
