# skill-distribution Specification

## Purpose

Defines how spec lead is packaged and installed, how it checks the skills and tools it depends on, and how it
starts in a repo for the first time.

## Requirements

### Requirement: Installable with the skills CLI
The repo SHALL publish one skill, `spec-lead`, at `skills/spec-lead/`, installable with
`npx skills add tingtmu/spec-lead` from a public repo. The installed folder SHALL hold everything a coordinator
reads, including the glossary.

#### Scenario: Local discovery
- **WHEN** the skills CLI is pointed at a checkout of this repo
- **THEN** it finds exactly one skill named `spec-lead`

### Requirement: Invocation
The skill SHALL be started as `/spec-lead <change> [auto-low|auto-medium|auto-high]`, and SHALL trigger on requests
to carry, continue or resume an OpenSpec change through apply and archive.

#### Scenario: Resume by name
- **WHEN** the user types `/spec-lead add-export`
- **THEN** the coordinator starts or resumes that change at the leg its state shows

### Requirement: Dependency preflight
Before its first leg in a session, the skill SHALL check that the OpenSpec CLI, review-slices (with REVIEW.md set up
in the repo), Orca orchestration and the grilling and openspec-explore skills are present, and stop naming what is
missing. It SHALL reference these, never copy them.

#### Scenario: No REVIEW.md
- **WHEN** the repo has no REVIEW.md with a review-slices block
- **THEN** the coordinator records the prediction as unavailable and sends the user to review-slices setup before
  any leg runs

### Requirement: First run in a repo
On its first run in a repo, the skill SHALL create `.spec-lead/` and ask the user to add the `trivial:` glob for it
to REVIEW.md, noting that this REVIEW.md edit is itself reviewed at Important or higher.

#### Scenario: Trivial glob missing
- **WHEN** `.spec-lead/` exists but no REVIEW.md `trivial:` glob names it
- **THEN** the coordinator asks the user to add it before committing any record

### Requirement: Nothing project-specific in the skill
The installed skill SHALL contain no detail specific to one project (paths, project tools, incident ids); such
details SHALL live in that project's workflow decisions.

#### Scenario: Search for a project name
- **WHEN** the skill folder is searched for the pilot project's name or paths
- **THEN** nothing matches
