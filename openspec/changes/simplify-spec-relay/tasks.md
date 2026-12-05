## 1. CI handoff script

- [ ] 1.1 Add `skills/spec-relay/scripts/relay-archive.sh` (CI wait, brief filling, `orca agent launch`, exit codes
  0-4, `--agent/--model/--effort/--timeout/--interval/--no-ci-ok`). Verify `bash -n` exit 0 and `shellcheck` (if
  installed) clean.
- [ ] 1.2 Exercise the script with stub `gh` and `orca` on PATH in a scratch repo: green → 0 and the stub receives
  the filled brief with no `{{` left; failing check → 1; no checks → 2, and with `--no-ci-ok` → 0; pending with a
  short `--timeout` → 3. Show each command, exit code and key lines.

## 2. Skill and briefs

- [ ] 2.1 Rewrite `skills/spec-relay/SKILL.md` for the user's session (preflight, entry check, apply leg folded from
  `briefs/apply.md`, push gate 1, CI handoff and its outcomes, handoff message); delete `briefs/apply.md`. Verify
  `grep -n "coordinator\|no-review\|orchestration\|run-create\|inbox" skills/spec-relay -r` shows nothing stale.
- [ ] 2.2 Update `skills/spec-relay/briefs/archive.md`: `{{…}}` placeholders, questions asked directly, push gate 2.
  Verify every placeholder the script fills appears in the brief and none other.

## 3. Docs

- [ ] 3.1 Update README.md spec relay section and layout line, and AGENTS.md's spec-relay description and dependency
  line. Verify with `git diff --check` and `openspec validate simplify-spec-relay --strict` exit 0.

## Workflow follow-up

- Push on the user's go-ahead, then archive the change.
