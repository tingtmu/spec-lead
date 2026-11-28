# decision-records Specification

## Purpose

Defines the written records a coordinator keeps in a project, so the user can see every decision, its options and
its reason, and a fresh coordinator can resume.

## Requirements

### Requirement: Project folder
Spec lead SHALL keep a project's records in a `.spec-lead/` folder at the repo root: a workflow decision log, and
per change a change decision log, a tracker, question sheets, briefs and gate packets.

#### Scenario: First change in a repo
- **WHEN** the coordinator starts the first change in a repo without `.spec-lead/`
- **THEN** it creates the folder with an empty workflow decision log and the change's subfolder

### Requirement: Records are tracked but trivial
The project folder SHALL be tracked in git and named by an explicit `trivial:` glob in REVIEW.md. Raw worker
transcripts SHALL NOT be tracked. Workers SHALL NOT stage the folder; the coordinator commits it.

#### Scenario: Tracker commit after a push gate
- **WHEN** the coordinator commits only `.spec-lead/` files after the suite passed
- **THEN** review-slices needs no review trailer for that commit and the pass stamp still holds

### Requirement: A question sheet for every decision with options
Every decision that had options SHALL get a question sheet, whether a worker or the coordinator raised it. It SHALL
hold the context, each option with its trade-offs, the raiser's pick, and the answer.

#### Scenario: Worker question
- **WHEN** a worker meets a fork it may not decide
- **THEN** it writes the question sheet's upper half, sends the coordinator a short message naming the sheet, and
  waits; the coordinator writes the answer in the same sheet and replies

#### Scenario: Coordinator's own fork
- **WHEN** the coordinator chooses between options no worker raised
- **THEN** it writes a question sheet for that decision too

### Requirement: The answer records source, reason and undo
A question sheet's answer SHALL state the chosen option, a quoted source or the originated mark, why the other
options lost, and what to revert to undo it.

#### Scenario: Reviewing a coordinator's decision
- **WHEN** the user opens a decided question sheet
- **THEN** they see every option offered and the coordinator's reason for its choice in that one file

### Requirement: Decision logs are append-only
Change decisions (`D-<n>`, one log per change) and workflow decisions (`W-<n>`, one log per project) SHALL be
append-only, numbered 1..n, with an index whose status is the only mutable part. An entry with options SHALL link
its question sheet.

#### Scenario: Reversal
- **WHEN** a decision is reversed
- **THEN** a new entry supersedes it and the old entry's index status reads `superseded by <id>`

#### Scenario: Log checked
- **WHEN** the coordinator runs the decision-log checker before ending a session
- **THEN** it reports any gap in numbering, index mismatch, bad status, or entry missing its source or undo note

### Requirement: Tracker
Each change SHALL have a tracker: a state block rewritten after every event (leg, workers, auto level, predicted
and computed review level, open sheets, next action) and a timeline appended one line per event.

#### Scenario: Event recorded
- **WHEN** a worker reports or a gate passes
- **THEN** the tracker's state block is rewritten and one timeline line is appended

### Requirement: Gate packets show only what needs the user
A design gate packet SHALL show the predicted review level and why, the scope, originated decisions, rejected review
findings, risks for apply, and 1-4 questions. A push gate packet SHALL add, to what review-slices asks, the
originated decisions since the last gate and the proposed workflow decisions.

#### Scenario: Derived decisions stay in the log
- **WHEN** a leg produced only derived decisions
- **THEN** the gate packet lists none of them and points to the decision log
