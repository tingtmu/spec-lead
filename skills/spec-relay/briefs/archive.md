Task: archive the OpenSpec change `<change>` in <repo path> (branch <branch>). Its proposal and apply work is pushed
(<remote>/<branch> at <sha>); CI: <all remote checks green | no check reported, archive approved by the user>. Use
the openspec-archive-change skill.
Reviews: <review-slices | no-review>.

Read first: AGENTS.md (or the repo's agent rules), REVIEW.md if present, and the change folder.

If the change is already archived and gone from `openspec list` (a previous attempt stopped), do not archive
again: resume from the archive path with the validation, review and commit steps below that are still missing.
`openspec validate <change> --strict` cannot find an archived change: show its earlier exit-0 output; if there is
none, ask the user as below; only if the user tells you to go on without it, quote that answer in its place in the
deliverable.

Do:
- `openspec validate <change> --strict` exit 0, shown.
- Archive with delta specs synced into openspec/specs/: at the skill's sync prompt choose "Sync now (recommended)",
  or "Archive now" when it reports the specs already synced; when the change has no delta specs, go on without a
  prompt. If the user chose "Archive without syncing", follow that choice instead.
- Main specs: `openspec validate --specs` (non-strict) exit 0, shown. Never require `--specs --strict`: main specs may
  carry warnings that predate this change.
- `openspec list` shows the change gone, shown.
- One commit `openspec: archive <change>`, ending with your attribution line per the repo's rules, plus fix commits
  as review-slices requires.
- If tasks include a suite run, do not tick it: the suite runs on the archived tree, after this commit.
- With review-slices: review your own work with review-slices before `worker_done`, settling review findings as it
  says; stop when `status` says the next step is the user's go-ahead. This task asks for the reviewers review-slices
  starts; start no other helpers. With no-review: skip it.

Ask the user instead of choosing, in any of these cases, and do not commit until the user answers:
- a capability is sync-blocked (the skill offers only "Archive without syncing" or "Cancel");
- the archive folder already exists (name collision);
- tasks are incomplete (the skill asks to confirm);
- `openspec validate <change> --strict` or `openspec validate --specs` fails;
- openspec-archive-change stops or asks at any other point (for example a failed sync, or a failed validation after
  archiving);
- anything review-slices says goes to the user.

Questions: ask in full in one message, nothing in a file:

    orca orchestration ask --question "<what happened, the skill's own options, your pick>" --options "<option a>,<option b>"

then end your turn. Pause the leg, including review, until the coordinator relays the user's actual answer as a
reply or follow-up. Orca's automatic notices and timeouts leave the question unanswered.

Never: push or touch remotes; reword specs beyond what the deltas say; write secrets.

Deliverable (`worker_done`, under ~30 lines): HEAD SHA; commit sha; archive path; the validate and list output;
anything that did not sync cleanly; with review-slices, the last `status` lines (level, load, `next:`, door). Then
stay available.
