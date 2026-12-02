# coordinator-autonomy Specification

## Purpose

Defines what the coordinator may decide on its own at each auto level, when it must stop for the user, and how the
predicted review level steers effort and gates.

## Requirements

### Requirement: Auto level chosen per change
Each change SHALL run at one auto level, `auto-low`, `auto-medium` or `auto-high`, given when the change starts and
recorded in the tracker. Without one, the soul's default (`auto-medium`) or the project's workflow decision applies.

#### Scenario: No level given
- **WHEN** the user starts a change without naming an auto level and the project has no workflow decision on it
- **THEN** the change runs at `auto-medium` and the tracker records it

#### Scenario: Level changed mid-change
- **WHEN** the auto level is changed after the change started
- **THEN** the change is recorded as a decision with a question sheet

### Requirement: What each auto level may decide
At `auto-low` the coordinator SHALL pass every decision to the user. At `auto-medium` it SHALL make derived
decisions only. At `auto-high` it SHALL also make originated decisions behind a two-way door.

#### Scenario: Uncited fork at auto-medium
- **WHEN** a worker asks a question whose answer the coordinator cannot quote from a source, at `auto-medium`
- **THEN** the coordinator stops and asks the user

#### Scenario: Citable fork at auto-low
- **WHEN** a worker asks a question whose answer is quotable from design.md, at `auto-low`
- **THEN** the coordinator still asks the user, offering the quote as its recommendation

### Requirement: A derived decision quotes its source
A decision SHALL count as derived only when it quotes its source: a user decision (`D-<n>`, `W-<n>`), a spec
requirement, or the change's design. Any other decision SHALL count as originated.

#### Scenario: No quote found
- **WHEN** the coordinator decides a fork and cannot quote a source
- **THEN** the decision is marked originated

### Requirement: Originated decisions are notified at once
At `auto-high`, the coordinator SHALL notify the user of each originated decision when it makes it, pointing to its
question sheet, and SHALL continue the work without waiting.

#### Scenario: Veto after notification
- **WHEN** the user disagrees with a notified originated decision
- **THEN** the coordinator follows the decision's undo note and the user's chosen checkpoint, and redoes the work

### Requirement: Stop triggers apply at every auto level
The coordinator SHALL stop and ask the user, at every auto level, when: a one-way door is next; the scope changes;
an answer would contradict a user decision; or review-slices reports Critical or an escalation. When unsure whether
a trigger applies, it SHALL stop.

#### Scenario: Scope change during apply
- **WHEN** a worker's question can only be answered by adding a capability or editing the proposal's Why or What
- **THEN** the coordinator stops and asks the user, whatever the auto level

#### Scenario: Critical computed
- **WHEN** review-slices `status` computes Critical for the open review unit at `auto-high`
- **THEN** the coordinator stops for the user before continuing

### Requirement: Predicted review level
The coordinator SHALL predict the change's review level from the paths it expects the change to touch, matched
against REVIEW.md, before propose and again after the proposal's review. The user MAY raise it, never lower it.

#### Scenario: Prediction refined after propose
- **WHEN** the proposal's review converges and tasks.md names paths that match a critical glob
- **THEN** the predicted review level becomes Critical and the tracker records the paths and globs behind it

### Requirement: Prediction steers only effort and the design gate
The predicted review level SHALL set only the propose worker's effort and whether `auto-high` has a design gate.
Every review SHALL follow the level review-slices computes, and a computed level above the prediction SHALL stop the
lifecycle.

#### Scenario: Computed above predicted
- **WHEN** the prediction was Simple and review-slices computes Critical during apply
- **THEN** the coordinator stops for the user and reviews at Critical

#### Scenario: Computed below predicted
- **WHEN** the prediction was Critical and review-slices computes Important
- **THEN** the review follows Important and any design gate already held stands

### Requirement: Pause the leg for a question sheet
After asking, the worker SHALL end its turn and pause the leg, including review, until the coordinator records the answer in the question sheet. Automatic Orca notices and timeouts SHALL leave the question unanswered. On resume the coordinator SHALL handle unanswered questions using the existing auto level and stop triggers before advancing the leg.

#### Scenario: An unanswered question sheet on resume
- **WHEN** the worker receives an automatic notice to decide for itself and the coordinator resumes with the question sheet unanswered
- **THEN** the worker waits and the coordinator obtains or records the authorized answer before the leg advances
