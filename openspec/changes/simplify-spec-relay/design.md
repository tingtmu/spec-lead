## Context

See proposal.md - Why. Today `skills/spec-relay/SKILL.md` is the coordinator (preflight, Orca resume, state table,
relaying, push gates, CI wait); `briefs/apply.md` and `briefs/archive.md` brief the two workers. The orca-cli skill
documents a full handoff to a fresh agent in the current checkout: `ORCA agent launch --agent <id> --model <m>
--effort <e> --prompt "<brief>" --json`, which needs no Run or task.

## Goals / Non-Goals

**Goals:** one short SKILL.md the user's session follows; one script for the only mechanical step (CI wait →
archive launch); the archive worker self-contained in its brief.

**Non-Goals:** CI providers other than GitHub (the script reports them as unreadable and the session asks the
user); watching the archive worker from the apply session; any change to spec-lead.

## Decisions

- **Script does both CI wait and launch** (`skills/spec-relay/scripts/relay-archive.sh`), rather than prose
  polling. Polling loops are the least reliable thing for an agent, and the launch must happen exactly once on
  green. The session runs it in the background and reports its exit code. Alternative (script waits, agent
  launches) leaves the handoff dependent on the agent still being alive.
- **Exit codes**: 0 green and launched (prints the handle); 1 red (prints failing checks); 2 no check reported;
  3 timeout; 4 unreadable, bad arguments or launch failed. `--no-ci-ok` launches when no check is reported (the
  user's answer to exit 2). Defaults: `--agent codex --model gpt-6.1-terra --effort medium --timeout 3600
  --interval 30`.
- **CI reading** stays as today: `gh api --paginate repos/<o>/<r>/commits/<sha>/check-runs` plus
  `.../status`; `pending` with zero statuses counts as no status. Green = every check run completed with conclusion
  success, neutral or skipped, and status state success or none.
- **Brief filling in the script**: placeholders in `briefs/archive.md` are `{{name}}` tokens the script replaces
  (change, repo, branch, remote, sha, ci, reviews). Review mode is read from REVIEW.md the same way the skill does.
- **Orca executable** resolved as the orca-cli skill says: `ORCA_CLI_COMMAND`, else `orca-dev` when
  `ORCA_DEV_REPO_ROOT` is set, else `orca-ide` on Linux outside an Orca terminal (no `ORCA_TERMINAL_HANDLE`), else
  `orca`. Never bare `orca` on Linux outside Orca (it is the GNOME screen reader).
- **No state table.** openspec-apply-change already resumes open tasks; the only extra checks are "apply work
  pushed → script" and "archived → it is the archive worker's".
- **`briefs/apply.md` folded into SKILL.md**: the session is not briefed, it follows the skill.

## Risks / Trade-offs

- The user's session might be an agent without background commands → it runs the script in the foreground; the
  60-min timeout bounds it.
- A worktree with uncommitted edits when the archive worker starts → the session pushes only a clean HEAD, and the
  archive brief starts by checking `git status`.
- Two writers if the user keeps editing in the apply session after the handoff → the handoff message says the apply
  session's job is done.
