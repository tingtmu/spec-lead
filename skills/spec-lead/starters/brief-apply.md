Task: apply the OpenSpec change `<change>` in <repo path> (branch <branch>, HEAD <sha>). Use the
openspec-apply-change skill.

Read first: AGENTS.md (or the repo's agent rules), REVIEW.md, the repo's glossary if it has one, and the change
folder openspec/changes/<change>/ (proposal.md, design.md, tasks.md, specs/).

Do:
- Tasks <first> through <last> of tasks.md, in order, ticking each box as it is done. Do NOT do the review, suite or
  "Workflow follow-up" tasks: the coordinator runs those.
- For every task's Verify: run the command and keep the command, exit code and relevant output lines; quote them in
  your report. No "done" without shown output.
- Commit in small logical commits (Conventional Commits), each ending with your attribution line per the repo's
  rules. No review trailer: the coordinator adds it after review.
- <project notes from workflow decisions: test commands, tools, folders>

Questions: if a task cannot be done as written (a contradiction between tasks, design and specs, a requirement in
force it breaks, a verify that cannot pass as planned), write `.spec-lead/<change>/questions/Q-<n>-<slug>.md` from
the question-sheet starter (upper half only: raised by, context, options with trade-offs, your pick; `<n>` = next
free number), then `orca orchestration ask` the coordinator with "Q-<n>, see <path>" and end your turn. Pause the
leg, including review, until the coordinator records the answer in the sheet. Orca's automatic notices and
timeouts leave the question unanswered. Do not improvise a design change. Never stage or commit `.spec-lead/`.

Never: push or touch remotes; edit REVIEW.md or the repo's agent rules; loosen a test to make it pass; write secrets.

Deliverable (worker_done, under ~60 lines): commits (short sha + subject); per task: done/blocked, the Verify
command, its exit code and 1-3 key output lines; any deviation from tasks.md with the reason; anything left open.
Then stay available: review findings will be sent to you.
