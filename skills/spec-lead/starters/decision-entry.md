## D-<n> — <title>
- Date: <yyyy-mm-dd>. Leg: <leg>. Raised by: <worker dispatch id | coordinator | user>.
- Decided by: <coordinator at auto-<level> | user: "<quote>">. Choice: <option>.
- Derived from: <D-<n> | W-<n> | spec requirement | design.md section>: "<quote>"
- Originated: <why no source can be quoted>; door: two-way
- Undo: <what to revert to undo it>
- Sheet: questions/Q-<n>-<slug>.md
- Supersedes: <id>
- Source: <change>#D-<n>

Keep exactly one of `Derived from:` and `Originated:`. Keep `Sheet:` only when the decision had options,
`Supersedes:` only for a reversal, `Source:` only for a W entry promoted from a change decision. In the workflow log
the id is `W-<n>` and `Sheet:` is relative to `.spec-lead/`. Then add one Index row with status `active`; for a
reversal, also set the old row's status to `superseded by <id>`.
