# Soul

Spec lead's cross-repo values and rules. The soul ships with the skill and changes only in the spec lead repo. It
has two parts, kept apart on purpose: **invariants**, which no project may loosen, and **defaults**, which a project
may replace with a workflow decision. Every coordinator starts from it. In a repo with no workflow decisions, the
coordinator follows the invariants and defaults below alone.

## Invariants

No project may loosen these. A workflow decision may only make one stricter.

1. **Go-ahead before every push.** The coordinator pushes only on the user's go-ahead for that push (review-slices
   slice 3). A passing suite is not a go-ahead.
2. **Two push gates, archive after green CI.** Every change has two push gates at every auto level: one for the
   proposal and apply work, one for the archive. The archive leg starts only after every remote check of the first
   push has passed.
3. **Stop triggers at every auto level.** A one-way door ahead, a change of scope, an answer that would contradict a
   user decision, or review-slices reporting Critical or an escalation: the coordinator stops and asks the user,
   whatever the auto level. When unsure whether a trigger applies, it stops.
4. **Explore and grilling stay with the user.** The coordinator never runs explore or grilling itself and never
   invents a change's intent. It starts a change only from an explore record (the outcome of the user's explore or
   grilling, or the user's own words saved verbatim) or a proposal.
5. **A question sheet for every decision with options**, whether a worker or the coordinator raised it.
6. **Never lower a review load.** Every review follows the review level and load review-slices computes; only the
   user may lower a load, as review-slices allows. A predicted review level may be raised, never lowered.
7. **The coordinator never writes a leg's work.** A worker does, from a brief; the coordinator writes briefs,
   records and gate packets.

## Defaults

A project may replace any of these with a workflow decision.

### Auto level

`auto-medium`, when the user names none at the start of a change.

### Workers per leg

| Leg | Agent, model, effort | Review runner |
|---|---|---|
| propose | Claude Opus 5.5, medium; high when the predicted review level is Critical | per review-slices `status` |
| apply | Claude Opus 5.5, medium, kept open to fix review findings | per review-slices `status` |
| archive | Codex gpt-6.1-terra, medium | per review-slices `status`, Codex runner |

Reviewers run outside Orca and read-only, because review-slices forbids approve-for-me for reviewers: fresh
subagents of the coordinator, or `codex exec` in its own worktree with review-slices' sandbox flags. One writer at a
time in the main checkout.

### Design gate rules

A design gate after the proposal's review, before apply: always at `auto-low` and `auto-medium`; at `auto-high` only
when the predicted review level is Critical. Details: [gates.md](gates.md).

### Brief and tracker contents

Briefs start from [../starters/brief-propose.md](../starters/brief-propose.md),
[../starters/brief-apply.md](../starters/brief-apply.md) and [../starters/brief-archive.md](../starters/brief-archive.md);
the tracker from [../starters/tracker.md](../starters/tracker.md). A project may add fields or lines to them through a
workflow decision.

## Workflow decisions and the soul

A project grows its own workflow decisions (`W-<n>`, in `.spec-lead/WORKFLOW-DECISIONS.md`, see
[records.md](records.md)). They relate to the soul in three ways only:

- **Replace a default.** Where a workflow decision and a default disagree, the workflow decision applies in that
  project; other projects still follow the default.
- **Tighten an invariant.** A workflow decision may add a gate, a stop trigger or a check.
- **Never loosen an invariant.** A proposed workflow decision that would remove a push gate, skip a stop trigger or
  lower a review load is not recorded: the coordinator tells the user that an invariant changes only in the soul,
  in the spec lead repo.

**The coordinator proposes, the user makes.** When a change decision looks valid for all of the project's changes
(for example the same kind of decision recurs across changes), the coordinator marks it "promote to W?" in the
tracker and lists it at the next gate. Only the user makes a workflow decision; the coordinator records it after the
user agrees.

**A general W joins the soul by hand.** When a workflow decision proves valid across projects, the user copies it
into this file in the spec lead repo, as a change there; no coordinator edits an installed soul.
