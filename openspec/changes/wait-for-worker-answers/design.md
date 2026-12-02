## Context

Orca can deliver an automatic status on the same thread as the answer. Ending the coordinator's turn to wait for the user can trigger that status.

## Decisions

Put the wait in each worker brief and the resume rule in each coordinator's instructions. Relay waits for the user's answer via the existing Orca reply or dispatch follow-up. Spec lead waits for the answer in the existing question sheet. An automatic status or timeout leaves the leg waiting, including its review.
