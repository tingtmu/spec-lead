## Why

spec-relay keeps the user in the loop, yet it runs a coordinator whose whole job is relaying: it starts workers through
Orca Runs, passes every question word for word, and resumes from Orca Run and inbox state. That relay is the
heaviest and least reliable part of the skill, and it buys nothing when the user is already present. The only
link between the two legs is "wait for green CI, then start the archive agent", which a script does
more reliably than an agent.

## What Changes

- **BREAKING**: no coordinator. The user runs `/spec-relay <change>` in their own agent session, which does the
  apply leg and asks the user its questions directly.
- That session holds push gate 1 and pushes on the user's go-ahead, then runs a new script,
  `scripts/relay-archive.sh`, that waits for the pushed SHA's CI and, when it is green, starts an archive worker in
  the same worktree with `orca agent launch`.
- On red CI the apply session shows the failing checks and, on the user's word, fixes them and returns to push
  gate 1. When no check is reported, it asks the user.
- The archive worker asks the user directly in its own tab and holds push gate 2.
- **BREAKING**: the `no-review` argument is dropped; review mode follows REVIEW.md (review-slices block present →
  reviews on).
- Resume needs no Orca state: openspec-apply-change resumes open tasks; apply work already pushed → run the script.
- Removed: the relay of questions, Orca Runs/tasks/inbox, `briefs/apply.md` (folded into SKILL.md).
- Orca stays required, only for `orca agent launch`.

## Capabilities

### New Capabilities

### Modified Capabilities

- `relay-lifecycle`: drops the coordinator, verbatim relay, Orca-state resume and the `no-review` word; push gates,
  CI wait, archive handoff, workers per leg and preflight change accordingly.

## Impact

`skills/spec-relay/` (SKILL.md, briefs/, new scripts/relay-archive.sh), README.md spec relay section, AGENTS.md
dependency line. spec-lead is unaffected.
