# Design

## Context

See proposal.md for why. The only prior art is the gitignored `orchestration/` pilot (one change run end to end in
another repo, 2026-11-27): PLAYBOOK.md, WORKFLOW-DECISIONS.md, `_starters/`, `check_decisions.py`. It proved the
coordinator loop (briefs, Orca workers, review per leg, decision logs, tracker) but mixes in that repo's paths,
tools, incident ids and word choices. The vocabulary is fixed in `GLOSSARY.md`; the specs hold the requirements.
Dependencies are installed skills: openspec (Fission-AI/OpenSpec), review-slices (tingtmu/review-slices), Orca
orchestration and orca-cli (stablyai/orca), grilling (mattpocock/skills).

## Goals / Non-Goals

**Goals:**
- A coordinator in any of the user's repos can carry a change from its current state to the archive push with only
  the gates the auto level and soul require.
- Every coordinator decision can be audited from files: options, choice, source or originated mark, undo.
- Moderate, sufficient design: prose rules first; one small script where a rule is mechanical.

**Non-Goals:**
- A `predict` command in review-slices (v1 matches REVIEW.md globs by reading; revisit only if a wrong prediction
  costs something).
- Per-project overrides beyond workflow decisions; prediction scoring; parallel writers; a dark-factory level.
- Running explore or grilling inside the lifecycle.

## Decisions

### D1. Layout mirrors review-slices
```
skills/spec-lead/
  SKILL.md                 entry: start/resume, auto levels, decision rule, stop triggers, links
  GLOSSARY.md              moved from the repo root; installs with the skill
  references/soul.md       invariants, then defaults (agents, models, effort, review runners)
  references/legs.md       propose / apply / archive with Orca; review-slices hand-offs; CI before archive
  references/gates.md      design gate and push gates; packet contents; checkpoint tags; /clear and resume
  references/records.md    .spec-lead/ layout, question sheet protocol, decision logs, tracker, promotion to W
  starters/                brief-propose.md, brief-apply.md, brief-archive.md, question-sheet.md,
                           decision-entry.md, tracker.md, gate-design.md, gate-push.md
  scripts/check_decisions.py (+ test_check_decisions.py)
README.md                  install, usage, dependencies
```
SKILL.md stays short and routes to references, as review-slices does. Alternative: several skills (coordinator,
worker) — rejected: workers get the question-sheet protocol through their brief, so a second skill adds install
surface for no gain. GLOSSARY.md moves into the skill so coordinators in other repos can read it; AGENTS.md points
to the new path.

### D2. Auto levels defined by decision rights, made checkable
Levels differ by what the coordinator may decide (specs: coordinator-autonomy). The two judgements an LLM would get
wrong are replaced by checks: one-way versus two-way by the fixed stop-trigger list (mostly git and review-slices
facts); derived versus originated by "can it quote a source". Alternative: levels by gate count only — rejected,
it leaves questions between gates undefined (the pilot's D-2 arose mid-apply).

### D3. auto-high notifies instead of capping
An originated decision at `auto-high` is made, the work continues, and the user is notified with the question
sheet's path. Rationale: the risk is late discovery, not volume; a cap needs tuning and does not fix lateness.
Channel: the host's push notification when available, else the tracker and the next gate packet. Alternative: a
cap of N originated decisions per change — rejected as solving the wrong risk.

### D4. Question sheets replace worker messages as the record
One file per decision with options, under `.spec-lead/<change>/questions/Q-<n>-<slug>.md`. The worker writes the
upper half (context, options, pick) while the coordinator waits on Orca; the coordinator writes the answer while
the worker waits; Orca messages only carry "Q-n, see <path>". One file per question means no concurrent edits.
The D entry shrinks to choice, source or originated, undo, and the sheet link. Alternative: one shared
QUESTIONS.md — rejected: concurrent edits and a growing file.

### D5. Records live in `.spec-lead/`, tracked, explicit trivial glob
review-slices' guard (`review_problems`, `carried_stamp`) needs no trailer for commits touching only explicit
trivial paths and keeps the pass stamp over them. The folder sits at the repo root because review-slices takes
the highest matching glob, so a folder under an important glob would turn important. Raw transcripts are
gitignored. Alternatives: an orphan branch or a separate journal repo — rejected as more machinery for one user.

### D6. Rule layers: soul plus per-project workflow decisions
Soul = invariants (no project may loosen) + defaults (a project may replace), shipped with the skill. W entries
are per project in `.spec-lead/WORKFLOW-DECISIONS.md`; D entries per change. The coordinator proposes W entries at
gates, the user makes them; a W that proves general is copied into the soul by hand in this repo. Alternative: W
entries in the skill repo — rejected after the user clarified W is per project.

### D7. Soul defaults (initial values)
| Leg | Agent, model, effort | Review |
|---|---|---|
| propose | Claude Opus 5.5, medium; high when the predicted review level is Critical | per review-slices `status` |
| apply | Claude Opus 5.5, medium, kept open to fix review findings | per review-slices `status` |
| archive | Codex gpt-6.1-terra, medium | per review-slices `status`, Codex runner |

Default auto level `auto-medium`. Reviewers run outside Orca, read-only (fresh subagents, or `codex exec` in its
own worktree with the review-slices sandbox flags), because review-slices forbids approve-for-me for reviewers.
One writer at a time in the main checkout.

### D8. Pilot lessons kept, project details dropped
Kept (generic): answer a Codex worker's ask with a follow-up `send`, not `reply`; at archive never require
`openspec validate --specs --strict` (pre-existing long-requirement warnings) and never tick the suite task (it runs
on the archived tree); verify a claim with one targeted read before deciding; never read a worker's terminal to
steer it. Dropped: the pilot repo's paths, `engine/` and uv, its incident ids, SeqsLab actions, HANDOVER/ROADMAP/
DEBTS files, words chosen only to dodge that repo's glossary.

### D9. Predicted review level, two passes, advisory
Before propose from the explore record and a targeted read; after the proposal's review from tasks.md and the spec
deltas. The coordinator matches paths against REVIEW.md globs itself (review-slices' `*` also matches `/`; the
highest matching glob wins; floor paths such as REVIEW.md are at least Important). Never call `status` to predict:
it hashes the tree and can write the clone's review log.

### D10. Context: disposable coordinator
State lives in the tracker; the coordinator reads only worker_done messages, `status` output and the suite tail. At
each gate it rewrites the tracker and offers `/clear` then `/spec-lead <change>`. `/compact` is not used: its
summary cannot be audited, the tracker can.

### D11. This repo's own process
This bootstrap change is applied by a Claude Opus 5.5 medium worker and archived by a Codex gpt-6.1-terra medium
worker, which also pushes. review-slices is not used in this repo (the user's decision), so no review legs run
here. Commits are authored as `tingtmu` (repo-local git identity, GitHub noreply email); pushes use the remote URL
`https://tingtmu@github.com/tingtmu/spec-lead.git` so gh's credential helper supplies tingtmu's token while the
global gh account stays unchanged.

## Risks / Trade-offs

- [The coordinator claims a weak quote as a source] → the gate packet and sheet show the quote beside the decision;
  the checker rejects entries with no source and no originated mark.
- [Prediction by reading globs is wrong] → it only moves effort and one gate; `status` governs every review and a
  higher computed level stops the lifecycle.
- [Notification channel absent] → the tracker and the next gate packet still carry every originated decision.
- [Dependencies change their CLIs] → spec lead references their documented commands only, and the preflight names
  what is missing; review-slices internals are never called.
- [Prose rules drift from the specs] → each task's verify maps a spec requirement to the text that implements it.

## Migration Plan

New repo, nothing to migrate. Rollback before push: reset to the checkpoint tag. After push: a follow-up change.
Projects that used the pilot keep their `orchestration/` folder; adopting spec lead there is a separate change.

## Open Questions

- The exact host notification mechanism on each agent (Claude Code, Codex) can be settled during apply without
  changing the specs: the requirement is "notify when available, else tracker and gate packet".
