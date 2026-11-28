# Gates

A gate is a planned point where work waits for the user. Every gate has a packet (one page, from a starter) that
shows only what needs the user; derived decisions stay in the decision log, which the packet points to.

| Gate | When | Starter |
|---|---|---|
| Design gate | after the proposal's review converges, before apply | [gate-design.md](../starters/gate-design.md) |
| First push gate | after the apply review and the suite, before pushing the proposal and apply work | [gate-push.md](../starters/gate-push.md) |
| Second push gate | after the archive review and the suite, before pushing the archive | [gate-push.md](../starters/gate-push.md) |

Stop triggers ([SKILL.md](../SKILL.md)) stop the lifecycle between gates too.

## Design gate

**When it applies.** At `auto-low` and `auto-medium`, always. At `auto-high`, only when the predicted review level
(second pass, [legs.md](legs.md) "Predicted review level") is Critical; otherwise apply starts without a design gate.
A design gate held because of a Critical prediction stands even if the computed level later comes out lower.

**What to do.** When the proposal's review converges: set the checkpoint tag, write
`.spec-lead/<change>/gate-design.md` from its starter, and ask the user the packet's 1-4 questions on the points
closest to a user call. Wait for the user. On the user's yes, record the answers as change decisions and start the
apply worker from the apply brief ([legs.md](legs.md)). A requested change goes back to the propose worker
(openspec-update-change) and through the proposal's review again.

## Push gates

Every change has **two push gates at every auto level**: the first for the proposal and apply work, the second for
the archive. No auto level and no workflow decision removes one (soul invariant 2).

1. The leg's review has converged as review-slices requires, and its suite run has passed (`run-suite`).
2. Write `.spec-lead/<change>/gate-push-<1|2>.md` from its starter: what review-slices asks for its go-ahead, plus the
   originated decisions since the last gate and the proposed workflow decisions.
3. Ask the user for the go-ahead for this push. **Push only on the go-ahead for that push.** A passed suite without
   the user's go-ahead is not one, and a go-ahead for one push does not cover the next.
4. After the first push, wait for every remote check of that push. The archive leg starts only when they are all
   green; a red check stops the lifecycle and goes to the user ([legs.md](legs.md) "Archive leg").

## Checkpoint tags

At each leg boundary, create a local, lightweight tag on the current commit:

```
git tag spec-lead/<change>/<boundary>
```

with `<boundary>` one of `proposal-reviewed`, `apply-reviewed`, `archive-reviewed`. Record each tag in the tracker.

- **Never push a checkpoint tag.** Never push with `--tags` or `--follow-tags`, and push a branch by name only.
- **Returning to a checkpoint tag is the user's call.** Offer it (for example after a vetoed originated decision,
  with the decision's undo note); never reset to one on your own.
- Delete a change's checkpoint tags only when the user says so, after the change is closed.

## Restart at each gate

The coordinator is disposable; the tracker holds the state. At each gate:

1. rewrite the tracker's state block (leg, workers, auto level, predicted and computed review level, open sheets,
   next action) and append the timeline line;
2. run the decision-log checker;
3. offer the user a clean restart: `/clear`, then `/spec-lead <change>`.

A fresh coordinator resumes at the same point from the tracker alone, with the entry table in
[SKILL.md](../SKILL.md). Do not use `/compact`: its summary cannot be audited, the tracker can.
