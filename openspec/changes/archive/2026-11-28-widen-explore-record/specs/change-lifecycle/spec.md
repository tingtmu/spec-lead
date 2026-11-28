# Spec Delta

## MODIFIED Requirements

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
