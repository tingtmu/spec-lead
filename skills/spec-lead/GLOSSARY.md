# Spec lead

The vocabulary for carrying one OpenSpec change through its lifecycle with a coordinator agent, while the user
keeps the decisions that are theirs. Where review-slices already has a word for the same thing, spec lead uses it
with that skill's meaning (user, go-ahead, one-way door, review level, review load, review finding, escalation) and
does not redefine it here. One exception is stated: this glossary reuses review-slices' _Avoid_ word "gate", as
that skill allows when stated.

## People and agents

**User**:
review-slices' user: the one person the lifecycle serves. In spec lead, also the only source of a change's intent,
the only one who starts explore or grilling, and the one who holds every decision a **stop trigger** names.
_Avoid_: owner, human, operator

**Coordinator**:
The agent session that carries a change through its **legs**: it writes **briefs**, starts **workers**, answers
**question sheets** within its **auto level**, and stops at **gates**. It never writes the change's work itself.
_Avoid_: orchestrator, lead, manager, supervisor

**Worker**:
An agent started for one **leg** with a **brief**, and the only writer of that leg's work.
_Avoid_: executor, subagent (unless it is one)

**Brief**:
The task description the **coordinator** gives a **worker** for one **leg**.
_Avoid_: prompt, spec (an OpenSpec word), ticket

## Lifecycle

**Lifecycle**:
The path one OpenSpec change takes through its **legs**, with review-slices' review in each leg and the **user's**
**gates** between them. Explore and grilling, when the **user** wants them, come before it and always stay with the
**user**.
_Avoid_: pipeline, workflow (an OpenSpec word), factory

**Leg**:
One OpenSpec step of the **lifecycle**, propose, apply or archive, together with its review.
_Avoid_: stage, phase, step

**Explore record**:
The **user's** intent for one change, kept at `.spec-lead/<change>/explore.md`: the outcome of the **user's** explore
or grilling session, or the **user's** own words, which the **coordinator** saves verbatim. A change starts only from
an explore record or a proposal.
_Avoid_: intent doc, requirements file

**Gate**:
A planned point in the **lifecycle** where work waits for the **user**. Not a review-slices slice and not its guard.
_Avoid_: checkpoint (see **Checkpoint tag**), approval step

**Design gate**:
The **gate** after the proposal's review and before apply starts.
_Avoid_: proposal gate, plan review

**Push gate**:
The **gate** before each push, where the **user** gives or withholds the go-ahead.
_Avoid_: release gate, ship gate

**Checkpoint tag**:
A local, never-pushed marker of a change's state at a **leg** boundary, so the **user** can send the change back to
it cheaply.
_Avoid_: snapshot, backup, savepoint

## Autonomy

**Auto level**:
How much the **coordinator** may decide on its own for one change: `auto-low`, `auto-medium` or `auto-high`,
always written with the prefix. At `auto-low` it decides nothing and passes every decision to the **user**; at
`auto-medium` it makes **derived decisions**; at `auto-high` it also makes **originated decisions** behind a
two-way door, telling the **user** of each one as it is made.
_Avoid_: autonomy tier, mode, bare "low/medium/high" (those are model effort)

**Predicted review level**:
A review level guessed from the paths a change is expected to touch, before its work exists. It sets only propose
effort and whether `auto-high` gets a **design gate**; the review itself always follows the level review-slices
computes. The **user** may raise it, never lower it.
_Avoid_: class, difficulty, triage (the pilot's ordinary / difficult / ambiguous)

**Stop trigger**:
A fixed condition under which the **coordinator** stops and asks the **user**, whatever the **auto level**: a
one-way door ahead, a change of scope, a contradiction of a user's decision, or a Critical or escalated review.
_Avoid_: escalation (a review-slices word), alarm, red flag

**Derived decision**:
A decision whose answer can be quoted from an earlier **user** decision, a spec requirement or the change's
design.
_Avoid_: obvious call, implied decision, inference

**Originated decision**:
A decision with no source to quote: new intent or a new trade-off.
_Avoid_: judgement call, guess, assumption

## Rules

**Soul**:
Spec lead's cross-repo values and rules, shipped with the skill and changed only in the spec lead repo. Made of
**invariants** and **defaults**; every **coordinator** starts from it.
_Avoid_: global rules, core, charter, base config

**Invariant**:
A **soul** rule no project may loosen, such as the **user's** go-ahead before every push. A **workflow decision**
may only make it stricter.
_Avoid_: hard rule, constraint, guardrail

**Default**:
A **soul** rule a project may replace with a **workflow decision**, such as the model for a **leg**.
_Avoid_: preference, setting, fallback

## Records

**Question sheet**:
The written record of one decision that had options: who raised it, the options and their trade-offs, the raiser's
pick, and the answer with its quoted source or its **originated** mark.
_Avoid_: questionnaire, clarify file, ticket

**Decision log**:
The append-only list of decisions, each pointing to its **question sheet** when it had options.
_Avoid_: ledger, history, changelog

**Change decision**:
A decision that matters only to one change; its **decision log** lives with the project. Cited `D-<n>`.
_Avoid_: local decision, task decision

**Workflow decision**:
A decision about how the method runs in one project, valid for all of that project's changes; its **decision log**
lives with the project. It may replace a **default** or tighten an **invariant**, never loosen one. The
**coordinator** proposes it; only the **user** makes it. Cited `W-<n>`.
_Avoid_: global decision, policy, project rule

**Tracker**:
One change's current state (**leg**, **workers**, next action) plus a timeline of its events: enough for a fresh
**coordinator** to resume.
_Avoid_: ledger, log, status file
