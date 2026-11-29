# Proposal

## Why

spec lead costs more tokens than the user expects. Even at `auto-low`, where its coordinator decides nothing, it
loads about 700-900 lines of rules and writes question sheets, decision logs, a tracker and gate packets, and it runs
every review itself. For the user, explore and propose are the legs that need them; apply and archive need little or
none of their attention except the two push gates. A small, separate skill that only carries a change from a
committed proposal through apply and archive would keep the user in the loop for every decision while the coordinator
holds almost nothing.

## What Changes

- New skill `spec-relay` at `skills/spec-relay/`, published from this repo beside `spec-lead`, invoked as
  `/spec-relay <change> [no-review]`. spec lead is unchanged.
- It starts only after the user has finished propose: the change's planning artifacts are complete and committed;
  otherwise it stops and says to finish propose first. It never proposes, explores or grills.
- Its coordinator **decides nothing and writes no records**: no `.spec-lead/` folder, question sheets, decision logs,
  tracker or gate packets. It starts the apply worker and the archive worker, shows each worker's question to the user
  exactly as written and sends back the user's exact answer, asks for the go-ahead at each push gate, pushes on it,
  and waits for CI.
- Its state comes only from the repo (openspec status, tasks.md, git, review-slices `status`) and from Orca (the Run
  and its workers), so `/clear` and a fresh `/spec-relay <change>` resume at the same point.
- Each worker runs review-slices on its own work, as review-slices is meant to be used; the coordinator runs no
  review and judges no review finding. `no-review` turns reviews off only in a repo without review-slices; a repo
  without a review-slices REVIEW.md and no `no-review` word stops and asks, never skipping reviews silently.
- Two push gates (apply work, then archive), each pushed by the coordinator on the user's go-ahead for that push
  and SHA; the archive leg starts only after every remote check of the first push is green (no checks reported: the
  user is asked).
- The archive worker accepts openspec-archive-change's sync prompt (archive syncs delta specs) and asks the user only
  when a capability is sync-blocked, the archive folder already exists, tasks are incomplete, the change's strict
  validation fails, or the archive skill stops or asks anywhere else.
- Workers keep spec lead's defaults: apply on Claude Opus 5.5 at medium effort, archive on Codex gpt-6.1-terra at
  medium effort.

## Capabilities

### New Capabilities

- `relay-lifecycle`: how spec-relay carries a committed proposal through apply and archive: entry check, state from
  the repo and Orca, a coordinator that decides and records nothing, worker-run reviews with the `no-review` rule,
  push gates, CI, and sync at archive.

### Modified Capabilities

- `skill-distribution`: the repo publishes two skills, `spec-lead` and `spec-relay`, each installed folder
  self-contained; the no-project-specifics rule covers both.

## Impact

- New: `skills/spec-relay/SKILL.md`, `skills/spec-relay/briefs/apply.md`, `skills/spec-relay/briefs/archive.md`,
  `skills/spec-relay/agents/openai.yaml`.
- Edited: `README.md` (spec-relay section, install, layout), `AGENTS.md` (repo holds two skills; the glossary binds
  both).
- Unchanged: everything under `skills/spec-lead/`.
- Dependencies of spec-relay: OpenSpec CLI and its apply and archive skills, Orca orchestration, and review-slices
  unless `no-review`.
