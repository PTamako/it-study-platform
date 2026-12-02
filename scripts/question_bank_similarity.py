"""Content-based question similarity; independent of keys and source IDs."""
from collections import Counter, defaultdict
import re
import unicodedata


def canonical(prompt):
    value = unicodedata.normalize('NFKC', prompt)
    value = re.sub(r'^(?:\s*【[^】]*】)+', '', value)
    return re.sub(r'\s+', '', value).strip()


def skeleton(prompt):
    return re.sub(r'\d+(?:\.\d+)?', '#', canonical(prompt))


def shingles(prompt):
    value = canonical(prompt)
    return {value[i:i+3] for i in range(max(1, len(value)-2))}


def duplicate_candidates(new_rows, existing_rows, threshold=0.82):
    corpus = [row for row in existing_rows if row.get('track_id') == 'exam-fe']
    known_ids = {row['id'] for row in corpus}
    new_ids = {row['id'] for row in new_rows}
    duplicate_ids = known_ids & new_ids
    all_rows = corpus + new_rows
    canonical_values = [canonical(row['prompt']) for row in all_rows]
    skeleton_values = [skeleton(row['prompt']) for row in all_rows]
    sets = [shingles(row['prompt']) for row in all_rows]
    inverted = defaultdict(list)
    exact, numeric = defaultdict(list), defaultdict(list)
    for i, row in enumerate(all_rows):
        exact[canonical_values[i]].append(i)
        numeric[skeleton_values[i]].append(i)
        for shingle in sets[i]:
            inverted[shingle].append(i)
    output = []
    for i in range(len(corpus), len(all_rows)):
        # Only earlier rows: each pair is considered once, without an O(n²)
        # set of already-seen pairs. Existing rows always precede new rows.
        overlaps = Counter(j for gram in sets[i] for j in inverted[gram] if j < i)
        for j in exact[canonical_values[i]] + numeric[skeleton_values[i]]:
            if j < i:
                overlaps.setdefault(j, 0)
        for j, overlap in overlaps.items():
            exact_match = canonical_values[i] == canonical_values[j]
            numeric_match = skeleton_values[i] == skeleton_values[j]
            union = len(sets[i]) + len(sets[j]) - overlap
            score = overlap / union if union else 1.0
            if exact_match or numeric_match or score >= threshold:
                output.append({'id': all_rows[i]['id'], 'other_id': all_rows[j]['id'],
                               'kind': 'exact' if exact_match else 'numeric_template' if numeric_match else 'near_duplicate',
                               'trigram_jaccard': round(score, 4)})
    return sorted(duplicate_ids), sorted(output, key=lambda r: (r['id'], r['other_id']))
