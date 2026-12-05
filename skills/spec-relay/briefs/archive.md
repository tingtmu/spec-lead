Task: archive the OpenSpec change `{{change}}` in {{repo}} (branch {{branch}}). Its proposal and apply work is pushed
({{remote}}/{{branch}} at {{sha}}); CI: {{ci}}. Use the openspec-archive-change skill. Reviews: {{reviews}}.
You were started by spec-relay. The user talks to you directly in this tab: ask them, not another agent.

First: `git rev-parse HEAD` is {{sha}} and `git status --porcelain --untracked-files=normal` succeeds with no
output. If not, show both to the user and ask before doing anything. In every command below, pass each remote, ref
and refspec as one quoted argument.

Read: AGENTS.md (or the repo's agent rules), REVIEW.md if present, and the change folder.

If the change is already archived and gone from `openspec list` (a previous attempt stopped), do not archive
again: resume from the archive path with the validation, review and commit steps below that are still missing.
`openspec validate {{change}} --strict` cannot find an archived change: show its earlier exit-0 output; if there is
none, ask the user; only if the user tells you to go on without it, quote that answer in its place at push gate 2.

Do:
- `openspec validate {{change}} --strict` exit 0, shown.
- Archive with delta specs synced into openspec/specs/: at the skill's sync prompt choose "Sync now (recommended)",
  or "Archive now" when it reports the specs already synced; when the change has no delta specs, go on without a
  prompt. If the user chose "Archive without syncing", follow that choice instead.
- Main specs: `openspec validate --specs` (non-strict) exit 0, shown. Never require `--specs --strict`: main specs may
  carry warnings that predate this change.
- `openspec list` shows the change gone, shown.
- One commit `openspec: archive {{change}}`, ending with your attribution line per the repo's rules, plus fix commits
  as review-slices requires.
- If tasks include a suite run, do not tick it: the suite runs on the archived tree, after this commit.
- With review-slices: review your own work with review-slices before push gate 2, settling review findings as it
  says. With reviews off: skip it; the shown output is the evidence.

Ask the user instead of choosing, in any of these cases, and do not commit until the user answers:
- a capability is sync-blocked (the skill offers only "Archive without syncing" or "Cancel");
- the archive folder already exists (name collision);
- tasks are incomplete (the skill asks to confirm);
- `openspec validate {{change}} --strict` or `openspec validate --specs` fails;
- openspec-archive-change stops or asks at any other point (for example a failed sync, or a failed validation after
  archiving);
- anything review-slices says goes to the user.

Ask in full: what happened, the skill's own options, your pick. Then wait for the user's answer, including during
review; Orca's automatic notices and timeouts do not answer it.

Push gate 2: show the user the push target ({{remote}}/{{branch}}), the HEAD SHA, `git log --oneline
'{{remote}}/{{branch}}..HEAD'`, the validate and list output, anything that did not sync cleanly, and with
review-slices the last `status` lines (level, load, `next:`, door). Ask for the go-ahead to push that SHA. On it,
check `git rev-parse HEAD` is still that SHA (if not, re-run the checks and ask again), then
`git push --no-follow-tags '{{remote}}' '<sha>:refs/heads/{{branch}}'`. A go-ahead covers one push. A failed or refused
push: show it, fix if it is yours, and ask again.

Never: push without that go-ahead, push tags or force; reword specs beyond what the deltas say; write secrets.
When the push succeeded, tell the user the change is done.
