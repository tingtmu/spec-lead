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
  and 7 loosened; a sibling skill loads only its own ~100 lines and leaves the soul untouched. Alternative rejected:
  `auto-none` inside spec-lead.
- **Self-contained folder.** `skills/spec-relay/` may be installed alone, so it links nowhere outside itself. The few
  rules it shares with spec lead are restated briefly in its SKILL.md: push only on the go-ahead for that push, by
  branch name, no tags, no force; archive only after green CI; never read a worker's terminal to steer it; a Codex
  worker's question is answered with `send`; check the worker's approval setting on first use. The drift this risks is
  accepted for ~10 lines.
- **Words.** It keeps "coordinator", "worker", "leg", "brief", "push gate" and review-slices' words with spec lead's
  meanings, and says in one line that its coordinator decides nothing (narrower than spec lead's glossary entry). It
  adds no glossary term; AGENTS.md says the glossary binds both skills.
- **Briefs as files in the skill, sent on stdin.** `briefs/apply.md` and `briefs/archive.md` hold the worker's task
  with a few placeholders (change, branch, review mode). The coordinator fills them in memory and pipes them to
  `worker-start --spec-file -`, so no brief is written into the repo. Alternative rejected: briefs inline in SKILL.md
  (loaded on every turn although used twice).
- **Entry and state table** (first matching row wins):

  | State | Action |
  |---|---|
  | change not found (active or archived) | stop, name it |
  | planning artifacts not all done, or `openspec/changes/<change>/` uncommitted | stop: finish propose first |
  | review-mode check fails (see below) | stop and ask |
  | active, tasks not all ticked, or review not passed | apply leg (start or resume the apply worker) |
  | active, review passed (or `no-review` and all tasks ticked), branch ahead of upstream | push gate 1 |
  | active, branch not ahead of upstream | wait for CI of HEAD, then the archive leg |
  | archived, branch ahead of upstream | push gate 2 (after the archive worker reports) |
  | archived, branch not ahead of upstream | done |

  "Committed" = `git status --porcelain -- openspec/changes/<change>` prints nothing and `git ls-files` lists the
  change's artifacts. "Review passed" = review-slices `status` says its next step is the user's go-ahead to push.
  "Ahead" = `git rev-list --count @{upstream}..HEAD` > 0, or no upstream yet.
- **Resume through Orca.** The Run is created with `--objective "<change>"`; a fresh coordinator finds it in
  `run-list`, binds it with `run-use`, reads pending messages with `check` and live workers with `worker-list`. It
  starts a new worker only when no live one exists for the leg.
- **Verbatim relay.** Workers ask with `orca orchestration ask --question "<full text>" [--options <csv>]`. The
  coordinator prints `<leg> worker asks:` followed by the text and options exactly, and sends the user's reply
  exactly (Claude worker: `reply`; Codex worker: `send` to its dispatch). The worker, not the coordinator, folds an
  answer that changes the plan into the change's artifacts, as openspec-apply-change already does.
- **Reviews inside the worker.** The briefs tell each worker to run review-slices on its own work before
  `worker_done`, settle findings as review-slices says, and ask the user (through the coordinator) where review-slices
  requires the user. The coordinator runs no reviewer.
- **Review mode check.** REVIEW.md with a ```` ```review-slices ```` block present: `no-review` is refused.
  Absent and no `no-review`: stop and ask whether the user meant `no-review`. Absent and `no-review`: workers skip
  review-slices but still show each task's Verify output.
- **Push gates.** The coordinator shows `git log --oneline @{upstream}..HEAD`, the worker's reported review and suite
  result, and asks for the go-ahead for this push; on it, `git push <remote> <branch>`. A go-ahead covers one push.
- **CI.** After push 1, the coordinator waits for every remote check of the pushed commit (for a GitHub remote,
  `gh run list --commit <sha>` / `gh run watch`). A red check is shown to the user and stops the change. A repo with
  no CI configured goes straight to archive.
- **Sync at archive.** The archive brief tells the worker to choose "Sync now (recommended)" (or "Archive now" when
  already synced) and to ask the user only in the four cases the spec names.

## Risks / Trade-offs

- [The coordinator paraphrases or adds a pick despite the rule] → the rule is the skill's core and stated first; the
  spec's "no recommendation" scenario is part of the walk-through check.
- [Two copies of shared rules drift (an Orca flag, the Codex `send` quirk)] → kept to a short restated list; a later
  spec-lead change that alters one names spec-relay in its impact.
- [No audit trail of the user's answers] → accepted: the user answered them directly; answers that change the plan
  land in the change's artifacts by the worker.
- ["No CI" misread when checks start late] → wait for the remote to report checks for the commit before deciding;
  when unsure, ask the user.
- [Worker-run review costs the same tokens as before] → accepted: they leave the coordinator's context, which is the
  cost that grows over a whole change.

## Migration Plan

Additive: a new skill folder and doc edits. Rollback is reverting the commits; spec-lead is untouched.
