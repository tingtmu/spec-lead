# Tasks

## 1. spec-relay skill

- [ ] 1.1 `skills/spec-relay/SKILL.md`: front matter (`name: spec-relay`, `disable-model-invocation: true`, a
  description that triggers only on `/spec-relay`); invocation `/spec-relay <change> [no-review]`; the coordinator
  stance first (decides nothing, writes nothing, shows questions verbatim, pushes on go-ahead); words (coordinator,
  worker, leg, brief, push gate, with the one-line narrower meaning); preflight (OpenSpec CLI and its apply and
  archive skills, Orca orchestration, review-slices unless `no-review`); review mode check; the entry and state table
  from design.md; resume through Orca; worker start with brief on stdin; the verbatim relay; push gates; CI; the
  restated shared rules. Under ~150 lines, no link outside `skills/spec-relay/`. Verify:
  `wc -l skills/spec-relay/SKILL.md` under 150, and
  `grep -n '\.\./' skills/spec-relay/SKILL.md skills/spec-relay/briefs/*.md` prints nothing.
- [ ] 1.2 `skills/spec-relay/briefs/apply.md`: openspec-apply-change; tasks in order with each Verify's command, exit
  code and key lines shown; Conventional Commits with attribution; review-slices on its own work before
  `worker_done` unless `no-review`, findings settled as review-slices says; questions asked in full with
  `orca orchestration ask --question ... [--options ...]`, never decided on the user's behalf; fold an answer that
  changes the plan into the change's artifacts; never push or touch remotes, never write secrets; the
  `worker_done` report. Verify: `grep -n -i "ask --question\|review-slices\|never push" skills/spec-relay/briefs/apply.md`
  shows each rule.
- [ ] 1.3 `skills/spec-relay/briefs/archive.md`: openspec-archive-change; accept "Sync now (recommended)" (or "Archive
  now" when already synced); ask the user instead in the four cases (sync-blocked, archive folder exists, incomplete
  tasks, strict validate fails); `openspec validate <change> --strict` and non-strict `openspec validate --specs`
  shown; one commit `openspec: archive <change>`; review-slices unless `no-review`; never push. Verify:
  `grep -n -i "sync now\|sync-blocked\|already exists\|incomplete\|--strict" skills/spec-relay/briefs/archive.md`
  shows each case.
- [ ] 1.4 `skills/spec-relay/agents/openai.yaml` with `allow_implicit_invocation: false`, as spec-lead's. Verify:
  `diff skills/spec-lead/agents/openai.yaml skills/spec-relay/agents/openai.yaml` prints nothing.
- [ ] 1.5 Check every Orca command and flag the skill names against the CLI. Verify: `orca orchestration run-create
  --help`, `run-list --help`, `run-use --help`, `worker-start --help`, `ask --help`, `send --help`, `reply --help`,
  `check --help`, `worker-list --help` each exit 0 and show the flags used.

## 2. Repo docs

- [ ] 2.1 `README.md`: a spec-relay section (what it is, when to use it instead of spec-lead, invocation with
  `no-review`, its state table in short, dependencies), install line covering both skills, layout tree with
  `skills/spec-relay/`. Verify: `grep -n "spec-relay" README.md` shows the section, install and layout lines.
- [ ] 2.2 `AGENTS.md`: the repo holds two skills; `skills/spec-lead/GLOSSARY.md` binds both, and spec-relay restates
  the words it uses in its own folder; the cross-repo and no-copy design rules apply to both. Verify:
  `grep -n "spec-relay" AGENTS.md` shows these lines.

## 3. Checks

- [ ] 3.1 `openspec validate add-spec-relay --strict` exits 0 and `openspec validate --specs` reports no errors.
- [ ] 3.2 `npx -y skills add . --list` run from the repo root lists exactly two skills, `spec-lead` and `spec-relay`.
- [ ] 3.3 `python3 -m pytest skills/spec-lead/scripts` still passes, and `git diff --stat <proposal commit>..HEAD --
  skills/spec-lead` prints nothing (spec-lead unchanged).
- [ ] 3.4 Walk-through against the written SKILL.md and briefs, each case with its expected outcome and the quoted
  line that yields it, recorded in the commit body: (a) uncommitted proposal → stop; (b) tasks open → apply worker;
  (c) `/clear` mid-apply → same Run and worker found; (d) worker asks for a pick → shown verbatim, no recommendation;
  (e) no REVIEW.md, no `no-review` → stop and ask; (f) `no-review` with review-slices → refused; (g) review passed,
  ahead of upstream → push gate 1, push only on go-ahead; (h) red CI → stop; (i) clean sync → archived without asking;
  (j) sync-blocked → user asked; (k) archived and pushed → done.

## Workflow follow-up

- Push the apply work only on the user's go-ahead for that push.
- Archive the change after the user agrees, then push only on the user's go-ahead.
