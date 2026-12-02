## ADDED Requirements

### Requirement: Pause the leg for a question sheet

After asking, the worker SHALL end its turn and pause the leg, including review, until the coordinator records the answer in the question sheet. Automatic Orca notices and timeouts SHALL leave the question unanswered. On resume the coordinator SHALL handle unanswered questions using the existing auto level and stop triggers before advancing the leg.

#### Scenario: An unanswered question sheet on resume

- **WHEN** the worker receives an automatic notice to decide for itself and the coordinator resumes with the question sheet unanswered
- **THEN** the worker waits and the coordinator obtains or records the authorized answer before the leg advances
