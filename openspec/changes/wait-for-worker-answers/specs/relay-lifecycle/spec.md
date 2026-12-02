## ADDED Requirements

### Requirement: Pause the leg for a worker question

After asking, the worker SHALL end its turn and pause the leg, including review, until the coordinator relays the user's answer. Automatic Orca notices and timeouts SHALL leave the question unanswered. On resume the coordinator SHALL handle unanswered questions before advancing the leg.

#### Scenario: Orca suggests deciding before the user answers

- **WHEN** the apply worker asks a question and Orca suggests it decide for itself while the coordinator waits for the user
- **THEN** the worker waits and starts no further review until the coordinator relays the user's answer
