# Records

Every decision, its options and its reason are written down, so the user can audit the coordinator from files and a
fresh coordinator can resume. All records of a project live in one folder at the repo root.

## The `.spec-lead/` folder

```
.spec-lead/
  WORKFLOW-DECISIONS.md          workflow decision log (W-<n>), one per project
  .gitignore                     ignores */raw/
  <change>/
    explore.md                   explore record: the user's intent, from explore, grilling or the user's own words
    DECISIONS.md                 change decision log (D-<n>)
    tracker.md                   state block (rewritten) + timeline (appended)
    questions/Q-<n>-<slug>.md    one question sheet per decision with options
    briefs/<leg>.md              briefs as sent to workers
    gate-design.md               design gate packet
    gate-push-1.md, gate-push-2.md   push gate packets
    raw/                         raw worker transcripts: never tracked
```

The folder sits at the repo root, not under another path: review-slices takes the highest matching glob, so a folder
under an Important glob would turn every record commit Important.

### First run

When the coordinator starts the first change in a repo without `.spec-lead/`, it creates:

- `.spec-lead/WORKFLOW-DECISIONS.md` as an empty workflow decision log (header, empty Index, no entries; see
  "Decision logs");
- `.spec-lead/.gitignore` with the line `*/raw/`;
- the change's subfolder with an empty `DECISIONS.md` and a `tracker.md` from
  [../starters/tracker.md](../starters/tracker.md).

Then it asks the user to add an explicit trivial glob for the folder to REVIEW.md's review-slices block:

```
trivial: .spec-lead/*
```

and says that this REVIEW.md edit is itself reviewed at Important or higher (REVIEW.md is a floor path in
review-slices). Whenever `.spec-lead/` exists but no REVIEW.md `trivial:` glob names it, the coordinator asks the user
to add it **before committing any record**.

### Tracked, but trivial

- The folder is tracked in git; raw worker transcripts (`<change>/raw/`) are not.
- **Workers never stage the folder.** They may write a question sheet's upper half, but only the coordinator commits
  `.spec-lead/` files, in commits of their own.
- A commit that touches only `.spec-lead/` files matches only the trivial glob: review-slices needs no review trailer
  for it and keeps the pass stamp, so the coordinator can commit the tracker after a passed suite and still push.

## Question sheets

Every decision that had options gets a question sheet, whether a worker or the coordinator raised it. One file per
decision, from [../starters/question-sheet.md](../starters/question-sheet.md), at
`.spec-lead/<change>/questions/Q-<n>-<slug>.md` (`<n>` = the next free number in that folder). One file per question
means no two agents edit the same file.

**A worker's question.**

1. The worker meets a fork it may not decide. It writes the sheet's upper half: who raised it, context, each option
   with its trade-offs, and its pick.
2. It sends the coordinator a short message naming the sheet (`orca orchestration ask` with "Q-<n>, see <path>")
   and ends its turn.
3. The coordinator verifies the claim with one targeted read and decides as the auto level and stop triggers allow
   ([SKILL.md](../SKILL.md)), or asks the user. A sheet whose Context starts with `For the user:` always goes to the
   user.
4. The coordinator writes the answer in the same sheet, appends the change decision, and replies naming the sheet
   (if the question has closed, use a follow-up `send`, [legs.md](legs.md)).

**The coordinator's own fork.** When the coordinator chooses between options no worker raised (a review finding to
reject, a level change, a brief detail with alternatives), it writes the whole sheet itself.

**The answer** states: the chosen option; the quoted source (`Derived from: <D-n | W-n | spec requirement |
design.md section>: "<quote>"`) or the mark `Originated` with the door (two-way only, unless the user decided); why
each other option lost; and `Undo:` what to revert to undo it. A user who opens a decided sheet sees every option and
the reason for the choice in that one file.

## Decision logs

Two kinds, same format:

- **Change decisions**, `D-<n>`, in `.spec-lead/<change>/DECISIONS.md`: decisions that matter only to that change.
- **Workflow decisions**, `W-<n>`, in `.spec-lead/WORKFLOW-DECISIONS.md`: how the method runs in this project, valid
  for all of its changes. See [soul.md](soul.md) for how they relate to the soul.

Each log has a header, an `## Index` table and an `## Entries` section:

```
## Index

| id | date | title | status |
|---|---|---|---|
| D-1 | <yyyy-mm-dd> | <title> | active |

## Entries

## D-1 — <title>
- Date: <yyyy-mm-dd>. Leg: <leg>. Raised by: <worker dispatch id | coordinator | user>.
- Decided by: <coordinator at auto-<level> | user: "<quote>">. Choice: <option>.
- Derived from: <source>: "<quote>"          (or)  - Originated: <why no source>; door: two-way.
- Undo: <what to revert>
- Sheet: questions/Q-<n>-<slug>.md            (only when it had options)
```

Rules ([../starters/decision-entry.md](../starters/decision-entry.md) is the entry starter):

- **Append-only**, numbered 1..n in order. The Index status is the only mutable part: `active`, `withdrawn`,
  `superseded by <id>` or `corrected by <id>`.
- **A reversal is a new entry** with `- Supersedes: <id>`; the old entry's Index status becomes
  `superseded by <id>`.
- Every entry has a `Derived from:` or `Originated` line and an `Undo:` line; an entry with options links its sheet.
  `Sheet:` paths are relative to the log's folder.
- Cite across files with the qualified id: `<change>#D-<n>`, `W-<n>`.
- Before ending a session, run the checker and fix what it reports:

  ```
  python3 <this skill>/scripts/check_decisions.py .spec-lead
  ```

  It reports any gap in numbering, Index mismatch, bad status, entry missing its source or undo line, and any linked
  sheet that does not exist; it prints `decision logs ok` when there is none.

## Tracker

Each change has `.spec-lead/<change>/tracker.md`, from [../starters/tracker.md](../starters/tracker.md):

- a **state block**, rewritten after every event: leg, workers (agent, model, effort, dispatch, terminal), auto level,
  predicted review level (with its paths and globs) and computed review level, open question sheets, checkpoint tags,
  originated decisions not yet shown at a gate, "promote to W?" marks, next action;
- a **timeline**, appended one line per event (a worker reports, a sheet is answered, a review round ends, a gate
  passes), naming the decision id when there is one.

A fresh coordinator resumes from the tracker alone ([gates.md](gates.md) "Restart at each gate").

## Gate packets

A gate packet shows only what needs the user ([gates.md](gates.md)). A design gate packet
([../starters/gate-design.md](../starters/gate-design.md)) shows the predicted review level and why, the scope,
originated decisions, rejected review findings, risks for apply, and 1-4 questions. A push gate packet
([../starters/gate-push.md](../starters/gate-push.md)) adds, to what review-slices asks for its go-ahead, the
originated decisions since the last gate and the proposed workflow decisions. Derived decisions are not listed: the
packet points to the decision log.

## Promotion to a workflow decision

When a change decision looks valid for all of the project's changes (the same kind recurs across changes), the
coordinator marks it "promote to W?" in the tracker and lists it at the next gate packet. Only after the user agrees
does it append a W entry, with `- Source: <change>#D-<n>`. A W that would loosen an invariant is never recorded
([soul.md](soul.md)).
