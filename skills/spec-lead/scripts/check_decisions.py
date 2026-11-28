#!/usr/bin/env python3
"""Check a project's spec lead decision logs.

Usage: check_decisions.py [SPEC_LEAD_DIR]   (default: ./.spec-lead)

Checks WORKFLOW-DECISIONS.md (W-<n>) and every <change>/DECISIONS.md (D-<n>): entry ids run 1..n in order, Index
rows match entry headings, statuses are valid, each entry has a `Derived from:` or `Originated` line and an `Undo:`
line, and every linked question sheet exists. Prints `decision logs ok` and exits 0, or one line per problem and
exits 1.
"""
import re
import sys
from pathlib import Path

STATUS = re.compile(r'^(active|withdrawn|(superseded|corrected) by [\w#-]+)$')
SOURCE = re.compile(r'(?m)^- (Derived from:|Originated)')
UNDO = re.compile(r'(?m)^- Undo:')
SHEET = re.compile(r'(?m)^- Sheet: (\S+)')


def entries(text, prefix):
    """Return [(id, body)] for each `## <prefix>-<n> — <title>` heading, body up to the next `## ` heading."""
    heads = list(re.finditer(rf'(?m)^## ({prefix}-\d+) — .*$', text))
    found = []
    for head in heads:
        rest = text[head.end():]
        nxt = re.search(r'(?m)^## ', rest)
        found.append((head.group(1), rest[:nxt.start()] if nxt else rest))
    return found


def check_log(path, prefix):
    text = path.read_text(encoding='utf-8')
    found = entries(text, prefix)
    ids = [eid for eid, _ in found]
    rows = re.findall(rf'(?m)^\| ({prefix}-\d+) \|(.*)\|\s*$', text)
    errs = []
    if ids != [f'{prefix}-{i}' for i in range(1, len(ids) + 1)]:
        errs.append('entry ids are not 1..n in order')
    if [rid for rid, _ in rows] != ids:
        errs.append('Index rows do not match entry headings')
    for rid, rest in rows:
        status = rest.split('|')[-1].strip()
        if not STATUS.match(status):
            errs.append(f'{rid}: bad status {status!r}')
    for eid, body in found:
        if not SOURCE.search(body):
            errs.append(f'{eid}: no "Derived from:" or "Originated" line')
        if not UNDO.search(body):
            errs.append(f'{eid}: no "Undo:" line')
        for sheet in SHEET.findall(body):
            if not (path.parent / sheet).is_file():
                errs.append(f'{eid}: question sheet {sheet} does not exist')
    return [f'{path}: {e}' for e in errs]


def check(root):
    root = Path(root)
    if not root.is_dir():
        return [f'{root}: not a directory']
    workflow = root / 'WORKFLOW-DECISIONS.md'
    errors = check_log(workflow, 'W') if workflow.is_file() else [f'{workflow}: missing']
    for log in sorted(root.glob('*/DECISIONS.md')):
        errors += check_log(log, 'D')
    return errors


def main(argv):
    if len(argv) > 2:
        print(__doc__.strip().splitlines()[2], file=sys.stderr)
        return 2
    errors = check(argv[1] if len(argv) == 2 else '.spec-lead')
    print('\n'.join(errors) or 'decision logs ok')
    return 1 if errors else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
