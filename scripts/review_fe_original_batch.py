#!/usr/bin/env python3
"""Validate a curated AI-assisted FE A batch against actual existing questions.

This checks structural requirements and duplicate candidates. It does not
certify factual accuracy: explanations, per-option reasoning and primary
references remain reviewable in the source JSON. Candidate duplicates block
migration generation; there is no silent override or semantic-verified label.
"""
import argparse
from collections import Counter, defaultdict
import hashlib
import json
from pathlib import Path
import re
import sqlite3
import sys
import unicodedata
from urllib.parse import urlsplit

from audit_question_bank import unwrap_rows


AREAS = {
    '基礎理論', 'アルゴリズムとプログラミング', 'コンピュータ構成要素', 'システム構成要素',
    'ソフトウェア', 'ハードウェア', 'ヒューマンインタフェース', 'マルチメディア',
    'データベース', 'ネットワーク', 'セキュリティ', 'システム開発技術', 'ソフトウェア開発管理技術',
    'プロジェクトマネジメント', 'サービスマネジメント', 'システム監査', 'システム戦略',
    'システム企画', '経営戦略マネジメント', '技術戦略マネジメント', 'ビジネスインダストリ',
    '企業活動', '法務',
}
PROVENANCE = ('知学 AI補助作成のオリジナル問題（2026-12-02）。IPA公式過去問ではありません。'
              '構造・重複候補の自動検査とAIによる論理解説を実施。人手査読未実施。')


def canonical(prompt):
    value = unicodedata.normalize('NFKC', prompt)
    value = re.sub(r'^(?:\s*【[^】]*】)+', '', value)
    return re.sub(r'\s+', '', value).strip()


def skeleton(prompt):
    return re.sub(r'\d+(?:\.\d+)?', '#', canonical(prompt))


def shingles(prompt):
    value = canonical(prompt)
    return {value[i:i+3] for i in range(max(1, len(value)-2))}


def validate_question(row):
    errors = []
    if not re.fullmatch(r'fe-ai-20261202-[a-z]+-\d{3}', str(row.get('id', ''))):
        errors.append('invalid stable AI-assisted question ID')
    for field, minimum in [('topic', 3), ('prompt', 20), ('explanation_ja', 20), ('explanation_zh', 20), ('review_notes', 40)]:
        if not isinstance(row.get(field), str) or len(row[field].strip()) < minimum:
            errors.append('missing/short ' + field)
    if row.get('syllabus_area') not in AREAS:
        errors.append('unknown FE 9.2 syllabus area')
    if row.get('difficulty') not in ('basic', 'standard', 'advanced'):
        errors.append('invalid difficulty')
    options = row.get('options', {})
    if not isinstance(options, dict) or set(options) != set('abcd'):
        errors.append('exactly four labeled options required')
    elif any(not isinstance(value, str) or not value.strip() for value in options.values()):
        errors.append('empty option text')
    elif len({canonical(value) for value in options.values()}) != 4:
        errors.append('duplicate option text')
    if not isinstance(row.get('answer'), str) or len(row['answer']) != 1 or row['answer'] not in 'abcd':
        errors.append('one answer key required')
    urls = row.get('reference_urls')
    if not isinstance(urls, list) or not urls or any(not isinstance(url, str) or urlsplit(url).scheme != 'https' or not urlsplit(url).hostname for url in urls):
        errors.append('traceable HTTPS primary references required')
    return errors


def duplicate_candidates(new_rows, existing_rows, threshold=0.82):
    corpus = [row for row in existing_rows if row.get('track_id') == 'exam-fe']
    known_ids = {row['id'] for row in corpus}
    new_ids = {row['id'] for row in new_rows}
    duplicate_ids = known_ids & new_ids
    all_rows = corpus + new_rows
    sets = [shingles(row['prompt']) for row in all_rows]
    inverted = defaultdict(list)
    exact, numeric = defaultdict(list), defaultdict(list)
    for i, row in enumerate(all_rows):
        exact[canonical(row['prompt'])].append(i)
        numeric[skeleton(row['prompt'])].append(i)
        for shingle in sets[i]:
            inverted[shingle].append(i)
    output, seen = [], set()
    for i in range(len(corpus), len(all_rows)):
        overlaps = Counter(j for gram in sets[i] for j in inverted[gram] if j != i)
        for j in exact[canonical(all_rows[i]['prompt'])] + numeric[skeleton(all_rows[i]['prompt'])]:
            if j != i:
                overlaps.setdefault(j, 0)
        for j, overlap in overlaps.items():
            pair = tuple(sorted((i, j)))
            if pair in seen:
                continue
            seen.add(pair)
            exact_match = canonical(all_rows[i]['prompt']) == canonical(all_rows[j]['prompt'])
            numeric_match = skeleton(all_rows[i]['prompt']) == skeleton(all_rows[j]['prompt'])
            union = len(sets[i]) + len(sets[j]) - overlap
            score = overlap / union if union else 1.0
            if exact_match or numeric_match or score >= threshold:
                output.append({'id': all_rows[i]['id'], 'other_id': all_rows[j]['id'],
                               'kind': 'exact' if exact_match else 'numeric_template' if numeric_match else 'near_duplicate',
                               'trigram_jaccard': round(score, 4)})
    return sorted(duplicate_ids), sorted(output, key=lambda r: (r['id'], r['other_id']))


def quote(value):
    return "'" + str(value).replace("'", "''") + "'"


def migration(rows, files):
    source_sha = hashlib.sha256(json.dumps(rows, ensure_ascii=False, sort_keys=True).encode()).hexdigest()
    result = ['-- AI-assisted independent FE A originals; no human review or IPA official provenance claimed.',
              '-- Reviewed source: ' + ', '.join(path.name for path in files),
              '-- Source content SHA-256: ' + source_sha,
              '-- Stable IDs: append only. Existing question rows and learning history are preserved.',
              'INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES']
    values = []
    for row in rows:
        options = [{'id': key, 'text': row['options'][key]} for key in 'abcd']
        reference = PROVENANCE + ' 知識領域: ' + row['syllabus_area'] + '。参照: ' + ' '.join(row['reference_urls'])
        explanation = row['explanation_ja'].strip() + '\n\n中文解析：' + row['explanation_zh'].strip()
        record = [row['id'], 'exam-fe', row['topic'], row['difficulty'], 'single_choice',
                  '【AI補助作成・オリジナル】' + row['prompt'], json.dumps(options, ensure_ascii=False, separators=(',', ':')),
                  json.dumps(row['answer']), explanation, 'generated', reference, 'ja', 'A', 'explicit', 'standard', 'general']
        values.append('(' + ','.join(quote(value) for value in record) + ')')
    return '\n'.join(result) + '\n' + ',\n'.join(values) + ';\n'


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--bank', nargs='+', type=Path, required=True)
    baseline = parser.add_mutually_exclusive_group(required=True)
    baseline.add_argument('--json', type=Path)
    baseline.add_argument('--sqlite', type=Path)
    parser.add_argument('--output', type=Path, required=True, help='Review report JSON')
    parser.add_argument('--migration', type=Path, help='Write append-only SQL only after validation passes')
    args = parser.parse_args(argv)
    rows = [row for path in args.bank for row in json.loads(path.read_text(encoding='utf-8'))]
    if args.json:
        existing = unwrap_rows(json.loads(args.json.read_text(encoding='utf-8')))
    else:
        db = sqlite3.connect(args.sqlite.resolve().as_uri() + '?mode=ro', uri=True)
        db.row_factory = sqlite3.Row
        existing = [dict(row) for row in db.execute("SELECT id,track_id,prompt FROM questions WHERE track_id='exam-fe'")]
        db.close()
    errors = [{'id': row.get('id'), 'errors': issue} for row in rows if (issue := validate_question(row))]
    counts = Counter(row['id'] for row in rows)
    errors.extend({'id': ident, 'errors': ['duplicate new ID']} for ident, count in counts.items() if count > 1)
    collisions, candidates = duplicate_candidates(rows, existing)
    report = {'schema_version': 1, 'new_count': len(rows), 'existing_fe_count': sum(row.get('track_id') == 'exam-fe' for row in existing),
              'structural_errors': errors, 'existing_id_collisions': collisions, 'duplicate_candidates': candidates,
              'syllabus_coverage': dict(Counter(row.get('syllabus_area') for row in rows)),
              'review_scope': 'Structural and lexical duplicate checks only; AI reasoning is recorded in source, no human review claimed.',
              'near_duplicate_method': 'NFKC and label-stripped character trigram Jaccard >= 0.82; exact numeric skeletons also rejected',
              'passed': not (errors or collisions or candidates)}
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    if report['passed'] and args.migration:
        args.migration.write_text(migration(rows, args.bank), encoding='utf-8')
    print(json.dumps(report, ensure_ascii=False, indent=2))
    return 0 if report['passed'] else 1


if __name__ == '__main__':
    sys.exit(main())
