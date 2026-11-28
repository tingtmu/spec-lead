# Proposal

## Why

spec lead starts a change only from an explore record or a proposal, and the explore record is defined as the outcome
of the user's explore or grilling session. In OpenSpec, going straight to propose is common when the need is clear,
so today the user must either run propose outside spec lead or write a token `explore.md` to pass the entry check.
What the rule protects is that a change's intent comes from the user and the coordinator never invents it; explore is
only one way to state that intent.

## What Changes

- The explore record (`.spec-lead/<change>/explore.md`, name kept) is redefined as the user's intent for the change,
  from an explore or grilling session **or stated directly** by the user.
- The user may state the intent in the invocation (`/spec-lead <change> [auto-level] [intent…]`) or in the
  conversation after the coordinator stops for missing intent. The coordinator writes it to `explore.md` verbatim,
  marked as the user's words with the date, adding or rewording nothing, then goes on to the propose leg.
- When the stated intent is too unclear to propose without inventing requirements, the coordinator stops and suggests
  explore or grilling; it does not interview the user itself.
- Intake applies only to a change with neither an explore record nor a proposal; clarity is checked before anything
  is written, and the state is re-read before saving a later message.
- During propose, a requirement the explore record does not state or imply goes to the user as a change of scope at
  every auto level.
- Intent given when `explore.md` already exists does not overwrite it: it is a change of scope, so the coordinator
  stops (stop trigger 2).
- SKILL.md gains a usage hint: at the end of explore or grilling the user may save the outcome to
  `.spec-lead/<change>/explore.md`. openspec-explore and grilling stay unaware of spec lead.
- Soul invariant #4 keeps its core (the coordinator never runs explore or grilling and never invents intent) and drops
  "intent only via explore".

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `change-lifecycle`: "Explore and grilling stay with the user" accepts a directly stated intent, saved verbatim, and
  says when the coordinator stops.

## Impact

- `skills/spec-lead/SKILL.md` (invocation, entry table, explore section), `references/soul.md` (invariant #4),
  `references/records.md` (folder tree), `GLOSSARY.md` (new **Explore record** term), `README.md`.
- `starters/brief-propose.md` (a requirement beyond the explore record is a change of scope). No script changes.
