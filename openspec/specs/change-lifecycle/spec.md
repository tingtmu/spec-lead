# change-lifecycle Specification

## Purpose

Defines how a coordinator carries one OpenSpec change through its legs, gates, checkpoints and hand-offs, from the
first leg spec lead may run to the archive push.

## Requirements

### Requirement: Entry point derived from the change's state
The coordinator SHALL start or resume a change at the leg its state shows (OpenSpec status, tasks ticked, the
tracker), never at a leg the user names by hand.

#### Scenario: Proposal written by the user
- **WHEN** the user runs spec lead on a change whose proposal, specs, design and tasks exist and no task is ticked
- **THEN** the coordinator starts at the proposal's review, not at propose

#### Scenario: Apply interrupted
- **WHEN** the user runs spec lead on a change with some tasks ticked and a tracker showing the apply leg
- **THEN** the coordinator resumes the apply leg from the tracker

### Requirement: Explore and grilling stay with the user
The coordinator SHALL NOT run explore or grilling itself, SHALL NOT invent a change's intent, and SHALL NOT start a
change that has neither an explore record nor a proposal. The explore record holds the user's intent, from explore,
grilling or the user's own words. Only for a change with neither, the coordinator SHALL save intent the user states,
verbatim and marked as the user's words, once it is clear enough to propose.

#### Scenario: Nothing to start from
- **WHEN** the user runs spec lead on a change with no explore record, no proposal and no intent stated
- **THEN** the coordinator stops and asks the user to state the intent, or to explore or grill first

#### Scenario: Clear intent stated in the invocation
- **WHEN** the user runs spec lead on a change with no explore record and no proposal, and states in the invocation
  an intent a worker can propose from without inventing requirements
- **THEN** the coordinator writes that text verbatim to the explore record, marked as the user's words with the date,
  and goes on to the propose leg

#### Scenario: Clear intent stated after the coordinator stops
- **WHEN** the coordinator has stopped for missing intent and the user states a clear intent in the conversation
- **THEN** the coordinator re-reads the change's state; if there is still neither an explore record nor a proposal it
  writes that text verbatim to the explore record, marked as the user's words with the date, and goes on to the
  propose leg; otherwise it starts where the state shows

#### Scenario: Intent too unclear to propose
- **WHEN** the stated intent leaves requirements the propose worker would have to invent
- **THEN** the coordinator writes no explore record, stops and suggests explore or grilling, without asking the user
  about the requirements itself

#### Scenario: Intent stated for a change that already has a proposal
- **WHEN** the user states intent for a change that has a proposal but no explore record
- **THEN** the coordinator writes no explore record and starts where the state shows; intent that differs from the
  proposal is a change of scope and the coordinator stops for the user

#### Scenario: New intent with an existing explore record
- **WHEN** the user states intent for a change that already has an explore record
- **THEN** the coordinator does not overwrite the record and stops for the user, as a change of scope

#### Scenario: Propose worker raises a requirement the record does not state
- **WHEN** during the propose leg a worker raises a requirement the explore record does not state or imply
- **THEN** the coordinator passes it to the user as a change of scope at every auto level, and decides only choices
  within the stated intent as its auto level allows

### Requirement: Each leg is run by a worker and reviewed
Each leg (propose, apply, archive) SHALL be done by a worker started from a brief, and reviewed as review-slices
requires at the level its `status` computes. The coordinator SHALL NOT write a leg's work itself.

#### Scenario: Apply leg
- **WHEN** the design gate passes
- **THEN** the coordinator starts an apply worker from the apply brief, and after it reports, runs the review
  review-slices requires for the computed level

### Requirement: Design gate before apply
The coordinator SHALL stop at a design gate after the proposal's review and before apply starts, at `auto-low` and
`auto-medium` always, and at `auto-high` when the predicted review level is Critical.

#### Scenario: auto-high, predicted Simple
- **WHEN** a change runs at `auto-high` with a predicted review level of Simple after the proposal's review
- **THEN** apply starts without a design gate

#### Scenario: auto-medium
- **WHEN** a change runs at `auto-medium` and its proposal review has converged
- **THEN** the coordinator presents the design gate packet and waits for the user before apply

### Requirement: Two push gates at every auto level
The coordinator SHALL ask the user's go-ahead at two push gates: one for the proposal and apply work, one for the
archive. It SHALL push only on the go-ahead for that push.

#### Scenario: No go-ahead
- **WHEN** the suite has passed and the user has not given the go-ahead for this push
- **THEN** the coordinator does not push

### Requirement: Archive waits for green CI
The archive leg SHALL start only after every remote check of the first push has passed. A red check SHALL stop the
lifecycle until it is fixed.

#### Scenario: CI red after the first push
- **WHEN** a remote check of the first push fails
- **THEN** the archive leg does not start and the coordinator reports the failure to the user

### Requirement: Checkpoint tags at leg boundaries
The coordinator SHALL create a local checkpoint tag at each leg boundary and SHALL never push one. Returning a
change to a checkpoint tag SHALL be the user's decision.

#### Scenario: Proposal reviewed
- **WHEN** the proposal's review converges
- **THEN** a local checkpoint tag marks that state and no remote receives it

### Requirement: Coordinator resumes from the tracker
The coordinator SHALL keep enough state in the tracker for a fresh coordinator to resume. At each gate it SHALL
update the tracker and offer the user a clean restart (`/clear`, then spec lead on the change).

#### Scenario: Restart at a gate
- **WHEN** the user clears the session at a gate and runs spec lead on the same change
- **THEN** the new coordinator resumes at the same point from the tracker alone
