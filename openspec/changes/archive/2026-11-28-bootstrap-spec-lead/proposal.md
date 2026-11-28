# Proposal

## Why

After an OpenSpec propose, the user still opens a new session and writes a prompt by hand for each later leg
(apply, archive), and the first coordinator framework that removes this work (the gitignored `orchestration/`
pilot) only fits one repo. Spec lead turns that pilot into a cross-repo skill: a coordinator carries a change
through its legs with some automation, without becoming a dark factory, while the user keeps the decisions that
are theirs.

## What Changes

- New skill `spec-lead`, published from this repo as `npx skills add tingtmu/spec-lead` (public repo), in the same
  layout as review-slices: `skills/spec-lead/` with SKILL.md, references/, starters/, scripts/ and the glossary.
- A lifecycle that fuses OpenSpec legs (propose, apply, archive) with review-slices' review in each leg: entry point
  derived from the change's state; a design gate; two push gates; archive only after CI is green on the first push;
  local checkpoint tags at leg boundaries; a disposable coordinator that resumes from the tracker after `/clear`.
- Three auto levels (`auto-low`, `auto-medium` default, `auto-high`) defined by what the coordinator may decide:
  derived decisions (a quotable source) and, at `auto-high`, originated two-way decisions with immediate
  notification; fixed stop triggers at every level; a predicted review level that sets propose effort and the
  `auto-high` design gate.
- Records: a question sheet for every decision that had options, change decisions (`D-<n>`) per change, workflow
  decisions (`W-<n>`) per project, and a tracker, all under a project's `.spec-lead/` folder, which REVIEW.md marks
  trivial.
- Rule layers: the soul (cross-repo invariants and defaults, shipped with the skill) and per-project workflow
  decisions that may replace defaults or tighten invariants, proposed by the coordinator and made by the user.
- Starters (briefs per leg, question sheet, decision entry, tracker, gate packets) and a decision-log checker,
  generalised from the pilot with every project-specific detail removed.
- `GLOSSARY.md` moves into the skill folder so it installs with the skill; AGENTS.md points to it.

## Capabilities

### New Capabilities

- `change-lifecycle`: how one OpenSpec change moves through its legs, gates, checkpoints and coordinator hand-offs.
- `coordinator-autonomy`: auto levels, stop triggers, derived and originated decisions, the predicted review level.
- `decision-records`: question sheets, decision logs, the tracker and the project's `.spec-lead/` folder.
- `rule-layers`: the soul's invariants and defaults and how a project's workflow decisions relate to them.
- `skill-distribution`: how the skill is packaged, installed, checks its dependencies and starts in a new repo.

### Modified Capabilities

None (this repo has no specs yet).

## Impact

- New files under `skills/spec-lead/`, a README, and an updated AGENTS.md; `GLOSSARY.md` moves.
- Depends on, and never copies: the OpenSpec CLI and skills, review-slices, Orca orchestration, grilling.
- Every repo that uses spec lead gains a `.spec-lead/` folder and one `trivial:` line in its REVIEW.md.
- A new public GitHub repo `tingtmu/spec-lead`, pushed with a repo-level `tingtmu` git credential while the
  machine's global gh account stays unchanged.
