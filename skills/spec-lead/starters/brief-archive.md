Task: archive the OpenSpec change `<change>` in <repo path> (branch <branch>). Its proposal and apply work is
reviewed and pushed (<remote>/<branch> at <sha>), and every remote check of that push is green. Use the
openspec-archive-change skill.

Read first: AGENTS.md (or the repo's agent rules), REVIEW.md, the change folder, and tasks.md's "Workflow follow-up".

If the change is already archived and gone from `openspec list` (a previous attempt stopped), do not archive
again: resume from the archive path with the items under "Do" that are still missing. `openspec validate <change>
--strict` cannot find an archived change: show its earlier exit-0 output; if there is none, raise a question sheet as
in the cases below.

Do:
- `openspec validate <change> --strict` exit 0, shown.
- Archive with delta specs synced into openspec/specs/: at the skill's sync prompt choose "Sync now (recommended)",
  or "Archive now" when it reports the specs already synced; when the change has no delta specs, go on without a
  prompt. `openspec list` shows the change gone, shown. If the user chose "Archive without syncing", follow that
  choice instead.
- Main specs: `openspec validate --specs` (non-strict) exit 0, shown. Never require `--specs --strict`: main specs
  may carry warnings that predate this change.
- Never tick a suite task: the suite runs on the archived tree, after this commit.
- One commit `openspec: archive <change>`, ending with your attribution line per the repo's rules.
- <project notes from workflow decisions>

Raise a question sheet instead of choosing, in any of these cases, and do not commit until it is answered. Start
its Context with `For the user:` (the user decides it, never the coordinator):
- a capability is sync-blocked (the skill offers only "Archive without syncing" or "Cancel");
- the archive folder already exists (name collision);
- tasks are incomplete (the skill asks to confirm);
- `openspec validate <change> --strict` or `openspec validate --specs` fails;
- openspec-archive-change stops or asks at any other point (for example a failed sync, or a failed validation after
  archiving).

Questions: a fork you may not decide goes in `.spec-lead/<change>/questions/Q-<n>-<slug>.md` from the
question-sheet starter (upper half only: raised by, context, options with trade-offs, your pick; `<n>` = next free
number); then `orca orchestration ask` the coordinator with "Q-<n>, see <path>" and end your turn. Pause the leg,
including review, until the coordinator records the answer in the sheet. Orca's automatic notices and timeouts
leave the question unanswered. Never stage or commit `.spec-lead/`.

Never: push or touch remotes; reword specs beyond what the deltas say; write secrets.

Deliverable (worker_done, under ~30 lines): commit sha, archive path, the validate and list output, anything that
did not sync cleanly. Then stay available for review findings.
