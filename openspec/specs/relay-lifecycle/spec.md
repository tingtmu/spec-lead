# relay-lifecycle Specification

## Purpose

Defines how the spec-relay skill carries one OpenSpec change from a committed proposal through apply and archive:
the user's own session applies it, a script hands it to an archive worker after green CI, and every decision is the
user's.

## Requirements

### Requirement: Starts only from a committed proposal
spec-relay SHALL be started as `/spec-relay <change> [no-review]`. On a fresh start (no relay Run for the change) it
SHALL carry the change only when every planning artifact the change's schema requires is done, tracked and
committed; otherwise it SHALL stop and tell the user to finish propose first. It SHALL never propose, explore or
grill.

#### Scenario: Proposal not committed
- **WHEN** the user runs `/spec-relay add-export` and `openspec/changes/add-export/` has uncommitted edits
- **THEN** the coordinator stops, names the uncommitted paths, and starts no worker

#### Scenario: Planning incomplete
- **WHEN** `openspec status --change add-export` shows the tasks artifact not done
- **THEN** the coordinator stops and tells the user to finish propose first

#### Scenario: Unknown change
- **WHEN** the named change does not exist and no archived change of that name exists
- **THEN** the coordinator stops and names the change it could not find

### Requirement: State read from the repo and Orca only
The coordinator SHALL find its Orca Run for the change and branch first; a worker that has not exited SHALL own the
state. Otherwise it SHALL derive the leg from the repo (openspec status and task progress, git, review-slices
`status`). It SHALL keep no tracker, and SHALL ask the user when the Run, a worker's liveness or the state is
ambiguous.

#### Scenario: Resume after clear
- **WHEN** the user runs `/clear` during apply and then `/spec-relay add-export`
- **THEN** the coordinator finds the existing Run and apply worker in Orca, reads any pending worker question without
  consuming it, and continues the apply leg without starting a second apply worker

#### Scenario: Restart mid-archive
- **WHEN** the change folder has moved to the archive but the archive worker has not exited
- **THEN** the coordinator waits for that worker and neither reports done nor opens push gate 2

#### Scenario: Archived and pushed
- **WHEN** the change is archived and the branch is not ahead of its upstream
- **THEN** the coordinator reports the change as done and starts nothing

### Requirement: Coordinator decides and records nothing
The coordinator SHALL make no decision a worker or review raises. It SHALL add no file to the repo and make no
commit: no question sheet, decision log, tracker, brief file or gate packet. It MAY read the repo; its only change
SHALL be a push on the user's go-ahead.

#### Scenario: No records after a full change
- **WHEN** a change has gone through apply and archive with spec-relay
- **THEN** no file was added by the coordinator, and every commit after the proposal was made by a worker

#### Scenario: Worker asks for a recommendation
- **WHEN** a worker's question asks the coordinator which option it prefers
- **THEN** the coordinator offers no pick and passes the question to the user unchanged

### Requirement: Worker questions passed through verbatim
A worker SHALL ask its question in full in its Orca message. The coordinator SHALL show the user that text
unchanged, naming only the leg it came from, and SHALL send the user's answer back to the worker unchanged, as a
reply to the question or, when the question has closed, as a message to the worker's dispatch.

#### Scenario: Question during apply
- **WHEN** the apply worker asks "Task 2.1 conflicts with design.md: keep A or B?" with options A and B
- **THEN** the user sees that exact text and options, and the worker receives the user's reply word for word

#### Scenario: Codex worker
- **WHEN** a Codex worker's question has closed because its turn ended
- **THEN** the coordinator delivers the user's answer unchanged as a message to that worker's dispatch

### Requirement: Workers review their own work
Unless `no-review` is given, each worker SHALL review its own work with review-slices before reporting done, and
SHALL settle review findings as review-slices says, asking the user through the coordinator where review-slices
requires the user. The coordinator SHALL run no review and judge no review finding.

#### Scenario: Review finding disputed
- **WHEN** the apply worker rejects a review finding
- **THEN** the dispute is settled by review-slices' own rounds inside the worker, and the coordinator takes no part

#### Scenario: Critical review
- **WHEN** review-slices computes Critical for the apply work
- **THEN** the worker's question for the user's go-ahead reaches the user through the coordinator unchanged

### Requirement: no-review only without review-slices
`no-review` SHALL be accepted only in a repo without a review-slices block in REVIEW.md. In a repo with one, the
coordinator SHALL refuse `no-review` and stop. In a repo without one and without `no-review`, it SHALL stop and ask
whether the user meant `no-review`, never skipping reviews silently.

#### Scenario: Repo without review-slices, word missing
- **WHEN** the user runs `/spec-relay add-export` in a repo with no review-slices REVIEW.md
- **THEN** the coordinator stops and asks whether the user meant `/spec-relay add-export no-review`

#### Scenario: no-review in a review-slices repo
- **WHEN** the user runs `/spec-relay add-export no-review` in a repo whose REVIEW.md has a review-slices block
- **THEN** the coordinator refuses, says reviews run in this repo, and starts no worker

### Requirement: Two push gates pushed by the coordinator
Every change SHALL have two push gates: one for the proposal and apply work, one for the archive. At each, the
coordinator SHALL show the target, the commit SHA and what the worker reported, ask for the go-ahead for pushing that
SHA, and push only that SHA on it, never with tags and never forced.

#### Scenario: Go-ahead for the first push only
- **WHEN** the user gave the go-ahead at the first push gate and the archive commit is ready
- **THEN** the coordinator asks again before the second push

#### Scenario: HEAD moved after the go-ahead
- **WHEN** a new commit lands after the user gave the go-ahead for SHA `abc123`
- **THEN** the coordinator does not push and asks for a go-ahead for the new SHA

#### Scenario: Suite passed, no go-ahead
- **WHEN** the worker reports a passed review and suite and the user has not answered the push gate
- **THEN** nothing is pushed

### Requirement: Archive only after green CI
After the first push the coordinator SHALL wait for every check the remote reports for the pushed SHA. The archive
leg SHALL start only when all are green. A red or unreadable check SHALL be shown to the user. When the remote reports
no check at all, the coordinator SHALL ask the user whether to go on.

#### Scenario: Red check
- **WHEN** a remote check of the first push fails
- **THEN** the coordinator shows the failing check to the user and starts no archive worker

#### Scenario: No checks reported
- **WHEN** the remote reports no check for the pushed SHA
- **THEN** the coordinator asks the user whether to start the archive leg, and does not decide on its own

### Requirement: Pause the leg for a worker question
After asking, the worker SHALL end its turn and pause the leg, including review, until the coordinator relays the user's answer. Automatic Orca notices and timeouts SHALL leave the question unanswered. On resume the coordinator SHALL handle unanswered questions before advancing the leg.

#### Scenario: Orca suggests deciding before the user answers
- **WHEN** the apply worker asks a question and Orca suggests it decide for itself while the coordinator waits for the user
- **THEN** the worker waits and starts no further review until the coordinator relays the user's answer

### Requirement: Archive syncs delta specs
The archive worker SHALL accept openspec-archive-change's prompt to sync delta specs, and archive. It SHALL ask the
user instead when a capability is sync-blocked, the archive folder already exists, tasks are incomplete,
`openspec validate <change> --strict` fails, or openspec-archive-change itself stops or asks at any other point.

#### Scenario: Clean sync
- **WHEN** the archive skill offers "Sync now (recommended)" and none of the four cases applies
- **THEN** the worker syncs and archives without asking

#### Scenario: Sync-blocked capability
- **WHEN** the archive skill reports a capability as sync-blocked
- **THEN** the worker asks the user, through the coordinator, whether to archive without syncing or cancel

### Requirement: Workers per leg
The apply leg SHALL run on Claude Opus 5.5 at medium effort and the archive leg on Codex gpt-6.1-terra at medium
effort, each a separate Orca worker kept open for review findings and questions.

#### Scenario: Archive after apply
- **WHEN** the first push's checks are green
- **THEN** the coordinator starts a new Codex worker for archive rather than reusing the apply worker

### Requirement: Relay preflight
Before its first leg in a session, spec-relay SHALL check that the OpenSpec CLI with the openspec-apply-change and
openspec-archive-change skills and Orca orchestration are present, and review-slices too unless `no-review` is
given, and stop naming each missing one with its source. It SHALL reference them, never copy them.

#### Scenario: Orca missing
- **WHEN** the Orca executable cannot be resolved
- **THEN** the coordinator stops, names Orca and its source, and starts no worker
