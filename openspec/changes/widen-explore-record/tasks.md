# Tasks

## 1. Skill entry rule

- [ ] 1.1 SKILL.md: invocation syntax `/spec-lead <change> [auto-level] [intent…]`; entry table rows 1-2 for stated
  intent; rewrite "Explore and grilling stay with the user" (three ways to an explore record, verbatim save with source
  line, unclear → stop and suggest explore, existing record → stop, usage hint). Verify: `grep -n "explore" skills/spec-lead/SKILL.md` shows the new wording and no "explore or grill first" as the only option.
- [ ] 1.2 references/soul.md invariant #4 reworded per design.md; records.md folder tree line for `explore.md`. Verify:
  `grep -n "explore" skills/spec-lead/references/soul.md skills/spec-lead/references/records.md`.
- [ ] 1.3 GLOSSARY.md: add **Explore record** (checked against review-slices' glossary for clashes); adjust **User** and
  **Lifecycle** so a direct statement of intent is allowed. Verify: the term appears once and no _Avoid_ word is used.
- [ ] 1.4 README.md line 6 and, if needed, legs.md:87 and starters/brief-propose.md wording. Verify:
  `grep -rn -i "explore" skills/spec-lead README.md` has every hit consistent with the new definition.

## 2. Checks

- [ ] 2.1 `openspec validate widen-explore-record --strict` exits 0 and `openspec validate --specs` reports no errors.
- [ ] 2.2 `python3 -m pytest skills/spec-lead/scripts` passes.

## Workflow follow-up

- Archive the change after the user agrees, then push only on the user's go-ahead.
