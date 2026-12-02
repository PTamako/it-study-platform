#!/usr/bin/env python3
"""Explicitly freeze a reviewed public sentence selection and source examples.

This maintenance command reads downloaded public exports and public asset JSON.
It never deploys, touches D1, changes a historical migration, or replaces an
existing snapshot manifest. Builds do not invoke it.
"""
import argparse
import codecs
import csv
import hashlib
import json
import re
import tarfile
from datetime import datetime, timezone
from pathlib import Path

from tatoeba_snapshot import LICENSE, SOURCE_URL, write_snapshot


def norm(value):
    return re.sub(r"\s+", " ", value).strip()


def stream_rows(path, filename):
    # Streaming avoids getmembers() followed by a second bzip2 decompression.
    # No untrusted archive member is extracted to the filesystem.
    with tarfile.open(path, "r|bz2") as archive:
        for member in archive:
            if member.isfile() and member.name.rsplit("/", 1)[-1] == filename:
                raw = archive.extractfile(member)
                if raw is None:
                    raise ValueError("Missing export content: " + filename)
                yield from csv.reader(codecs.iterdecode(raw, "utf-8"), delimiter="\t")
                return
    raise ValueError("Archive has no " + filename)


def file_hash(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def source_pair(language, text, translation, url):
    match = re.fullmatch(re.escape(SOURCE_URL) + r"(\d+)", url or "")
    if not match:
        raise ValueError("Missing attributable Tatoeba source URL")
    return {"language": language, "sentence_id": match.group(1), "text": text,
            "translation_text": translation, "translation_sentence_ids": [],
            "source_verification": "published-text-not-in-current-export",
            "link_verification": "published-pair-not-revalidated"}


def published_selection(card_paths, lexicon_paths):
    cards, examples = [], {"ja": {}, "en": {}}
    for language in ("ja", "en"):
        data = json.loads(Path(card_paths[language]).read_text(encoding="utf-8"))
        for card in data["items"]:
            if card.get("language") != language or card.get("content_type") != "sentence" or card.get("source_type") != "licensed":
                raise ValueError("Input must contain only the public licensed sentence corpus")
            pair = source_pair(language, card["term"], card["meaning_zh"], card["source_url"])
            cards.append({"id": card["id"], "category": card["category"], **pair})
        lexicon = json.loads(Path(lexicon_paths[language]).read_text(encoding="utf-8"))
        for word in lexicon["items"]:
            if word.get("example_provenance") != "tatoeba-direct-chinese-link":
                continue
            if word.get("example_review_status") != "source-linked-unreviewed-sense":
                raise ValueError("Unexpected claim of lexical-sense verification")
            term = word["term"].strip().casefold() if language == "en" else word["term"].strip()
            examples[language][term] = source_pair(language, word["example"], word["example_meaning_zh"], word["example_source_url"])
    return cards, examples


def prove_source_pairs(cards, examples, archive_dir):
    pairs = list(cards) + [pair for words in examples.values() for pair in words.values()]
    wanted = {}
    translations = {pair["translation_text"] for pair in pairs}
    for pair in pairs:
        wanted.setdefault(pair["sentence_id"], []).append(pair)
    chinese = {}
    sentence_path = Path(archive_dir) / "sentences.tar.bz2"
    links_path = Path(archive_dir) / "links.tar.bz2"
    print("Checking published source text against the local public export", flush=True)
    for row in stream_rows(sentence_path, "sentences.csv"):
        if len(row) < 3:
            continue
        sid, language, text = row[0], row[1], norm(row[2])
        if sid in wanted:
            for pair in wanted[sid]:
                if language == {"ja": "jpn", "en": "eng"}[pair["language"]] and pair["text"] == text:
                    pair["source_verification"] = "archive-exact"
        if language == "cmn" and text in translations:
            chinese[sid] = text
    print("Checking direct Chinese links; never infer a missing translation ID", flush=True)
    for row in stream_rows(links_path, "links.csv"):
        if len(row) < 2:
            continue
        left, right = row[:2]
        if left in wanted and right in chinese:
            original, translated = left, right
        elif right in wanted and left in chinese:
            original, translated = right, left
        else:
            continue
        for pair in wanted[original]:
            if pair["source_verification"] == "archive-exact" and pair["translation_text"] == chinese[translated]:
                if translated not in pair["translation_sentence_ids"]:
                    pair["translation_sentence_ids"].append(translated)
    for pair in pairs:
        pair["translation_sentence_ids"].sort(key=int)
        if pair["translation_sentence_ids"]:
            pair["link_verification"] = "direct-link-verified"
    archives = [{"url": "https://downloads.tatoeba.org/exports/" + path.name,
                 "sha256": file_hash(path), "bytes": path.stat().st_size}
                for path in (sentence_path, links_path)]
    return archives


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for language in ("ja", "en"):
        parser.add_argument("--cards-" + language, type=Path, required=True)
        parser.add_argument("--lexicon-" + language, type=Path, required=True)
    parser.add_argument("--archive-dir", type=Path, default=Path("/tmp/language-sentence-sources"))
    parser.add_argument("--output-dir", type=Path, required=True)
    parser.add_argument("--source-version", required=True, help="Public release Git commit or reviewed selection identifier")
    args = parser.parse_args()
    if (args.output_dir / "manifest.json").exists():
        parser.error("Output already contains a manifest; use a new candidate directory")
    card_paths = {language: getattr(args, "cards_" + language) for language in ("ja", "en")}
    lexicon_paths = {language: getattr(args, "lexicon_" + language) for language in ("ja", "en")}
    cards, examples = published_selection(card_paths, lexicon_paths)
    archives = prove_source_pairs(cards, examples, args.archive_dir)
    payload = {"schema_version": 1, "license": LICENSE,
               "captured_at": datetime.now(timezone.utc).isoformat(),
               "source_version": args.source_version, "archives": archives,
               "published_assets": {str(path.name): {"sha256": file_hash(path), "bytes": path.stat().st_size}
                                    for path in list(card_paths.values()) + list(lexicon_paths.values())},
               "cards": cards, "lexicon_examples": examples}
    manifest = write_snapshot(payload, args.output_dir)
    print(json.dumps(manifest, ensure_ascii=False, indent=2), flush=True)
    print("Candidate only. Review IDs, source-pair status and licenses before committing; no deployment or migration was performed.")


if __name__ == "__main__":
    main()
