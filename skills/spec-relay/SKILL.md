---
name: spec-relay
disable-model-invocation: true
description: "Carry one OpenSpec change whose proposal the user has finished and committed through apply and archive: this session applies it, asking the user directly, pushes on the user's go-ahead, and a script waits for green CI and starts an archive worker in Orca. Use only when the user invokes /spec-relay."
---

# Spec relay

This session carries one OpenSpec change from its committed proposal through apply, then hands the archive to a new
worker. You do the apply leg yourself and ask the user directly; every decision is the user's. A script connects the
legs: it waits for green CI on the pushed SHA and starts the archive worker in this worktree.

```
/spec-relay <change>
```

Words: **leg** (apply or archive, with its review), **worker** (the agent doing a leg: you for apply, a new agent for
archive), **brief** (the task the archive worker starts from), **push gate** (where the user gives or withholds the
go-ahead for one push), **user**, **go-ahead**, **review finding** (review-slices' meanings).

## Rules

- **Ask, never decide** a fork you may not decide yourself: scope, a contradiction between tasks, design and specs, a
  requirement a task breaks, a verify that cannot pass as planned, or anything review-slices says goes to the user.
  Ask in full (context in 2-5 lines, the question, each option with its trade-offs, your pick), then wait for the
  user's answer. If an answer changes the plan, update the change's artifacts as openspec-apply-change says.
- **Push only on the go-ahead for that push** and that SHA; a go-ahead covers one push. Never push tags, never force.
- **Archive only after green CI** on push 1, or the user's go-ahead when the remote reports no check.
- **One writer at a time**: once the archive worker starts, this session's job is done.

## Preflight

Check, and stop naming each missing one with its source:

| Dependency | Source | Check |
|---|---|---|
| OpenSpec CLI, openspec-apply-change, openspec-archive-change | Fission-AI/OpenSpec | `openspec --version` runs; both skills installed |
| Orca CLI | stablyai/orca | resolve the executable as the orca-cli skill says and run its `--version` |
| `gh` (GitHub CI), `python3` (reads Orca's receipt) | cli/cli, python.org | `gh auth status` succeeds; `python3 --version` runs |
| review-slices (only when REVIEW.md has a ```` ```review-slices ```` block) | tingtmu/review-slices | skill installed; `python3 .githooks/review_slices.py --version` runs |

**Reviews** are on when REVIEW.md has a ```` ```review-slices ```` block, off otherwise. A change in a registered
OpenSpec store (not this repo's `openspec/`) is out of scope: say so and stop.

## Entry check

- Active (`openspec list --json`): `openspec status --change <change> --json` shows every required planning artifact
  done, and every path in its `artifactPaths.*.existingOutputPaths` tracked (`git ls-files --error-unmatch <path>`)
  and clean (`git status --porcelain -- openspec/changes/<change>`). Otherwise stop: "finish propose first", naming
  the uncommitted or missing paths. Never propose, explore or grill.
- Archived (`openspec/changes/archive/<change>` when the name is date-prefixed, else exactly one
  `openspec/changes/archive/YYYY-MM-DD-<change>`) → see Resume. Several matches → ask. Neither → stop and name it.

**Push target**: the branch's upstream; else `<remote>/<branch>` when the repo has one remote; else ask the user.
Run `git fetch <remote>`; **pushed** means HEAD is on the target (`git rev-list --left-right --count
<target>...HEAD` is `0 0`). A target branch that does not exist on the remote yet is not pushed; a failed lookup →
show it and ask. Behind or diverged → stop, show it, ask. Pass the same remote and branch to the script.

## Resume

From repo state, first match wins:

1. Active, tasks remain (`openspec instructions apply --change <change> --json`) → apply leg.
2. Active, all tasks done, not pushed → apply leg (it re-checks for this SHA), then push gate 1.
3. Active, pushed → ask the user whether an archive worker or a CI handoff is already running for this change. None → CI handoff for
   HEAD. Running → tell the user to go on in its tab, and stop.
4. Archived, not pushed → ask the same. None → finish the archive leg yourself for the current HEAD as
   `briefs/archive.md`'s already-archived path says (check the archive path, `openspec validate --specs`,
   `openspec list`, the archive commit and, reviews on, review-slices), then push gate 2 as the brief says.
   Running → send the user to its tab.
5. Archived, pushed → report "done".

## Apply leg

Read first: AGENTS.md (or the repo's agent rules), REVIEW.md if present, the repo's glossary if it has one, and the
change's context files as openspec-apply-change lists them. Then, with openspec-apply-change:

- Every open task, in order, ticking each at the source path and line it gives.
- For every task's Verify: run the command and keep the command, exit code and relevant output lines. No "done"
  without shown output. When HEAD already holds all tasks, re-run the Verify steps (and review) for the current HEAD.
- Commit in small logical commits (Conventional Commits), each ending with your attribution line per the repo's rules.
- Reviews on: review your own work with review-slices as its skill says, at the level and load its `status`
  computes, settling every review finding as it says; stop when `status` says the next step is the user's go-ahead.
  Reviews off: the shown Verify output is the evidence.
- Never: edit REVIEW.md or the repo's agent rules; loosen a test to make it pass; write secrets.

## Push gate 1

1. Show the user: the push target, the HEAD SHA, the commits to push (`git log --oneline <target>..HEAD`, or
   `git log --oneline HEAD --not --remotes=<remote>` for a new branch), each Verify's output for that SHA, and
   (reviews on) the review-slices `status` lines with its door line. Ask for the go-ahead to push that SHA.
2. On the go-ahead, check `git rev-parse HEAD` is still that SHA and the worktree is clean; if not, re-run the checks
   for the new SHA and ask again.
3. `git push --no-follow-tags <remote> <sha>:refs/heads/<branch>`. A failed or refused push: show it, fix it if it is
   yours, and ask again before retrying.

## CI handoff

Run, in the background when your agent can (it waits up to 60 minutes), from the repo root:

```
bash <this skill's folder>/scripts/relay-archive.sh <change> <sha> --remote <remote> --branch <branch>
```

It polls the SHA's remote checks every 30 s, and on green starts a Codex archive worker (gpt-6.1-terra, medium; pass
`--agent/--model/--effort` only when the user asks for another) with `briefs/archive.md` filled in. Then:

| Exit | Meaning | You |
|---|---|---|
| 0 | started | tell the user: "archive worker started (`<handle>`); switch to its tab to go on". Your job is done. |
| 1 | a check is red | show the failing checks; on the user's word fix them (apply leg rules), then push gate 1 again |
| 2 | no check reported | ask the user whether to archive without CI; on yes, rerun with `--no-ci-ok` |
| 3 | still pending at 60 min | tell the user; rerun on their word |
| 4 | error (bad arguments, unreadable CI, another handoff running, HEAD moved, dirty worktree, launch not confirmed) | show the message and ask; after an unconfirmed launch, rerun only once the user has checked Orca for a started worker |
