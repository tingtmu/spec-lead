# Tasks

Read first: AGENTS.md, GLOSSARY.md, proposal.md, design.md, specs/. The gitignored `orchestration/` pilot is the
source to generalise (never copy its project-specific details, design D8). Every task's verify is shown output.

## 1. Scaffold and glossary

- [x] 1.1 Create `skills/spec-lead/` with `references/`, `starters/`, `scripts/` (design D1); `git mv GLOSSARY.md skills/spec-lead/GLOSSARY.md`; update AGENTS.md's glossary path. Verify: `ls -R skills/spec-lead` shows the folders and GLOSSARY.md, and `grep -n "skills/spec-lead/GLOSSARY.md" AGENTS.md` matches.
- [x] 1.2 Write a minimal `skills/spec-lead/SKILL.md` front matter (name `spec-lead`, a description that triggers on carrying, continuing or resuming an OpenSpec change through apply and archive, and on `/spec-lead`). Verify: `npx -y skills add . --list` run from the repo root lists exactly one skill, `spec-lead` (spec skill-distribution "Installable with the skills CLI").

## 2. Soul

- [ ] 2.1 Write `references/soul.md`: an Invariants section and a Defaults section, kept visibly separate (spec rule-layers). Invariants include every item of "Invariants"; defaults include the auto level and the leg table and reviewer runners of design D7. Verify: for each invariant and default named in specs/rule-layers/spec.md, `grep -n` finds it in the right section; quote the matching lines.
- [ ] 2.2 State in soul.md how workflow decisions relate to the soul (replace a default, tighten an invariant, never loosen one; the coordinator proposes, the user makes) and how a general W is copied into the soul in this repo. Verify: each scenario of rule-layers "Workflow decisions adapt the soul to a project" and "The coordinator proposes, the user makes workflow decisions" is answered by a quoted soul.md line.

## 3. Entry, autonomy and stop triggers (SKILL.md)

- [ ] 3.1 Complete SKILL.md: invocation `/spec-lead <change> [auto-low|auto-medium|auto-high]`; the dependency preflight (OpenSpec CLI, review-slices with REVIEW.md, Orca orchestration, grilling, openspec-explore; stop and name what is missing; reference, never copy); entry point derived from state as a small table (state → leg); explore and grilling stay with the user. Keep SKILL.md under ~150 lines and route details to references. Verify: every scenario in specs/change-lifecycle "Entry point derived…" and "Explore and grilling stay with the user", and in specs/skill-distribution "Invocation" and "Dependency preflight", maps to a quoted SKILL.md line; `wc -l skills/spec-lead/SKILL.md` shown.
- [ ] 3.2 Add to SKILL.md the auto levels, the derived/originated rule ("quote a source or it is originated"), the fixed stop-trigger list with "when unsure, stop", and auto-high's decide-and-notify (design D2, D3). Verify: each requirement of specs/coordinator-autonomy except the two prediction ones maps to a quoted SKILL.md line.

## 4. Legs, gates and prediction (references)

- [ ] 4.1 Write `references/legs.md`: per leg, the worker (from soul defaults or the project's W), its brief starter, the Orca commands to start it (resolve the Orca executable as the orchestration skill says), the review hand-off to review-slices at the computed level, reviewers outside Orca read-only, one writer at a time, the pilot lessons of design D8, and "archive starts only after the first push's remote checks are green". Verify: specs/change-lifecycle "Each leg is run by a worker and reviewed" and "Archive waits for green CI" map to quoted lines, and `grep -n "send" references/legs.md` shows the Codex ask lesson.
- [ ] 4.2 Write the predicted review level section (in legs.md or gates.md): two passes, matching paths against REVIEW.md globs by reading (`*` matches `/`, highest glob wins, floor paths), never calling `status` to predict, what prediction steers and what it never steers (design D9). Verify: both prediction requirements of specs/coordinator-autonomy map to quoted lines, including the "computed above / below predicted" scenarios.
- [ ] 4.3 Write `references/gates.md`: design gate (when it applies per auto level and prediction), two push gates with the review-slices go-ahead, checkpoint tags (local, never pushed; returning to one is the user's call), and the `/clear` + resume offer at each gate (design D10). Verify: specs/change-lifecycle "Design gate before apply", "Two push gates…", "Checkpoint tags…" and "Coordinator resumes from the tracker" map to quoted lines.

## 5. Records, starters and checker

- [ ] 5.1 Write `references/records.md`: the `.spec-lead/` layout, first-run creation, the explicit `trivial:` glob request (noting the REVIEW.md edit is reviewed at Important or higher), raw transcripts gitignored, workers never stage the folder, the question sheet protocol (design D4), decision logs, tracker, promotion to W. Verify: every requirement of specs/decision-records and specs/skill-distribution "First run in a repo" maps to a quoted line.
- [ ] 5.2 Write the starters: `brief-propose.md`, `brief-apply.md`, `brief-archive.md` (each with the question-sheet protocol and placeholders, no project-specific paths), `question-sheet.md`, `decision-entry.md` (Derived from / Originated, Undo, sheet link), `tracker.md` (state fields of decision-records "Tracker"), `gate-design.md`, `gate-push.md` (packet contents of "Gate packets show only what needs the user"). Verify: `ls skills/spec-lead/starters` shows all eight; for each starter, quote the lines that carry the fields its spec requirement names.
- [ ] 5.3 Write `scripts/check_decisions.py` generalised from the pilot: takes a `.spec-lead/` path (default `./.spec-lead`), checks `WORKFLOW-DECISIONS.md` (W) and each `<change>/DECISIONS.md` (D): ids 1..n, index matches entries, valid statuses, each entry has a `Derived from:` or `Originated` line and an `Undo:` line, and any linked question sheet exists. Add `scripts/test_check_decisions.py` (unittest, temp dirs) covering one passing log and each failure. Verify: `python3 -m unittest discover -s skills/spec-lead/scripts -v` exit 0 with every case shown, and the script run on a sample folder prints `decision logs ok`.

## 6. README and integration checks

- [ ] 6.1 Write `README.md`: what spec lead is, install (`npx skills add tingtmu/spec-lead`), usage, the auto levels in one table, dependencies with their sources, and that it is a personal skill. Verify: every command in README is shown run or shown in its tool's `--help`; quote the outputs.
- [ ] 6.2 Integration: (a) `grep -rniE "seqslab|/home/tingwei|engine/|HANDOVER|ROADMAP|DEBTS|\bI1[0-9]\b" skills/` prints nothing; (b) `grep -rniwE "orchestrator|ledger|pipeline|owner" skills/ --include=*.md | grep -v GLOSSARY.md` prints nothing, or each hit is shown to be an everyday use; (c) every relative link in `skills/spec-lead/**/*.md` resolves (shown by a one-line check); (d) `openspec validate bootstrap-spec-lead --strict` exit 0. Verify: all four outputs shown.

## Workflow follow-up

- Archive the change with a Codex gpt-6.1-terra medium worker: `openspec validate bootstrap-spec-lead --strict`, `openspec archive bootstrap-spec-lead`, `openspec validate --specs` (non-strict), one commit `openspec: archive bootstrap-spec-lead`.
- Before the push: the user has run `gh auth login` as tingtmu and `gh auth switch -u <global-account>`; the coordinator checks that gh's credential helper returns tingtmu for this repo; the user creates or approves creating the public repo `tingtmu/spec-lead`.
- Push `main` to `origin` only on the user's go-ahead for that push. Then `npx skills add tingtmu/spec-lead --list` lists `spec-lead`.
