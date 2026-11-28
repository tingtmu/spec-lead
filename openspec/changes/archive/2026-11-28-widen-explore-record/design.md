# Design

## Context

See proposal.md - Why. The entry rule lives in four places that must agree: SKILL.md (entry table and the "Explore and
grilling stay with the user" section), soul invariant #4, records.md (folder tree) and the change-lifecycle spec.

## Goals / Non-Goals

**Goals:**
- One entry artifact, `explore.md`, whatever produced the intent, so the propose brief, legs.md's first prediction pass
  and resume from the tracker stay unchanged.
- The coordinator only transcribes; every word of the intent stays the user's.

**Non-Goals:**
- No change to openspec-explore or grilling, and no hand-off protocol from them to spec lead.
- No coordinator-run interview about requirements (that is grilling, which stays with the user).

## Decisions

- **Keep the name "explore record".** It already covers explore and grilling outcomes; a direct statement is the same
  thing without the session. Renaming (for example "intent record") would touch every reference for little gain. The
  glossary defines it explicitly so the wider meaning is binding.
- **Save direct intent to the file, not only to the tracker.** A fresh coordinator and the propose worker read
  `explore.md`; a quote in the timeline alone would split the source. The file starts with a
  `Source: user's words, <yyyy-mm-dd>` line, then the text as given.
- **Two ways to state it, both valid:** free text after the invocation's arguments, or a message after the coordinator
  stops for missing intent. Intake applies only to a change with neither an explore record nor a proposal, and the
  coordinator re-reads the state before saving a later message (a proposal may have appeared meanwhile).
- **Clarity is checked before anything is written.** If the text leaves requirements a worker would have to invent,
  the coordinator writes nothing and suggests explore or grilling; so a follow-up clarification is not mistaken for a
  scope change against a half-saved record.
- **"Never invents intent" holds past entry.** During propose, a requirement the explore record does not state or
  imply is a change of scope (stop trigger 2) at every auto level, `auto-high` included; choices within the stated
  intent stay ordinary derived or originated decisions. The propose brief says this to the worker.
- **Existing record wins.** New intent for a change with a record is a scope change (stop trigger 2), never an
  overwrite.
- **Invariant #4 stays an invariant.** Its core is unchanged; only "intent only via explore" goes. A project may still
  tighten it (for example require an explore session) through a workflow decision.

## Risks / Trade-offs

- [A terse invocation is taken as enough intent] → the "too unclear" stop, and the proposal's review and design gate
  still follow.
- [Parsing the auto level vs intent text in the invocation] → the auto level is only one of three fixed tokens right
  after `<change>`; everything after is intent.
