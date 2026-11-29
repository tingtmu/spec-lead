# Spec Delta

## Purpose

Defines how the spec-relay skill carries one OpenSpec change from a committed proposal through apply and archive,
with a coordinator that decides and records nothing and leaves every decision to the user.

## ADDED Requirements

### Requirement: Starts only from a committed proposal
spec-relay SHALL be started as `/spec-relay <change> [no-review]`. It SHALL carry the change only when every planning
artifact the change's schema requires is done and committed. Otherwise it SHALL stop and tell the user to finish
propose first, writing nothing. It SHALL never propose, explore or grill.

#### Scenario: Proposal not committed
- **WHEN** the user runs `/spec-relay add-export` and `openspec/changes/add-export/` has uncommitted edits
- **THEN** the coordinator stops, names the uncommitted paths, and starts no worker

#### Scenario: Planning incomplete
- **WHEN** `openspec status --change add-export` shows tasks not done
- **THEN** the coordinator stops and tells the user to finish propose first

#### Scenario: Unknown change
- **WHEN** the named change does not exist and no archived change of that name exists
- **THEN** the coordinator stops and names the change it could not find

### Requirement: State read from the repo and Orca only
The coordinator SHALL derive the leg from the repo (openspec status, tasks.md, git, review-slices `status`) and the
workers from the Orca Run whose objective is the change name. It SHALL keep no tracker. A fresh coordinator SHALL
resume at the same point. When the state is ambiguous, it SHALL ask the user where the change stands.

#### Scenario: Resume after clear
- **WHEN** the user runs `/clear` during apply and then `/spec-relay add-export`
- **THEN** the coordinator finds the existing Run and apply worker in Orca, reads any pending worker question, and
  continues the apply leg without starting a second apply worker

#### Scenario: Archived and pushed
- **WHEN** the change is archived and the branch is not ahead of its upstream
- **THEN** the coordinator reports the change as done and starts nothing

### Requirement: Coordinator decides and records nothing
The coordinator SHALL make no decision a worker or review raises and SHALL write no file in the repo: no question
sheet, decision log, tracker, brief file or gate packet. Its only repo action SHALL be a push on the user's go-ahead.

#### Scenario: No records after a full change
- **WHEN** a change has gone through apply and archive with spec-relay
- **THEN** the repo has no `.spec-lead/` folder or other file written by the coordinator, and every commit in the
  change was made by a worker

#### Scenario: Worker asks for a recommendation
- **WHEN** a worker's question asks the coordinator which option it prefers
- **THEN** the coordinator offers no pick and passes the question to the user unchanged

### Requirement: Worker questions passed through verbatim
A worker SHALL ask its question in full in its Orca message. The coordinator SHALL show the user that text
unchanged, naming only the leg it came from, and SHALL send the user's answer back to the worker unchanged.

#### Scenario: Question during apply
- **WHEN** the apply worker asks "Task 2.1 conflicts with design.md: keep A or B?" with options A and B
- **THEN** the user sees that exact text and options, and the worker receives the user's reply word for word

#### Scenario: Codex worker
- **WHEN** a Codex worker's question closes when its turn ends
- **THEN** the coordinator delivers the user's answer as a follow-up message to that worker's dispatch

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
coordinator SHALL show what will be pushed and ask for the go-ahead for that push, and SHALL push only on it, by
branch name, never with tags and never forced.

#### Scenario: Go-ahead for the first push only
- **WHEN** the user gave the go-ahead at the first push gate and the archive commit is ready
- **THEN** the coordinator asks again before the second push

#### Scenario: Suite passed, no go-ahead
- **WHEN** the worker reports a passed review and suite and the user has not answered the push gate
- **THEN** nothing is pushed

### Requirement: Archive only after green CI
After the first push the coordinator SHALL wait for every remote check of the pushed commit. The archive leg SHALL
start only when all are green. A red check SHALL stop the change and be shown to the user. A repo with no CI SHALL go
straight on.

#### Scenario: Red check
- **WHEN** a remote check of the first push fails
- **THEN** the coordinator shows the failing check to the user and starts no archive worker

### Requirement: Archive syncs delta specs
The archive worker SHALL accept openspec-archive-change's prompt to sync delta specs, and archive. It SHALL ask the
user instead when a capability is sync-blocked, the archive folder already exists, tasks are incomplete, or
`openspec validate <change> --strict` fails.

#### Scenario: Clean sync
- **WHEN** the archive skill offers "Sync now (recommended)" and none of the four cases applies
- **THEN** the worker syncs and archives without asking

#### Scenario: Sync-blocked capability
- **WHEN** the archive skill reports a capability as sync-blocked
- **THEN** the worker asks the user, through the coordinator, whether to archive without syncing or cancel

### Requirement: Default workers
The apply leg SHALL run on Claude Opus 5.5 at medium effort and the archive leg on Codex gpt-6.1-terra at medium
effort, each a separate Orca worker kept open for review findings and questions.

#### Scenario: Archive after apply
- **WHEN** the first push's checks are green
- **THEN** the coordinator starts a new Codex worker for archive rather than reusing the apply worker
