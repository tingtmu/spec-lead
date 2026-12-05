## Context

See proposal.md - Why. Today `skills/spec-relay/SKILL.md` is the coordinator (preflight, Orca resume, state table,
relaying, push gates, CI wait); `briefs/apply.md` and `briefs/archive.md` brief the two workers. The orca-cli skill
documents a full handoff to a fresh agent in the current checkout: `ORCA agent launch --agent <id> --model <m>
--effort <e> --prompt "<brief>" --json`, which needs no Run or task.

## Goals / Non-Goals

**Goals:** one short SKILL.md the user's session follows; one script for the CI wait and archive launch; the archive worker self-contained in its brief.

**Non-Goals:** CI providers other than GitHub (the script reports them as unreadable and the session asks the
user); watching the archive worker from the apply session; any change to spec-lead.

## Decisions

- **Script does both CI wait and launch** (`skills/spec-relay/scripts/relay-archive.sh`), rather than prose
  polling. Polling loops are the least reliable thing for an agent, and the launch must happen exactly once on
  green. The session runs it in the background and reports its exit code. Alternative (script waits, agent
  launches) leaves the handoff dependent on the agent still being alive.
- **Exit codes**: 0 green and launched (prints the handle); 1 red (prints failing checks); 2 no check reported;
  3 timeout; 4 unreadable, bad arguments, HEAD moved or worktree dirty, or launch failed. `--no-ci-ok` launches
  when no check is reported (the user's answer to exit 2). Defaults: `--agent codex --model gpt-6.2-sol --effort
  medium --timeout 3600 --interval 30` (Orca refuses `--effort` without `--model`, so both are always passed).
  Zero checks count as pending for a 5-minute grace period, since CI registers checks after the push.
- **CI reading** stays as today, made robust: `gh api --paginate --jq '.check_runs[]'
  repos/<o>/<r>/commits/<sha>/check-runs` (flattens every page; the endpoint returns the latest run per check) plus
  `.../status`; `pending` with zero statuses counts as no status. A `gh` error is exit 4, not zero checks. Owner,
  repo and host come from the push remote's URL. Green = every check run completed with conclusion
  success, neutral or skipped, and status state success or none.
- **Brief filling in the script**: placeholders in `briefs/archive.md` are `{{name}}` tokens the script replaces
  (change, repo, branch, remote, sha, ci, reviews). Review mode is read from REVIEW.md the same way the skill does.
- **Orca executable** resolved as the orca-cli skill says: `ORCA_CLI_COMMAND`, else `orca-dev` when
  `ORCA_DEV_REPO_ROOT` is set, else `orca-ide` on Linux outside an Orca terminal (no `ORCA_TERMINAL_HANDLE`), else
  `orca`. Never bare `orca` on Linux outside Orca (it is the GNOME screen reader).
- **No state table.** openspec-apply-change already resumes open tasks. The resume rules are a short list in
  SKILL.md; where repo state cannot tell whether an archive worker is already running (after push 1, or archived but
  unpushed), the session asks the user rather than tracking launches.
- **Launch guard**: before launching, the script checks HEAD is the pushed SHA and the worktree is clean; it returns
  0 only when Orca's receipt confirms the brief was delivered, and prints the agent handle.
- **`briefs/apply.md` folded into SKILL.md**: the session is not briefed, it follows the skill.

## Risks / Trade-offs

- The user's session might be an agent without background commands → it runs the script in the foreground; the
  60-min timeout bounds it.
- A worktree with uncommitted edits or a moved HEAD when the archive worker would start → the launch guard refuses
  (exit 4).
- A lost launch reply could tempt a second launch → the script never retries; on exit 4 the session shows the error
  and the user checks Orca before rerunning.
- Two writers if the user keeps editing in the apply session after the handoff → the handoff message says the apply
  session's job is done.
