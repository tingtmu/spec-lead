Task: propose the OpenSpec change `<change>` in <repo path> (branch <branch>, HEAD <sha>). Use the openspec-propose
skill.

Read first: AGENTS.md (or the repo's agent rules), REVIEW.md, the repo's glossary if it has one, the explore record
`.spec-lead/<change>/explore.md`, and <sources that scope this change>.

Scope: <what the change does, quoted from the explore record>. User decisions already taken: <quotes with D-<n> /
W-<n>, or "none">. Predicted review level: <level> (<paths and globs>).

Do:
- proposal.md, design.md, spec deltas and tasks.md; every task with a runnable Verify (command, expected result).
- `openspec validate <change> --strict` exit 0, shown.
- One commit `openspec: propose <change>`, ending with your attribution line per the repo's rules.
- <project notes from workflow decisions>

Intent: the explore record is the whole of the user's intent. A requirement it does not state or imply is a change
of scope: raise it in a question sheet, never add it on your own.

Questions: a fork you may not decide (scope, a user decision, a trade-off with no source to quote) goes in a
question sheet. Write `.spec-lead/<change>/questions/Q-<n>-<slug>.md` from the question-sheet starter (upper half
only: raised by, context, options with trade-offs, your pick; `<n>` = next free number), then
`orca orchestration ask` the coordinator with "Q-<n>, see <path>" and end your turn. Pause the leg, including
review, until the coordinator records the answer in the sheet. Orca's automatic notices and timeouts leave the
question unanswered. Never stage or commit `.spec-lead/`.

Never: push or touch remotes; write the change's code (propose only); write secrets.

Deliverable (worker_done, under ~40 lines): commit sha; capabilities touched; open questions; the validate output.
Then stay available for review findings.
