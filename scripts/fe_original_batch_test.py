"""New-bank release gates against a fully migrated, unexpanded local database."""
import copy
import json
from pathlib import Path
import sqlite3
import unittest

from audit_question_bank import audit
from fe_original_numeric_proofs import verify
from question_bank_similarity import duplicate_candidates
from review_fe_original_batch import MAX_SQL_STATEMENT_BYTES, migration, validate_question


ROOT = Path(__file__).resolve().parent.parent
BANKS = {
    'tech': (130, '0229_fe_ai_original_tech.sql'),
    'management': (70, '0230_fe_ai_original_management.sql'),
    'foundations': (140, '0231_fe_ai_original_foundations.sql'),
    'projects': (60, '0232_fe_ai_projects_20261202.sql'),
}


def sql_statements(source):
    """Split at complete SQLite statements, respecting quoted newlines/semicolons."""
    statements, pending = [], ''
    for line in source.splitlines(keepends=True):
        pending += line
        if sqlite3.complete_statement(pending):
            statements.append(pending)
            pending = ''
    if pending.strip():
        raise AssertionError('incomplete SQL statement')
    return statements


class OriginalBatchTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.files = {name: ROOT/'scripts/data'/('fe-original-20261202-'+name+'.json') for name in BANKS}
        cls.banks = {name: json.loads(path.read_text(encoding='utf-8')) for name,path in cls.files.items()}
        cls.rows = [row for bank in cls.banks.values() for row in bank]
        cls.db = sqlite3.connect(':memory:')
        cls.db.row_factory = sqlite3.Row
        for path in sorted((ROOT/'migrations').glob('*.sql')):
            if int(path.name.split('_')[0]) <= 228:
                cls.db.executescript(path.read_text(encoding='utf-8'))
        cls.existing = [dict(row) for row in cls.db.execute('SELECT * FROM questions ORDER BY id')]

    @classmethod
    def tearDownClass(cls):
        cls.db.close()

    def test_curated_schema_counts_and_all_23_syllabus_domains(self):
        for name,(count,_) in BANKS.items():
            self.assertEqual(count,len(self.banks[name]),name)
        self.assertEqual(400,len(self.rows))
        self.assertEqual(400,len({row['id'] for row in self.rows}))
        self.assertEqual(23,len({row['syllabus_area'] for row in self.rows}))
        for row in self.rows:
            self.assertEqual([],validate_question(row),row['id'])

    def test_whole_new_batch_is_not_a_duplicate_of_any_migrated_fe_row(self):
        collisions,candidates = duplicate_candidates(self.rows,self.existing)
        self.assertEqual([],collisions)
        self.assertEqual([],candidates)

    def test_numeric_sql_bit_and_decision_models_are_content_bound(self):
        report = verify(self.rows)
        self.assertEqual(58,len(report))
        corrupted = copy.deepcopy(self.rows)
        target = next(row for row in corrupted if row['id']=='fe-ai-20261202-foundations-035')
        target['answer'] = 'a' if target['answer']!='a' else 'b'
        with self.assertRaisesRegex(AssertionError,'independently computed'):
            verify(corrupted)
        target['prompt'] += ' ただし条件を変更する。'
        with self.assertRaisesRegex(AssertionError,'requires renewed content review'):
            verify(corrupted)

    def test_sql_matches_reviewed_json_is_additive_and_idempotent(self):
        db = sqlite3.connect(':memory:')
        db.row_factory = sqlite3.Row
        self.addCleanup(db.close)
        self.db.backup(db)
        combined = ''
        for name,(_,filename) in BANKS.items():
            generated = migration(self.banks[name],[self.files[name]])
            actual = (ROOT/'migrations'/filename).read_text(encoding='utf-8')
            self.assertEqual(generated,actual,name+' migration is stale: regenerate after content review')
            combined += actual+'\n'
        db.executescript(combined)
        after = {row['id']:dict(row) for row in db.execute('SELECT * FROM questions')}
        for original in self.existing:
            self.assertEqual(original,after[original['id']],original['id']+' existing row changed')
        inserted = [after[row['id']] for row in self.rows]
        for row in inserted:
            self.assertEqual(('exam-fe','A','generated'),(row['track_id'],row['exam_section'],row['source_type']))
            self.assertIn('AI補助作成',row['source_reference'])
            self.assertIn('人手査読未実施',row['source_reference'])
            self.assertIn('IPA公式過去問ではありません',row['source_reference'])
            self.assertTrue(row['prompt'].startswith('【AI補助作成・オリジナル】'))
        before = db.total_changes
        db.executescript(combined)
        self.assertEqual(0,db.total_changes-before)
        fe = [row for row in after.values() if row['track_id']=='exam-fe']
        self.assertEqual(3032,len(fe))
        self.assertEqual(1892,sum(row['exam_section']=='A' for row in fe))
        self.assertEqual(1140,sum(row['exam_section']=='B' for row in fe))
        report = audit(list(after.values()))
        self.assertEqual([],report['violations'])
        self.assertEqual({'executed':993,'human_review_required':147},report['fe_b_summary'])

    def test_sql_statement_bytes_and_oversized_single_question(self):
        self.assertLess(MAX_SQL_STATEMENT_BYTES,100_000)
        for name,(_,filename) in BANKS.items():
            statements = sql_statements((ROOT/'migrations'/filename).read_text(encoding='utf-8'))
            self.assertGreater(len(statements),1,name+' should require more than one bounded statement')
            for statement in statements:
                self.assertLessEqual(len(statement.encode('utf-8')),MAX_SQL_STATEMENT_BYTES,name)
        oversized = copy.deepcopy(self.rows[0])
        oversized['explanation_ja'] = 'あ'*21_000
        # A character-count implementation incorrectly accepts this multibyte row.
        self.assertLess(len(json.dumps(oversized,ensure_ascii=False)),MAX_SQL_STATEMENT_BYTES)
        with self.assertRaisesRegex(ValueError,'one complete question exceeds'):
            migration([oversized],[self.files['tech']])
        with self.assertRaisesRegex(ValueError,'empty question migration'):
            migration([],[self.files['tech']])

    def test_partial_batches_resume_without_overwriting_or_duplicate_questions(self):
        db = sqlite3.connect(':memory:')
        db.row_factory = sqlite3.Row
        self.addCleanup(db.close)
        self.db.backup(db)
        scripts = [(ROOT/'migrations'/filename).read_text(encoding='utf-8') for _,filename in BANKS.values()]
        for script in scripts:
            db.executescript(sql_statements(script)[0])
        partially_inserted = db.execute("SELECT COUNT(*) FROM questions WHERE id LIKE 'fe-ai-20261202-%'").fetchone()[0]
        self.assertGreater(partially_inserted,0)
        self.assertLess(partially_inserted,400)
        # Simulate a stopped import after complete batches, then replay all files.
        with self.assertRaises(sqlite3.OperationalError):
            db.execute('INSERT INTO missing_import_target VALUES (1)')
        for script in scripts:
            db.executescript(script)
        after = {row['id']:dict(row) for row in db.execute('SELECT * FROM questions')}
        for original in self.existing:
            self.assertEqual(original,after[original['id']])
        self.assertEqual(400,sum(ident.startswith('fe-ai-20261202-') for ident in after))
        before = db.total_changes
        for script in scripts:
            db.executescript(script)
        self.assertEqual(0,db.total_changes-before)


class SimilarityTest(unittest.TestCase):
    def test_labels_and_numeric_variants_do_not_defeat_duplicate_detection(self):
        old = [{'id':'old','track_id':'exam-fe','prompt':'【IPA公開】15個の機器を3台ずつの組に分ける。組はいくつか。'}]
        new = [{'id':'new','prompt':'【AI補助作成・オリジナル】30個の機器を6台ずつの組に分ける。組はいくつか。'}]
        _,issues = duplicate_candidates(new,old)
        self.assertEqual('numeric_template',issues[0]['kind'])
        new[0]['prompt'] = old[0]['prompt'].replace('【IPA公開】','【別の出典】')
        _,issues = duplicate_candidates(new,old)
        self.assertEqual('exact',issues[0]['kind'])

    def test_near_duplicate_is_reported_without_automatic_source_deletion(self):
        prompt = '同じ条件の検索結果を利用者別にキャッシュするとき、利用者の識別子を含める理由として適切なものはどれか。'
        old = [{'id':'old','track_id':'exam-fe','prompt':prompt}]
        new = [{'id':'new','prompt':prompt.replace('検索結果','照会結果')}]
        _,issues = duplicate_candidates(new,old)
        self.assertEqual('near_duplicate',issues[0]['kind'])
        self.assertEqual('old',old[0]['id'])

    def test_missing_key_is_a_validation_error_not_a_crash(self):
        self.assertIn('one answer key required',validate_question({}))


if __name__=='__main__':
    unittest.main()
