## ADDED Requirements

### Requirement: The user's session carries the apply leg
The user SHALL start spec-relay as `/spec-relay <change>` in their own agent session. That session SHALL carry the
apply leg itself: it SHALL apply the change with openspec-apply-change, ask the user its questions directly in the
session, and hold push gate 1. spec-relay SHALL start no coordinator and use no Orca Run, task, ask or reply to
connect the legs; reviewers that review-slices starts are not affected.

#### Scenario: Question during apply
- **WHEN** task 2.1 conflicts with design.md during apply
- **THEN** the session asks the user in the session itself, with the options and trade-offs, and waits for the
  answer before going on

#### Scenario: No coordinator
- **WHEN** a change goes through apply and archive with spec-relay
- **THEN** no Orca Run or task was created to connect the legs, and the only writers were the user's session and one
  archive worker

### Requirement: Resume from the repo
A new `/spec-relay <change>` SHALL pick up from repo state: tasks remain → apply leg; tasks done, HEAD not pushed →
push gate 1; pushed, not archived → CI handoff; archived, not pushed → push gate 2; archived and pushed → done. Before
a CI handoff or push gate 2 it SHALL ask the user whether an archive worker is already running. A behind, diverged or
ambiguous push target SHALL stop it to ask the user.

#### Scenario: Session closed while CI ran
- **WHEN** the user pushed at gate 1, closed the session, and runs `/spec-relay add-export` in a new one
- **THEN** the session asks whether an archive worker is already running and, when none is, runs the CI handoff for
  the pushed SHA instead of applying again

#### Scenario: Archive worker closed before gate 2
- **WHEN** the change is archived and committed but not pushed, and the user says no archive worker is running
- **THEN** the session re-runs the archive brief's checks for the current HEAD and holds push gate 2

### Requirement: Review mode from REVIEW.md
spec-relay SHALL take no `no-review` argument. When REVIEW.md has a review-slices block, both legs SHALL run
review-slices; when it has none, both legs SHALL skip it and the shown Verify output is the evidence.

#### Scenario: Repo without review-slices
- **WHEN** the user runs `/spec-relay add-export` in a repo with no review-slices block
- **THEN** the apply leg runs without review-slices, and the archive worker's brief says reviews are off

### Requirement: Two push gates, each held by its leg
Every change SHALL have two push gates: gate 1 for the proposal and apply work, held by the user's session, and
gate 2 for the archive, held by the archive worker. At each, the agent SHALL show the push target, HEAD SHA, commits
and that SHA's Verify (and review) output, and push only that SHA, never with tags or forced, on the go-ahead for it.
A go-ahead SHALL cover one push.

#### Scenario: HEAD moved after the go-ahead
- **WHEN** a new commit lands after the user gave the go-ahead for SHA `abc123`
- **THEN** the agent does not push, re-runs the checks for the new SHA and asks for a new go-ahead

#### Scenario: Archive ready, no go-ahead
- **WHEN** the archive worker has committed the archive and the user has not answered push gate 2
- **THEN** nothing is pushed

### Requirement: CI handoff by script
After push 1, the user's session SHALL run the relay-archive script for the pushed SHA. The script SHALL poll that
SHA's remote checks every 30 seconds for up to 60 minutes, and start one archive worker in the same worktree only
when all are green (or the user approved going on without checks) and HEAD is still that SHA in a clean worktree.
Each outcome SHALL have its own exit code. After a launch the session SHALL send the user to the worker's tab.

#### Scenario: Red check
- **WHEN** a remote check of push 1 fails
- **THEN** the script starts no archive worker, the session shows the failing check and, on the user's word, fixes
  it and returns to push gate 1

#### Scenario: No checks reported
- **WHEN** the remote still reports no check for the pushed SHA after a short grace period
- **THEN** the session asks the user whether to start the archive leg, and the script launches it only when told to

#### Scenario: Unreadable CI or failed launch
- **WHEN** the checks cannot be read, or Orca does not confirm the launch and the delivered brief
- **THEN** the script exits with its own code, the session shows the error, and no handoff is reported

#### Scenario: HEAD moved during CI
- **WHEN** HEAD is no longer the pushed SHA, or the worktree is dirty, when checks turn green
- **THEN** the script launches nothing and exits with its own code

#### Scenario: Timeout
- **WHEN** checks are still pending after 60 minutes
- **THEN** the script exits with its timeout code, launches nothing, and the session tells the user it can be rerun

## MODIFIED Requirements

### Requirement: Starts only from a committed proposal
spec-relay SHALL be started as `/spec-relay <change>`. When the change is active it SHALL carry it only when every
planning artifact the change's schema requires is done, tracked and committed; otherwise it SHALL stop and tell the
user to finish propose first. It SHALL never propose, explore or grill.

#### Scenario: Proposal not committed
- **WHEN** the user runs `/spec-relay add-export` and `openspec/changes/add-export/` has uncommitted edits
- **THEN** the session stops, names the uncommitted paths, and applies nothing

#### Scenario: Planning incomplete
- **WHEN** `openspec status --change add-export` shows the tasks artifact not done
- **THEN** the session stops and tells the user to finish propose first

#### Scenario: Unknown change
- **WHEN** the named change does not exist and no archived change of that name exists
- **THEN** the session stops and names the change it could not find

### Requirement: Workers review their own work
With reviews on, each leg SHALL review its own work with review-slices before its push gate, and SHALL settle
review findings as review-slices says, asking the user directly where review-slices requires the user.

#### Scenario: Review finding disputed
- **WHEN** the apply leg rejects a review finding
- **THEN** the dispute is settled by review-slices' own rounds inside that leg

#### Scenario: Critical review
- **WHEN** review-slices computes Critical for the apply work
- **THEN** the session asks the user for the go-ahead review-slices requires before push gate 1

### Requirement: Pause the leg for a worker question
After asking the user a question, a worker SHALL pause the leg, including review, until the user answers. Automatic
Orca notices and timeouts SHALL leave the question unanswered.

#### Scenario: Orca suggests deciding before the user answers
- **WHEN** the archive worker asks a question and Orca suggests it decide for itself
- **THEN** the worker waits and starts no further review until the user answers in its tab

### Requirement: Archive syncs delta specs
The archive worker SHALL accept openspec-archive-change's prompt to sync delta specs, and archive. It SHALL ask the
user instead when a capability is sync-blocked, the archive folder already exists, tasks are incomplete,
`openspec validate <change> --strict` fails, or openspec-archive-change itself stops or asks at any other point.

#### Scenario: Clean sync
- **WHEN** the archive skill offers "Sync now (recommended)" and none of the four cases applies
- **THEN** the worker syncs and archives without asking

#### Scenario: Sync-blocked capability
- **WHEN** the archive skill reports a capability as sync-blocked
- **THEN** the worker asks the user in its tab whether to archive without syncing or cancel

### Requirement: Workers per leg
The apply leg SHALL run in the user's own session, on whatever agent the user chose. The archive leg SHALL run in a
new worker that the script starts, on Codex gpt-6.2-sol at medium effort unless the script is told another agent,
model or effort.

#### Scenario: Archive after apply
- **WHEN** the first push's checks are green
- **THEN** the script starts a new Codex worker for archive rather than reusing the user's session

### Requirement: Relay preflight
Before applying, spec-relay SHALL check that the OpenSpec CLI with the openspec-apply-change and
openspec-archive-change skills, the Orca CLI and `gh` are present, and review-slices too when REVIEW.md has a
review-slices block, and stop naming each missing one with its source. It SHALL reference them, never copy them.

#### Scenario: Orca missing
- **WHEN** the Orca executable cannot be resolved
- **THEN** the session stops, names Orca and its source, and applies nothing

## REMOVED Requirements

### Requirement: State read from the repo and Orca only
**Reason**: No coordinator or Orca Run remains; resume reads the repo alone.
**Migration**: See "Resume from the repo".

### Requirement: Coordinator decides and records nothing
**Reason**: There is no coordinator; the user's session is the apply leg's worker.
**Migration**: None; the user decides in the session directly.

### Requirement: Worker questions passed through verbatim
**Reason**: Workers ask the user directly; nothing is relayed.
**Migration**: See "The user's session carries the apply leg" and "Pause the leg for a worker question".

### Requirement: no-review only without review-slices
**Reason**: The `no-review` argument is dropped.
**Migration**: See "Review mode from REVIEW.md".

### Requirement: Two push gates pushed by the coordinator
**Reason**: Each leg now holds its own push gate.
**Migration**: See "Two push gates, each held by its leg".

### Requirement: Archive only after green CI
**Reason**: Replaced by the script-based handoff, which keeps the green-CI rule.
**Migration**: See "CI handoff by script".
