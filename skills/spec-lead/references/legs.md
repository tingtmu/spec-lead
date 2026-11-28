# Legs

Each leg (propose, apply, archive) is done by a worker started from a brief, then reviewed as review-slices requires
at the level its `status` computes. The coordinator writes the brief, starts the worker, answers its question sheets,
runs the review and sends review findings back to the worker. It never writes a leg's work itself.

## Workers per leg

The worker's agent, model and effort come from the project's workflow decisions where one names them, else from the
soul's defaults ([soul.md](soul.md) "Workers per leg").

| Leg | OpenSpec skill the worker uses | Brief starter |
|---|---|---|
| propose | openspec-propose | [brief-propose.md](../starters/brief-propose.md) |
| apply | openspec-apply-change | [brief-apply.md](../starters/brief-apply.md) |
| archive | openspec-archive-change | [brief-archive.md](../starters/brief-archive.md) |

Write the brief from its starter to `.spec-lead/<change>/briefs/<leg>.md` first, filling every placeholder from the
change, the project's workflow decisions and the change decisions so far.

## Starting a worker with Orca

Resolve the Orca executable as the orchestration skill says (written `ORCA` below; substitute it, never run `ORCA`
literally), load its version-matched guide with `ORCA skills get orchestration`, and check any flag below against
`ORCA orchestration worker-start --help` before first use.

1. Bind a Run once per change: `ORCA orchestration run-create --objective "<change>" --json`; record the run id in
   the tracker.
2. Start the worker:

   ```
   ORCA orchestration worker-start --run <run_id> --spec-file .spec-lead/<change>/briefs/<leg>.md \
     --task-title "<leg> <change>" --worktree current --agent <claude|codex> --model <model id> \
     --effort <effort> [--keep-open] --json
   ```

   `--keep-open` for the apply worker (it fixes review findings) and for any worker that review findings will go back
   to. Record the dispatch id, task id and terminal handle in the tracker.
3. End your turn; Orca wakes you. On a wake, read your messages with `ORCA orchestration check` as the guide says.

On first use of an agent in a project, confirm from Orca that the worker runs with the approval setting the project
expects (never full access) before it does work.

## While a worker runs

- **One writer at a time** in the main checkout. Reviewers only read.
- **Never read a worker's terminal to steer it.** Steer by `send` or by an answer in a question sheet.
- **Verify a claim with one targeted read** before deciding on it.
- **Questions arrive as question sheets** ([records.md](records.md) "Question sheets"): decide by
  [SKILL.md](../SKILL.md)'s auto level and stop triggers, write the answer in the sheet, then reply naming the sheet.
- **A Codex worker's ask closes when its turn ends** (it may even report `worker_done` failed while it waits): answer
  it with a follow-up `ORCA orchestration send` to its dispatch, not with `reply`.
- An escalation right after a question is often the worker idling for your answer: the answer wakes it.
- After every event, rewrite the tracker's state block and append one timeline line.

## Review hand-off to review-slices

After a worker reports, the leg's work is reviewed as review-slices says, at the level and load its `status`
computes. Run `status`, write its `load:` line in your message, and start exactly that load.

- **Reviewers run outside Orca and read-only**: fresh subagents, or `codex exec` in its own worktree with
  review-slices' sandbox flags. review-slices forbids approve-for-me for reviewers, so a reviewer is never an Orca
  worker.
- Verify each review finding before accepting it; record each accepted or rejected review finding, with its reason,
  in the change decision log. Send accepted ones to the leg's worker to fix; never fix them yourself.
- Rounds, convergence, trailers and the suite follow review-slices. Never lower the load (soul invariant 6).
- A computed level above the predicted review level, Critical, or an escalation stops the lifecycle for the user
  (SKILL.md "Stop triggers").

## Archive leg

- **The archive leg starts only after the first push's remote checks are green.** After the first push, wait for
  every remote check of that push. A red check stops the lifecycle: report the failure to the user, and start no
  archive until it is fixed and green.
- Never require `openspec validate --specs --strict` at archive: main specs may carry long-requirement warnings that
  predate the change. Require the change's own `openspec validate <change> --strict` and the non-strict
  `openspec validate --specs`.
- Never tick a suite task at archive: the suite runs on the archived tree, after the archive commit.

## Predicted review level

The predicted review level guesses the review level from the paths a change is expected to touch, before its work
exists. It is advisory.

**Two passes.**

1. Before propose: from the explore record and one targeted read of the code it names.
2. After the proposal's review converges: from tasks.md and the spec deltas, which name the paths to be touched.

Record each prediction in the tracker with the paths and the REVIEW.md globs behind it.

**Match by reading.** Read REVIEW.md's globs and match the expected paths yourself:

- review-slices' `*` also matches `/`, so `src/*` covers `src/a/b.py`;
- the highest matching glob wins;
- floor paths, such as REVIEW.md itself, are at least Important.

**Never call `status` to predict.** It hashes the tree and can write the clone's review log; it is for reviewing
work that exists.

**What prediction steers:** only the propose worker's effort (high when Critical) and whether `auto-high` has a
design gate ([gates.md](gates.md)). The user may raise a prediction, never lower it.

**What it never steers:** any review. Every review follows the level review-slices computes.

- **Computed above predicted** (for example predicted Simple, computed Critical during apply): stop for the user and
  review at the computed level.
- **Computed below predicted** (for example predicted Critical, computed Important): the review follows Important,
  and any design gate already held stands.
