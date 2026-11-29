# Design

## Context

See proposal.md - Why. spec lead's coordinator loads SKILL.md, the soul, legs, gates, records and the glossary, and
its briefs tell workers to write question sheets. Orca already offers what a records-free coordinator needs:
`worker-start --spec-file -` takes a brief on stdin, `ask --question <text> --options <csv>` carries a whole question
in the message, and `run-list` / `run-use` / `check` let a fresh coordinator find its Run again. review-slices is
written for an agent checking its own work: the author starts fresh read-only reviewers and settles their findings
("Never act as Slice 2 for your own work").

## Goals / Non-Goals

**Goals:**
- A coordinator whose context stays small for the whole change: one short SKILL.md, two brief files read only when a
  worker starts, no records.
- Every decision reaches the user word for word; nothing is decided or summarised on the way.
- Resume after `/clear` from the repo and Orca alone.

**Non-Goals:**
- No propose, explore or grilling, and no design gate: starting `/spec-relay` is the user's go-ahead for apply.
- No auto levels, workflow decisions, checkpoint tags or predicted review level.
- No change to spec-lead. Listing the four sync cases in spec-lead's archive brief too is left for a later change.

## Decisions

- **A separate skill, not a fourth auto level.** An auto level would add text to spec-lead and need soul invariants 5
  and 7 loosened; a sibling skill loads only its own ~150 lines and leaves the soul untouched. Alternative rejected:
  `auto-none` inside spec-lead.
- **Self-contained folder.** `skills/spec-relay/` may be installed alone, so it links nowhere outside itself. The few
  rules it shares with spec lead are restated briefly in its SKILL.md: push only on the go-ahead for that push, no
  tags, no force; archive only after green CI; never read a worker's terminal to steer it; a closed Codex question is
  answered with `send`; check the worker's approval setting on first use. The drift this risks is
  accepted for ~10 lines.
- **Words.** It keeps "coordinator", "worker", "leg", "brief", "push gate" and review-slices' words with spec lead's
  meanings, and says in one line that its coordinator decides nothing (narrower than spec lead's glossary entry). It
  adds no glossary term; AGENTS.md says the glossary binds both skills.
- **Briefs as files in the skill, sent on stdin.** `briefs/apply.md` and `briefs/archive.md` hold the worker's task
  with a few placeholders (change, branch, review mode). The coordinator fills them in memory and pipes them to
  `worker-start --spec-file -`, so no brief is written into the repo. Alternative rejected: briefs inline in SKILL.md
  (loaded on every turn although used twice).
- **Resume first, then the state table.** The coordinator first looks for its Run in `run-list`: objective
  `spec-relay <change> <branch>`; more than one match → ask the user which. With a Run, it binds it (`run-use`), reads
  unread mail without consuming it (`check --peek`; `check --all` for recent history after a `/clear`) and the workers
  (`worker-list`, `worker-show`). **A worker that has not exited owns the state**: the leg is that worker's leg, and
  the coordinator waits for it or relays its pending question. It starts a new worker for a leg only when the earlier
  one has exited; when liveness is unclear, it asks the user. The entry check (planning done and committed) runs only
  on a fresh start, with no Run, so a worker's uncommitted edits never send a resumed change back to propose.
- **Entry and state table**, used when no worker is live (first matching row wins):

  | State | Action |
  |---|---|
  | change not found (active or archived), or it lives in a registered store | stop, name it |
  | fresh start: planning artifacts not all done, or not all committed | stop: finish propose first |
  | review-mode check fails (see below) | stop and ask |
  | uncommitted changes under `openspec/` or the change's paths | stop, show `git status`, ask |
  | active, apply `progress.remaining` > 0 | apply leg (start the apply worker) |
  | active, all tasks done, ahead of the push target | push gate 1 if the apply worker reported ready, else apply leg |
  | active, all tasks done, not ahead | CI of the pushed SHA, then the archive leg |
  | archived and committed, ahead of the push target | push gate 2 if the archive worker reported ready, else archive leg |
  | archived and committed, not ahead | done |
  | behind or diverged from the push target | stop, show it, ask |

  "Planning done and committed" = every path in `openspec status --json` `artifactPaths.*.existingOutputPaths` for the
  required artifacts is tracked (`git ls-files --error-unmatch`) and clean (`git status --porcelain`). Task counts come
  from `openspec instructions apply --change <change> --json` (`progress`), not from parsing tasks.md. The **push
  target** is the branch's upstream; with none, the coordinator asks the user for the remote and branch at push gate 1
  and compares against that remote ref (all commits count as ahead when it does not exist yet). "Reported ready" =
  the worker's `worker_done` names its HEAD SHA, each Verify's output, and (unless `no-review`) review-slices `status`
  saying the next step is the user's go-ahead to push; after a `/clear` the coordinator finds that report with
  `check --all`, or runs review-slices `status` itself, the same public command the push guard uses.
- **Verbatim relay.** Workers ask with `orca orchestration ask --question "<full text>" [--options <csv>]`. The
  coordinator prints `<leg> worker asks:` followed by the text and options exactly, and sends the user's reply
  exactly with `reply --id <message id>`; when the reply fails because the question already closed (a Codex worker's
  ask closes when its turn ends), it sends the same text with `send` to that worker's dispatch. The worker, not the
  coordinator, folds an answer that changes the plan into the change's artifacts, as openspec-apply-change already
  does.
- **Reviews inside the worker.** The briefs tell each worker to run review-slices on its own work before
  `worker_done`, settle findings as review-slices says, and ask the user (through the coordinator) where review-slices
  requires the user. The coordinator runs no reviewer.
- **Review mode check.** REVIEW.md with a ```` ```review-slices ```` block present: `no-review` is refused.
  Absent and no `no-review`: stop and ask whether the user meant `no-review`. Absent and `no-review`: workers skip
  review-slices but still show each task's Verify output.
- **Push gates.** The coordinator shows the push target, the HEAD SHA, `git log --oneline <target>..HEAD`, and what
  the worker reported (Verify output; review-slices' `status` lines, including its door line, unless `no-review`),
  and asks for the go-ahead for pushing that SHA. Just before pushing it re-checks that HEAD is still that SHA (else
  it asks again), then runs `git push --no-follow-tags <remote> <sha>:refs/heads/<branch>`. A go-ahead covers one
  push. A push the review-slices guard refuses is shown to the user and sent to the worker to fix; the retry needs a
  new go-ahead.
- **CI.** After push 1, the coordinator waits for every check the remote reports for the pushed SHA (for a GitHub
  remote, the commit's check runs and statuses: `gh api repos/{owner}/{repo}/commits/<sha>/check-runs` and
  `.../status`). Pending waits; red stops the change and is shown to the user; unreadable results go to the user.
  When the remote reports no check at all for the SHA, the coordinator asks the user whether to go on to archive
  instead of judging that the repo has no CI.
- **Sync at archive.** The archive brief tells the worker to choose "Sync now (recommended)" (or "Archive now" when
  already synced, or go on when the change has no delta specs) and to ask the user in the four cases the spec names
  and at any other point where openspec-archive-change itself stops or asks (for example a failed sync or a failed
  validation after archiving).
- **Worker start.** `worker-start --run <run> --spec-file - --task-title "<apply|archive> <change>" --worktree current
  --agent <claude|codex> --model <id> --effort medium --keep-open --json`, with the brief on stdin. On first use of an
  agent in a project the coordinator confirms the worker's approval setting is not full access.

## Risks / Trade-offs

- [The coordinator paraphrases or adds a pick despite the rule] → the rule is the skill's core and stated first; the
  spec's "no recommendation" scenario is part of the walk-through check.
- [Two copies of shared rules drift (an Orca flag, the Codex `send` quirk)] → kept to a short restated list; a later
  spec-lead change that alters one names spec-relay in its impact.
- [No audit trail of the user's answers] → accepted: the user answered them directly; answers that change the plan
  land in the change's artifacts by the worker.
- [Checks that start late look like "no CI"] → the coordinator never decides "no CI": an empty check list goes to the
  user.
- [The user forgets `no-review` on a resume] → the review-mode check stops and asks again; nothing is skipped.
- [Worker-run review costs the same tokens as before] → accepted: they leave the coordinator's context, which is the
  cost that grows over a whole change.

## Migration Plan

Additive: a new skill folder and doc edits. Rollback is reverting the commits; spec-lead is untouched.
