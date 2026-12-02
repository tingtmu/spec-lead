## Why

Orca can tell a worker to decide for itself while the coordinator is waiting for the user. A worker can then advance the leg before the answer arrives.

## What Changes

- Pause the leg after a worker asks a question until the authorized answer arrives.
- On resume, handle unanswered worker questions before advancing the leg.

## Capabilities

### Modified Capabilities

- `relay-lifecycle` requires a worker to wait for the user's answer.
- `coordinator-autonomy` requires a worker to wait for the answer in its question sheet.

## Impact

Worker briefs and coordinator instructions for both skills.
