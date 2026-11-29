# Spec Delta

## MODIFIED Requirements

### Requirement: Installable with the skills CLI
The repo SHALL publish two skills, `spec-lead` at `skills/spec-lead/` and `spec-relay` at `skills/spec-relay/`, both
installable with `npx skills add tingtmu/spec-lead` from a public repo. Each installed folder SHALL hold everything
its coordinator reads, including the words it uses, and SHALL not read files of the other skill.

#### Scenario: Local discovery
- **WHEN** the skills CLI is pointed at a checkout of this repo
- **THEN** it finds exactly two skills, named `spec-lead` and `spec-relay`

#### Scenario: spec-relay installed alone
- **WHEN** only `spec-relay` is installed
- **THEN** its SKILL.md links to no path outside its own folder

### Requirement: Nothing project-specific in the skill
Each installed skill SHALL contain no detail specific to one project (paths, project tools, incident ids); for
spec-lead such details SHALL live in that project's workflow decisions.

#### Scenario: Search for a project name
- **WHEN** either skill folder is searched for the pilot project's name or paths
- **THEN** nothing matches
