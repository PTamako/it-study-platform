"""Executable regression of real migrated rows and deliberate content mutations."""
import copy
import json
from pathlib import Path
import sqlite3
import unittest

from audit_question_bank import ExecutionError, IndexedArray, Pseudocode, Unsupported, audit, execute_question


ROOT = Path(__file__).resolve().parent.parent


class QuestionBankExecutionTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.db = sqlite3.connect(':memory:')
        cls.db.row_factory = sqlite3.Row
        # Apply every actual migration through the reviewed baseline, including
        # generated fixtures required by npm pretest. No topic-to-key fixtures.
        for file in sorted((ROOT / 'migrations').glob('*.sql')):
            if int(file.name.split('_')[0]) <= 224:
                cls.db.executescript(file.read_text(encoding='utf-8'))
        cls.old_official = dict(cls.db.execute("SELECT * FROM questions WHERE id='fe-ipa-official-2025-b-04'").fetchone())
        cls.repair_sql = '\n'.join((ROOT / 'migrations' / name).read_text(encoding='utf-8') for name in [
            '0225_question_program_and_provenance_repairs.sql',
            '0226_fe_2025_b04_loop_label.sql',
            '0227_fe_exemption_20210725_q31_occurrence.sql',
        ])
        cls.db.executescript(cls.repair_sql)
        cls.rows = [dict(row) for row in cls.db.execute("SELECT * FROM questions WHERE track_id IN ('exam-fe','exam-sg')")]
        cls.by_id = {row['id']: row for row in cls.rows}

    @classmethod
    def tearDownClass(cls):
        cls.db.close()

    def test_all_migrated_fe_b_algorithms_are_executed_and_cases_are_not_mislabeled(self):
        report = audit(self.rows)
        self.assertEqual([], report['violations'])
        self.assertEqual({'executed': 993, 'human_review_required': 147}, report['fe_b_summary'])
        self.assertEqual(1140, len(report['fe_b_results']))
        self.assertTrue(all(row['reason'] for row in report['human_review_queue']))
        self.assertTrue(any('sg-official-h29a-2017-q31' in group for group in report['exact_duplicate_groups']))

    def test_primary_pdf_loop_label_error_is_detected_and_corrected(self):
        with self.assertRaisesRegex(ExecutionError, 'stored key h'):
            execute_question(self.old_official)
        corrected = self.by_id['fe-ipa-official-2025-b-04']
        self.assertEqual('h', execute_question(corrected)['answer'])
        self.assertEqual(self.old_official['answer_json'], corrected['answer_json'])
        self.assertEqual(self.old_official['options_json'], corrected['options_json'])

    def test_mutating_stored_answer_never_changes_the_computed_result(self):
        for ident in ['fe-growth1-b-algo-007', 'fe-ipa-official-2024-b-01', 'fe-original-v2-b-009']:
            row = copy.deepcopy(self.by_id[ident])
            key = json.loads(row['answer_json'])
            row['answer_json'] = json.dumps('a' if key != 'a' else 'b')
            with self.assertRaises(ExecutionError, msg=ident):
                execute_question(row)

    def test_free_form_content_changes_invalidate_review_contract(self):
        row = copy.deepcopy(self.by_id['fe-ipa-official-2024-b-01'])
        row['prompt'] += '\n条件を変更した。'
        with self.assertRaises(Unsupported):
            execute_question(row)

    def test_removing_program_initialization_is_a_failure(self):
        row = copy.deepcopy(self.by_id['fe-growth1-b-algo-007'])
        row['prompt'] = row['prompt'].replace('count ← 0\n', '')
        with self.assertRaisesRegex(ExecutionError, 'initialization: count'):
            execute_question(row)

    def test_repair_migrations_are_noops_on_replay_and_preserve_all_question_ids(self):
        before = [(row['id'], row['answer_json'], row['options_json']) for row in self.db.execute('SELECT * FROM questions ORDER BY id')]
        changes = self.db.total_changes
        self.db.executescript(self.repair_sql)
        self.assertEqual(0, self.db.total_changes - changes)
        after = [(row['id'], row['answer_json'], row['options_json']) for row in self.db.execute('SELECT * FROM questions ORDER BY id')]
        self.assertEqual(before, after)
        self.assertEqual(80, self.db.execute("SELECT count(*) FROM fe_exemption_occurrences WHERE sitting_date='2021-07-25'").fetchone()[0])
        occurrence = self.db.execute("SELECT canonical_question_id,official_answer FROM fe_exemption_occurrences WHERE sitting_date='2021-07-25' AND original_question=31").fetchone()
        self.assertEqual(('fe-exempt-2022-20230122-q30', 'b'), tuple(occurrence))


class InterpreterSafetyTest(unittest.TestCase):
    def test_array_boundaries_and_short_circuit(self):
        machine = Pseudocode()
        machine.env['a'] = IndexedArray([2, 3])
        self.assertFalse(machine.expression('false and a[3] = 0'))
        self.assertTrue(machine.expression('true or a[0] = 0'))
        for expression in ['a[0]', 'a[3]', 'a[-1]', 'a[1.5]']:
            with self.assertRaises(ExecutionError):
                machine.expression(expression)

    def test_untrusted_code_and_unbounded_work_are_rejected(self):
        for expression in ['__import__("os")', '(1).__class__', 'open("/tmp/no")']:
            with self.assertRaises(Unsupported):
                Pseudocode().expression(expression)
        for expression in ['"x" * 1000000000000', '2 ** 100000000', '10000000000000000000']:
            with self.assertRaises(ExecutionError):
                Pseudocode().expression(expression)
        machine = Pseudocode()
        machine.MAX_STEPS = 100
        with self.assertRaisesRegex(ExecutionError, 'step limit'):
            machine.run('i ← 0\nwhile i = 0\n  i ← i\nreturn i')


if __name__ == '__main__':
    unittest.main()
