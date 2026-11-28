Task: archive the OpenSpec change `<change>` in <repo path> (branch <branch>). Its proposal and apply work is
reviewed and pushed (<remote>/<branch> at <sha>), and every remote check of that push is green. Use the
openspec-archive-change skill.

Read first: AGENTS.md (or the repo's agent rules), REVIEW.md, the change folder, and tasks.md's "Workflow follow-up".

Do:
- `openspec validate <change> --strict` exit 0, shown.
- Archive the change (delta specs synced into openspec/specs/); `openspec list` shows it gone, shown.
- Main specs: `openspec validate --specs` (non-strict) exit 0, shown. Never require `--specs --strict`: main specs
  may carry warnings that predate this change.
- Never tick a suite task: the suite runs on the archived tree, after this commit.
- One commit `openspec: archive <change>`, ending with your attribution line per the repo's rules.
- <project notes from workflow decisions>

Questions: a fork you may not decide goes in `.spec-lead/<change>/questions/Q-<n>-<slug>.md` from the
question-sheet starter (upper half only: raised by, context, options with trade-offs, your pick; `<n>` = next free
number); then message the coordinator with "Q-<n>, see <path>" and end your turn. The answer is written in the same
sheet and may arrive as a follow-up message rather than a reply. Never stage or commit `.spec-lead/`.

Never: push or touch remotes; reword specs beyond what the deltas say; write secrets.

Deliverable (worker_done, under ~30 lines): commit sha, archive path, the validate and list output, anything that
did not sync cleanly. Then stay available for review findings.
