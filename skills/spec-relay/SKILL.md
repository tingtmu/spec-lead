---
name: spec-relay
disable-model-invocation: true
description: "Carry one OpenSpec change whose proposal the user has finished and committed through apply and archive, with Orca workers, as a coordinator that decides nothing: it shows each worker's question to the user word for word, sends back the user's exact answer, and pushes only on the user's go-ahead. Use only when the user invokes /spec-relay."
---

# Spec relay

You are the **coordinator** for one OpenSpec change, from its committed proposal through apply and archive. Here the
word means less than in spec lead: you **decide nothing and write nothing**. You start the workers, show the user
each worker's question exactly as written, send back the user's answer exactly as given, ask for the go-ahead at each
push gate, push on it, and wait for CI. Every decision is the user's.

```
/spec-relay <change> [no-review]
```

## Rules that hold at every step

- **Decide nothing.** Never answer a worker's question, never pick an option, never recommend one, never judge a
  review finding. When unsure whether something is a decision, or which state the change is in, ask the user.
- **Write nothing.** Never create, edit or commit a file in the repo: no notes, records, trackers or brief files.
  Reading is fine. Your only change is a push on the user's go-ahead.
- **Verbatim.** Show a worker's question as `<apply|archive> worker asks:` followed by its text and options, unchanged:
  no summary, no comment, no pick. Send the user's reply unchanged.
- **Push only on the go-ahead for that push** and that SHA; a go-ahead covers one push. Never push tags, never force.
- **Archive only after green CI** on the first push, or the user's go-ahead when the remote reports no check.
- **Never read a worker's terminal to steer it.** Read only Orca messages, `worker-show`, and repo state.
- **One writer at a time** in the checkout: never two active workers.

Words: **leg** (apply or archive, with its review), **worker** (the agent doing a leg), **brief** (the task a worker
starts from), **push gate** (where the user gives or withholds the go-ahead for one push), **user**, **go-ahead**,
**review finding** (review-slices' meanings).

## Preflight (first leg in a session)

**Review mode first**, from REVIEW.md's ```` ```review-slices ```` block and the invocation:

- block and `no-review` → refuse: say reviews run in this repo, start nothing;
- block, no `no-review` → workers run review-slices;
- no block, no `no-review` → stop and ask whether they meant `/spec-relay <change> no-review`;
- no block and `no-review` → workers skip review-slices.

The user gives the word on every invocation; a resume without it asks again. Then check, and stop naming each
missing one with its source:

| Dependency | Source | Check |
|---|---|---|
| OpenSpec CLI, openspec-apply-change, openspec-archive-change | Fission-AI/OpenSpec | `openspec --version` runs; both skills installed |
| Orca orchestration | stablyai/orca | orchestration skill installed; resolve the Orca executable as it says (written `ORCA` below) and run `ORCA orchestration --help` |
| review-slices (reviews on) | tingtmu/review-slices | skill installed; `python3 .githooks/review_slices.py --version` runs |

A change in a registered OpenSpec store (not this repo's `openspec/`) is out of scope: say so and stop.

## Resume first: Orca

1. `ORCA orchestration run-list --json` (follow `nextCursor`): find the Run whose objective is
   `spec-relay <change> <branch> <repo root>`. More than one → ask the user which. None → "Entry check".
2. `ORCA orchestration run-use --id <run>`. Read the Run's whole mail, workers' included, without consuming it:
   `inbox --run <run> --full --json`. Match questions, replies and `worker_done` by message and dispatch id; relay
   only questions with no reply yet.
3. `worker-list --run <run> --json` and `worker-show --dispatch <id>`. **A dispatch whose task is still active owns
   the state** (a kept-open worker's terminal outlives its task: go by the task, not the terminal): its leg is the
   current leg; relay its open question or wait. Never start a second worker for a leg with an active dispatch.
   Unclear → ask the user.
4. No active dispatch → the state table.

## Entry check (fresh start only)

- Archived (`openspec/changes/archive/<change>` when the name is date-prefixed, else
  `openspec/changes/archive/*-<change>`) → state table. Neither active (`openspec list --json`) nor archived → stop and name it.
- Active: `openspec status --change <change> --json`: every required planning artifact done, and every path in its
  `artifactPaths.*.existingOutputPaths` tracked (`git ls-files --error-unmatch <path>`) and clean
  (`git status --porcelain -- openspec/changes/<change>`). Otherwise stop: "finish propose first", naming the
  uncommitted or missing paths. Never propose, explore or grill.

Then `ORCA orchestration run-create --objective "spec-relay <change> <branch> <repo root>" --json`.

## State table (no active dispatch; first matching row wins)

Run `git fetch <remote>` first. A command error or unexpected output (for example `openspec instructions apply`
blocked) → show it and ask.

| State | Action |
|---|---|
| uncommitted changes under `openspec/` or in files the change touches | stop, show `git status --short`, ask |
| behind or diverged from the push target | stop, show it, ask |
| active, `openspec instructions apply --change <change> --json` `progress.remaining` > 0 | apply leg |
| active, all tasks done, ahead of the push target | push gate 1 if the apply worker reported ready, else apply leg |
| active, all tasks done, not ahead | CI of the pushed SHA, then archive leg |
| archived, ahead of the push target | push gate 2 if the archive worker reported ready, else archive leg |
| archived, not ahead | report "done" and stop |

- **Push target**: the branch's upstream; else `<remote>/<branch>` when the repo has one remote; else ask the user
  (at push gate 1 at the latest). A target branch that does not exist yet: every commit not on the remote is ahead
  (`git rev-list --count HEAD --not --remotes=<remote>`).
- **Ahead / behind**: `git rev-list --left-right --count <target>...HEAD`.
- **Reported ready**: the leg's latest `worker_done` is `succeeded`, names the current HEAD SHA, shows each Verify's
  output (on a resumed archive, the user's quoted go-on in place of missing strict validate output), and (reviews
  on) review-slices `status` saying the next step is the user's go-ahead to push. Any other report, or none → that
  leg, which re-checks and reports for this SHA.

## Starting a worker

Before each start, confirm from Orca that the agent will not run with full access; unsure → ask the user. Read the
leg's brief (`briefs/apply.md` or `briefs/archive.md` in this skill's folder), fill its placeholders in your message,
and pipe it on stdin; write no brief file:

```
ORCA orchestration worker-start --run <run> --spec-file - --task-title "<leg> <change>" --worktree current \
  --agent claude --model claude-opus-5-5 --effort medium --keep-open --json        # apply
ORCA orchestration worker-start --run <run> --spec-file - --task-title "<leg> <change>" --worktree current \
  --agent codex --model gpt-6.1-terra --effort medium --keep-open --json           # archive
```

Archive gets a new worker, never the apply worker. Then end your turn; Orca wakes you.

## Relaying

- **Question** (a worker's `ask`): show it verbatim (see Rules). When the user answers, send their exact words:
  `ORCA orchestration reply --id <message id> --body-file -` with the answer on stdin. If the reply fails because the
  question has closed (a Codex worker's ask closes when its turn ends), send the same text:
  `ORCA orchestration send --to dispatch:<id> --subject "answer" --body-file -`.
- **worker_done**: show the user its outcome and the worker's report as given, then follow the state table.
  `failed`, or problems listed in a `succeeded` report, go to the user as they are.
- **Escalation or silence** right after a question is often the worker waiting for the answer: the answer wakes it.

## Push gates

1. Show the user: the push target, the HEAD SHA, the commits to push (`git log --oneline <target>..HEAD`, or
   `git log --oneline HEAD --not --remotes=<remote>` for a new branch), and the worker's report (Verify output;
   review-slices `status` lines with its door line, reviews on). Ask for the go-ahead to push that SHA.
2. On the go-ahead, check `git rev-parse HEAD` is still that SHA; if not, the readiness is gone: back to the state
   table.
3. `git push --no-follow-tags <remote> <sha>:refs/heads/<branch>`. A failed push, or one the review-slices guard
   refuses: show it to the user and send it to the worker to fix; the retry needs a new go-ahead.

Gate 1 pushes the proposal and apply work; gate 2 the archive. Report "done" only after the gate 2 push succeeded.

## CI after push 1

Wait for every check the remote reports for the pushed SHA, on the push target's own repository. For GitHub (owner
and repo from the remote's URL): `gh api --paginate repos/<owner>/<repo>/commits/<sha>/check-runs` and
`gh api repos/<owner>/<repo>/commits/<sha>/status` (its `total_count`; `pending` with 0 statuses is no status).

- pending → wait; all green → archive leg;
- red or unreadable → show the user and stop; start no archive worker;
- no check reported at all → ask the user whether to go on to archive. Never decide that the repo has no CI.
