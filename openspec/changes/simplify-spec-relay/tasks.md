## 1. CI handoff script

- [ ] 1.1 Add `skills/spec-relay/scripts/relay-archive.sh` (CI wait with a no-check grace period, launch guard, brief
  filling, `orca agent launch`, exit codes 0-4, `--agent/--model/--effort/--timeout/--interval/--no-ci-ok`). Verify
  `bash -n` exit 0 and `shellcheck` (if installed) clean.
- [ ] 1.2 Exercise the script with stub `gh` and `orca` on PATH in a scratch repo, showing each command, exit code and
  key lines: green across two check-run pages → 0, the stub receives the filled brief (no `{{` left, the right SHA
  and branch) and the handle is printed; a failing check → 1, no launch; no checks past the grace period → 2, and
  with `--no-ci-ok` → 0; pending with a short `--timeout` → 3; `gh` error → 4; HEAD moved or dirty worktree → 4, no
  launch; Orca launch refused or prompt not delivered → 4.

## 2. Skill and briefs

- [ ] 2.1 Rewrite `skills/spec-relay/SKILL.md` for the user's session (preflight, entry check, resume list, apply leg
  folded from `briefs/apply.md`, push gate 1 with re-checks for a new SHA, CI handoff and its outcomes, handoff
  message); delete `briefs/apply.md`. Verify
  `grep -rn "coordinator\|no-review\|run-create\|inbox\|worker_done" skills/spec-relay` shows nothing stale, and walk
  through on paper: two separate go-aheads, red CI back to gate 1, resume after push 1, archive worker closed before
  gate 2.
- [ ] 2.2 Update `skills/spec-relay/briefs/archive.md`: `{{…}}` placeholders, questions asked directly, entry check
  of HEAD and a clean worktree, push gate 2. Verify every placeholder the script fills appears in the brief and none
  other.

## 3. Docs

- [ ] 3.1 Update README.md (intro line, spec relay section, layout and tree), AGENTS.md's spec-relay description and
  dependency line, and the Purpose of `openspec/specs/relay-lifecycle/spec.md` (no coordinator). Verify with
  `git diff --check` and `openspec validate simplify-spec-relay --strict` exit 0.

## Workflow follow-up

- Push on the user's go-ahead, then archive the change.
