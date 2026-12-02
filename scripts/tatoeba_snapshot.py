#!/usr/bin/env python3
"""Read and publish content-addressed, public Tatoeba source snapshots.

Normal builds only read a committed, hash-checked snapshot. Archive downloads,
selection changes, and snapshot publication are explicit maintenance operations.
No user records or generated SQL are stored in these source snapshots.
"""
import gzip
import hashlib
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_MANIFEST = ROOT / "data/tatoeba/manifest.json"
LICENSE = {"identifier": "CC-BY-2.0-FR", "url": "https://creativecommons.org/licenses/by/2.0/fr/"}
SOURCE_URL = "https://tatoeba.org/en/sentences/show/"
COUNTS = {"ja": 5000, "en": 5000}
HASH = re.compile(r"^[a-f0-9]{64}$")


def canonical_bytes(value):
    return (json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":")) + "\n").encode("utf-8")


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def card_id(language, sentence_id):
    return language + "-sentence-" + hashlib.sha1((language + ":" + sentence_id).encode()).hexdigest()[:16]


def validate_pair(pair, language):
    if pair.get("language") != language or not str(pair.get("sentence_id", "")).isdigit():
        raise ValueError("Invalid source language or Tatoeba sentence ID")
    for field in ("text", "translation_text"):
        value = pair.get(field)
        if not isinstance(value, str) or not value.strip() or "\x00" in value:
            raise ValueError("Missing source text/Chinese translation")
    ids = pair.get("translation_sentence_ids")
    if not isinstance(ids, list) or len(ids) != len(set(ids)) or any(not isinstance(i, str) or not i.isdigit() for i in ids):
        raise ValueError("Invalid Chinese source sentence IDs")
    source_status = pair.get("source_verification")
    link_status = pair.get("link_verification")
    if source_status not in {"archive-exact", "published-text-not-in-current-export"}:
        raise ValueError("Missing source verification status")
    if link_status not in {"direct-link-verified", "published-pair-not-revalidated"}:
        raise ValueError("Missing translation-link verification status")
    if link_status == "direct-link-verified" and (not ids or source_status != "archive-exact"):
        raise ValueError("Unproven source pair incorrectly marked as direct-link verified")
    if link_status != "direct-link-verified" and ids:
        raise ValueError("Unverified translation must not claim an upstream ID")


def validate_snapshot(payload):
    if payload.get("schema_version") != 1 or payload.get("license") != LICENSE:
        raise ValueError("Unsupported Tatoeba snapshot schema or license")
    archives = payload.get("archives")
    if not isinstance(archives, list) or len(archives) != 2:
        raise ValueError("Both source archive hashes are required")
    expected_urls = {"https://downloads.tatoeba.org/exports/sentences.tar.bz2", "https://downloads.tatoeba.org/exports/links.tar.bz2"}
    if {entry.get("url") for entry in archives} != expected_urls:
        raise ValueError("Unexpected upstream archive URL")
    for archive in archives:
        if not HASH.fullmatch(archive.get("sha256", "")) or not isinstance(archive.get("bytes"), int) or archive["bytes"] <= 0:
            raise ValueError("Invalid source archive hash/size")
    cards = payload.get("cards")
    if not isinstance(cards, list):
        raise ValueError("Missing frozen sentence selection")
    seen, texts, counts = set(), {"ja": set(), "en": set()}, {"ja": 0, "en": 0}
    for row in cards:
        language = row.get("language")
        if language not in COUNTS:
            raise ValueError("Unexpected sentence language")
        validate_pair(row, language)
        if row.get("category") not in {"职场语言", "日常句子"}:
            raise ValueError("Invalid sentence category")
        if row.get("id") != card_id(language, row["sentence_id"]) or row["id"] in seen:
            raise ValueError("Unstable or duplicate sentence card ID")
        key = row["text"].casefold() if language == "en" else row["text"]
        if key in texts[language]:
            raise ValueError("Duplicate frozen sentence text")
        seen.add(row["id"])
        texts[language].add(key)
        counts[language] += 1
    if counts != COUNTS:
        raise ValueError("Frozen sentence count mismatch: " + str(counts))
    examples = payload.get("lexicon_examples")
    if not isinstance(examples, dict) or set(examples) != set(COUNTS):
        raise ValueError("Missing frozen lexicon source pairs")
    for language, words in examples.items():
        if not isinstance(words, dict) or len(words) > 3000:
            raise ValueError("Invalid lexicon source-pair count")
        for term, pair in words.items():
            if not term.strip():
                raise ValueError("Empty source headword")
            validate_pair(pair, language)
    return counts


def load_snapshot(manifest_path=DEFAULT_MANIFEST):
    """Fail closed on missing/corrupt data; never fetch a moving upstream URL."""
    manifest_path = Path(manifest_path)
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    if manifest.get("version") != 1 or not HASH.fullmatch(manifest.get("sha256", "")):
        raise ValueError("Invalid Tatoeba snapshot manifest")
    filename = "tatoeba." + manifest["sha256"] + ".json.gz"
    if manifest.get("file") != filename:
        raise ValueError("Snapshot filename must be content-addressed and local")
    compressed = (manifest_path.parent / filename).read_bytes()
    if len(compressed) != manifest.get("bytes") or sha256(compressed) != manifest["sha256"]:
        raise ValueError("Tatoeba snapshot compressed SHA-256 mismatch")
    raw = gzip.decompress(compressed)
    if sha256(raw) != manifest.get("content_sha256"):
        raise ValueError("Tatoeba snapshot content SHA-256 mismatch")
    payload = json.loads(raw)
    counts = validate_snapshot(payload)
    ids_hash = sha256(canonical_bytes(sorted(card["id"] for card in payload["cards"])))
    if counts != manifest.get("counts") or ids_hash != manifest.get("card_ids_sha256"):
        raise ValueError("Tatoeba snapshot identity/count manifest mismatch")
    examples = payload["lexicon_examples"]
    if manifest.get("lexicon_examples") != {language: len(words) for language, words in examples.items()}:
        raise ValueError("Tatoeba lexicon source-pair manifest mismatch")
    expected_verified = {language: sum(pair["link_verification"] == "direct-link-verified" for pair in words.values())
                         for language, words in examples.items()}
    if manifest.get("verified_lexicon_examples") != expected_verified:
        raise ValueError("Tatoeba verified source-pair count mismatch")
    unverified = sum(pair["link_verification"] != "direct-link-verified"
        for pair in payload["cards"] + [pair for words in examples.values() for pair in words.values()])
    if manifest.get("unverified_source_pairs") != unverified:
        raise ValueError("Tatoeba unverified source-pair count mismatch")
    return payload, manifest


def write_snapshot(payload, output_dir):
    """Create a candidate snapshot only; refuse to replace an existing manifest."""
    counts = validate_snapshot(payload)
    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)
    manifest_path = output_dir / "manifest.json"
    if manifest_path.exists():
        raise FileExistsError("Refusing to overwrite an existing snapshot manifest: " + str(manifest_path))
    raw = canonical_bytes(payload)
    compressed = gzip.compress(raw, compresslevel=9, mtime=0)
    digest = sha256(compressed)
    manifest = {
        "version": 1, "file": "tatoeba." + digest + ".json.gz", "sha256": digest,
        "content_sha256": sha256(raw), "bytes": len(compressed), "counts": counts,
        "card_ids_sha256": sha256(canonical_bytes(sorted(card["id"] for card in payload["cards"]))),
        "lexicon_examples": {language: len(words) for language, words in payload["lexicon_examples"].items()},
        "verified_lexicon_examples": {language: sum(pair["link_verification"] == "direct-link-verified" for pair in words.values())
                                     for language, words in payload["lexicon_examples"].items()},
        "license": LICENSE, "captured_at": payload.get("captured_at"),
        "unverified_source_pairs": sum(pair["link_verification"] != "direct-link-verified"
            for pair in list(payload["cards"]) + [pair for words in payload["lexicon_examples"].values() for pair in words.values()]),
    }
    (output_dir / manifest["file"]).write_bytes(compressed)
    manifest_path.write_bytes(canonical_bytes(manifest))
    return manifest


def example_index(payload, manifest):
    languages = {"ja": {}, "en": {}}
    for language, entries in payload["lexicon_examples"].items():
        for term, pair in entries.items():
            # Keep the distinction between source linkage and semantic review.
            # Unverified historic pairs remain visible in the snapshot review
            # queue; they are never promoted to new attested dictionary examples.
            if pair["link_verification"] != "direct-link-verified":
                continue
            languages[language][term] = {
                "example": pair["text"], "example_meaning_zh": pair["translation_text"],
                "example_source_url": SOURCE_URL + pair["sentence_id"],
                "example_translation_source_urls": [SOURCE_URL + sid for sid in pair["translation_sentence_ids"]],
                "example_provenance": "tatoeba-direct-chinese-link",
                "example_review_status": "source-linked-unreviewed-sense",
            }
    return {"version": 1, "snapshot_sha256": manifest["sha256"], "languages": languages,
            "matched": {language: len(entries) for language, entries in languages.items()}}


def write_frozen_examples(payload, manifest, path):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(canonical_bytes(example_index(payload, manifest)))


def write_immutable_fixture(path, text):
    """Historical generated SQL must not be rewritten by a normal build."""
    path = Path(path)
    encoded = text.encode("utf-8")
    if path.exists():
        if path.read_bytes() != encoded:
            raise ValueError("Existing generated migration differs from the frozen source; refusing to rewrite " + str(path))
        return
    path.write_bytes(encoded)
