"""Tests for check_decisions.py: one passing project folder, then one case per failure."""
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import check_decisions  # noqa: E402

INDEX = '## Index\n\n| id | date | title | status |\n|---|---|---|---|\n'


def log(prefix, rows, entries):
    head = f'# Decisions (append-only, newest last)\n\n{INDEX}'
    return head + ''.join(rows) + '\n## Entries\n\n' + '\n'.join(entries)


def row(eid, status='active'):
    return f'| {eid} | 2026-11-28 | title | {status} |\n'


def entry(eid, source='- Derived from: design.md D2: "quote"', undo='- Undo: revert abc123', sheet=None):
    lines = [f'## {eid} — title', '- Date: 2026-11-28. Leg: apply. Raised by: coordinator.', source, undo]
    if sheet:
        lines.append(f'- Sheet: {sheet}')
    return '\n'.join(line for line in lines if line) + '\n'


class CheckDecisionsTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name) / '.spec-lead'
        (self.root / 'add-export' / 'questions').mkdir(parents=True)
        (self.root / 'add-export' / 'questions' / 'Q-1-format.md').write_text('# Q-1\n', encoding='utf-8')
        self.write_w(log('W', [row('W-1')], [entry('W-1', source='- Originated: no source; door: two-way')]))
        self.write_d(log('D', [row('D-1', 'superseded by D-2'), row('D-2')],
                         [entry('D-1', sheet='questions/Q-1-format.md'), entry('D-2')]))

    def tearDown(self):
        self.tmp.cleanup()

    def write_w(self, text):
        (self.root / 'WORKFLOW-DECISIONS.md').write_text(text, encoding='utf-8')

    def write_d(self, text):
        (self.root / 'add-export' / 'DECISIONS.md').write_text(text, encoding='utf-8')

    def assert_error(self, fragment):
        errors = check_decisions.check(self.root)
        self.assertTrue(any(fragment in e for e in errors), errors)

    def test_passing_logs(self):
        self.assertEqual(check_decisions.check(self.root), [])

    def test_empty_workflow_log_passes(self):
        self.write_w(log('W', [], []))
        self.assertEqual(check_decisions.check(self.root), [])

    def test_missing_folder(self):
        self.assertEqual(check_decisions.check(self.root / 'nope'), [f'{self.root / "nope"}: not a directory'])

    def test_missing_workflow_log(self):
        (self.root / 'WORKFLOW-DECISIONS.md').unlink()
        self.assert_error('WORKFLOW-DECISIONS.md: missing')

    def test_gap_in_ids(self):
        self.write_d(log('D', [row('D-1'), row('D-3')], [entry('D-1'), entry('D-3')]))
        self.assert_error('entry ids are not 1..n in order')

    def test_index_mismatch(self):
        self.write_d(log('D', [row('D-1')], [entry('D-1'), entry('D-2')]))
        self.assert_error('Index rows do not match entry headings')

    def test_bad_status(self):
        self.write_d(log('D', [row('D-1', 'done')], [entry('D-1')]))
        self.assert_error("D-1: bad status 'done'")

    def test_missing_source(self):
        self.write_d(log('D', [row('D-1')], [entry('D-1', source='')]))
        self.assert_error('D-1: no "Derived from:" or "Originated" line')

    def test_missing_undo(self):
        self.write_w(log('W', [row('W-1')], [entry('W-1', undo='')]))
        self.assert_error('W-1: no "Undo:" line')

    def test_missing_sheet(self):
        self.write_d(log('D', [row('D-1')], [entry('D-1', sheet='questions/Q-9-gone.md')]))
        self.assert_error('D-1: question sheet questions/Q-9-gone.md does not exist')

    def test_main_prints_ok(self):
        self.assertEqual(check_decisions.main(['check_decisions.py', str(self.root)]), 0)

    def test_main_fails_on_error(self):
        self.write_d(log('D', [row('D-1', 'done')], [entry('D-1')]))
        self.assertEqual(check_decisions.main(['check_decisions.py', str(self.root)]), 1)


if __name__ == '__main__':
    unittest.main()
