# Tasks

## 1. Skill entry rule

- [ ] 1.1 SKILL.md: invocation syntax `/spec-lead <change> [auto-level] [intent…]`; entry table rows for stated intent
  (neither artifact only); rewrite "Explore and grilling stay with the user" (three ways to an explore record; clarity
  checked before writing; verbatim save with `Source: user's words, <date>`; re-read state after a stop; existing
  record or proposal → no write, scope change if intent differs; usage hint). Verify:
  `grep -n -i "intent\|explore" skills/spec-lead/SKILL.md` shows each of these rules.
- [ ] 1.2 references/soul.md invariant #4 reworded per design.md ("never runs explore or grilling, never invents
  intent"); records.md folder-tree line for `explore.md`. Verify:
  `grep -n -i "explore" skills/spec-lead/references/soul.md skills/spec-lead/references/records.md` shows the new
  wording and no "only via explore" restriction.
- [ ] 1.3 starters/brief-propose.md: tell the worker a requirement the explore record does not state or imply goes in a
  question sheet as a change of scope. Verify: `grep -n -i "scope" skills/spec-lead/starters/brief-propose.md` shows
  the line.
- [ ] 1.4 GLOSSARY.md: add **Explore record** (Avoid: intent doc, requirements file; checked against review-slices'
  glossary for clashes); adjust **User** and **Lifecycle** so a direct statement of intent is allowed. Verify:
  `grep -c "^\*\*Explore record\*\*" skills/spec-lead/GLOSSARY.md` prints 1, and
  `grep -n -i "intent doc\|requirements file" skills/spec-lead/*.md skills/spec-lead/references/*.md README.md` finds
  only the glossary's _Avoid_ line.
- [ ] 1.5 README.md: line 6 summary and the Usage section (prerequisite sentence and invocation syntax with optional
  intent). Verify: `sed -n 1,30p README.md` shows direct intent as a way in and the new syntax.

## 2. Checks

- [ ] 2.1 `openspec validate widen-explore-record --strict` exits 0 and `openspec validate --specs` reports no errors.
- [ ] 2.2 `python3 -m pytest skills/spec-lead/scripts` passes.
- [ ] 2.3 Walk-through against the edited SKILL.md, each case with its expected outcome recorded in the commit body:
  (a) no artifact, clear intent in invocation → `explore.md` written verbatim with source line, propose leg next;
  (b) no artifact, unclear intent → no file written, stop with explore/grill suggestion;
  (c) stop, then clear intent in a message → state re-read, `explore.md` written, propose leg next;
  (d) proposal exists, intent stated → no `explore.md`, proposal review next;
  (e) `explore.md` exists, new intent → no overwrite, stop as scope change.
  Verify: each case maps to a quoted SKILL.md line.

## Workflow follow-up

- Archive the change after the user agrees, then push only on the user's go-ahead.
