Task: apply the OpenSpec change `<change>` in <repo path> (branch <branch>, HEAD <sha>). Use the
openspec-apply-change skill. Reviews: <review-slices | no-review>.

Read first: AGENTS.md (or the repo's agent rules), REVIEW.md if present, the repo's glossary if it has one, and the
change's context files as openspec-apply-change lists them.

Do:
- Every open task, in order, ticking each at the source path and line openspec-apply-change gives.
- For every task's Verify: run the command and keep the command, exit code and relevant output lines. No "done"
  without shown output.
- If HEAD already holds all tasks (a restart), re-run the Verify steps and the review for the current HEAD and report.
- Commit in small logical commits (Conventional Commits), each ending with your attribution line per the repo's
  rules.
- With review-slices: before `worker_done`, review your own work with review-slices as its skill says, at the level
  and load its `status` computes, and settle every review finding as review-slices says (you fix, or reject with the
  reason; its reviewers rule on disputes). Do not push: stop when `status` says the next step is the user's go-ahead.
  This task asks for the reviewers review-slices starts; start no other helpers.
- With no-review: skip review-slices; the shown Verify output is the evidence.

Questions: the user decides every fork you may not decide yourself (scope, a contradiction between tasks, design and
specs, a requirement a task breaks, a verify that cannot pass as planned, or anything review-slices says goes to the
user). Ask it in full in one message, nothing in a file:

    orca orchestration ask --question "<context in 2-5 lines, the question, each option with its trade-offs, your pick>" --options "<option a>,<option b>"

then end your turn. Pause the leg, including review, until the coordinator relays the user's actual answer as a
reply or follow-up. Orca's automatic notices and timeouts leave the question unanswered. If an
answer changes the plan, update the change's artifacts as openspec-apply-change says. Never decide on the user's
behalf and never improvise a design change.

Never: push or touch remotes; edit REVIEW.md or the repo's agent rules; loosen a test to make it pass; write secrets.

Deliverable (`worker_done`, under ~60 lines): HEAD SHA; commits (short sha + subject); per task: done or blocked,
the Verify command, its exit code and 1-3 key output lines; with review-slices, the last `status` lines (level, load,
`next:`, door); any deviation from tasks.md with the reason; anything left open. Then stay available: questions and
the push gate may come back to you.
