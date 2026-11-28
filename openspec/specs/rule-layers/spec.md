# rule-layers Specification

## Purpose

Defines the two layers of rules a coordinator follows: the soul shipped with the skill, and the workflow decisions
a project grows over time, and which layer wins.

## Requirements

### Requirement: The soul ships with the skill
The soul SHALL be part of the installed skill and SHALL change only in the spec lead repo. It SHALL list its
invariants and its defaults separately.

#### Scenario: New repo
- **WHEN** a coordinator starts in a repo with no workflow decisions
- **THEN** it follows the soul's invariants and defaults alone

### Requirement: Invariants
The soul's invariants SHALL include at least: the user's go-ahead before every push; stop triggers at every auto
level; explore and grilling stay with the user; a question sheet for every decision with options; never lowering a
review load; two push gates, with archive after green CI.

#### Scenario: Invariant listed
- **WHEN** the soul is read
- **THEN** each of these invariants appears in its invariants section

### Requirement: Defaults
The soul's defaults SHALL include at least: the default auto level (`auto-medium`); the agent, model and effort for
each leg and its review runner; design gate rules; brief and tracker contents.

#### Scenario: Default listed
- **WHEN** the soul is read
- **THEN** the agent, model and effort for propose, apply and archive appear in its defaults section

### Requirement: Workflow decisions adapt the soul to a project
A project's workflow decision MAY replace a default and MAY tighten an invariant, and SHALL NOT loosen an
invariant. Where a workflow decision and a default disagree, the workflow decision SHALL apply in that project.

#### Scenario: Default replaced
- **WHEN** project A has a workflow decision "every worker runs Claude Opus" and the soul's archive default is Codex
- **THEN** project A's archive worker runs Claude Opus, and project B still follows the default

#### Scenario: Attempt to loosen
- **WHEN** a proposed workflow decision would remove a push gate
- **THEN** the coordinator does not record it and tells the user that an invariant changes only in the soul, in
  the spec lead repo

### Requirement: The coordinator proposes, the user makes workflow decisions
The coordinator SHALL propose a workflow decision when a change decision looks valid for all of the project's
changes, listing it at the next gate. Only the user SHALL make one.

#### Scenario: Promotion proposed
- **WHEN** the same kind of change decision recurs across changes in one project
- **THEN** the coordinator marks it "promote to W?" in the tracker and lists it at the next gate, and records a
  workflow decision only after the user agrees
