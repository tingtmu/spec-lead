# Spec Delta

## MODIFIED Requirements

### Requirement: Explore and grilling stay with the user
The coordinator SHALL NOT run explore or grilling itself, SHALL NOT invent a change's intent, and SHALL NOT start a
change that has neither an explore record nor a proposal. The explore record holds the user's intent, from an explore
or grilling session or stated directly by the user; the coordinator SHALL save a directly stated intent verbatim,
marked as the user's words.

#### Scenario: Nothing to start from
- **WHEN** the user runs spec lead on a change with no explore record, no proposal and no intent stated
- **THEN** the coordinator stops and asks the user to state the intent, or to explore or grill first

#### Scenario: Intent stated in the invocation
- **WHEN** the user runs spec lead on a change with no explore record and no proposal, and states the intent in the
  invocation
- **THEN** the coordinator writes that text verbatim to the explore record, marked as the user's words with the date,
  and goes on to the propose leg

#### Scenario: Intent stated after the coordinator stops
- **WHEN** the coordinator has stopped for missing intent and the user states the intent in the conversation
- **THEN** the coordinator writes that text verbatim to the explore record, marked as the user's words with the date,
  and goes on to the propose leg

#### Scenario: Intent too unclear to propose
- **WHEN** the stated intent leaves requirements the propose worker would have to invent
- **THEN** the coordinator stops and suggests explore or grilling, without asking the user about the requirements
  itself

#### Scenario: New intent with an existing explore record
- **WHEN** the user states intent for a change that already has an explore record
- **THEN** the coordinator does not overwrite the record and stops for the user, as a change of scope
