# spec lead

A personal agent skill (one user, published in the open) that carries one OpenSpec change through its legs,
propose, apply and archive, with a coordinator agent and Orca workers. Each leg is reviewed with review-slices, and
the user keeps the decisions that are theirs: the design gate, the go-ahead for each push, and every decision a stop
trigger names. A change's intent comes only from the user: from their own explore or grilling, or stated directly.

Every coordinator decision is written down in the project's `.spec-lead/` folder (question sheets, decision logs,
a tracker), so the user can audit it and a fresh coordinator can resume after `/clear`.

## Install

```
npx skills add tingtmu/spec-lead
```

## Usage

In a repo that uses OpenSpec and review-slices:

```
/spec-lead <change> [auto-low|auto-medium|auto-high] [intent…]
```

The intent comes from you: save an explore or grilling outcome to `.spec-lead/<change>/explore.md`, write the
proposal, or state the intent after the arguments or when the coordinator asks for it. The coordinator saves stated
intent verbatim, and stops to suggest explore or grilling when it is too unclear to propose from.

The coordinator starts or resumes the change at the leg its state shows, and stops at its gates. Before ending a
session it checks the decision logs:

```
python3 <installed skill folder>/scripts/check_decisions.py .spec-lead
```

## Auto levels

| Level | The coordinator decides on its own | Design gate |
|---|---|---|
| `auto-low` | nothing: every decision goes to the user | always |
| `auto-medium` (default) | derived decisions: those it can quote from a user decision, a spec or the design | always |
| `auto-high` | also originated decisions behind a two-way door, notifying the user of each at once | only when the predicted review level is Critical |

At every level: two push gates, each pushed only on the user's go-ahead; archive only after the first push's remote
checks are green; and the stop triggers (a one-way door, a scope change, a contradiction of a user decision, a
Critical or escalated review).

## Dependencies

spec lead references these and never copies them; it checks for them before the first leg and names what is missing.

| Dependency | Source |
|---|---|
| OpenSpec CLI and skills (propose, apply, archive, explore) | [Fission-AI/OpenSpec](https://github.com/Fission-AI/OpenSpec) |
| review-slices, set up in the repo (REVIEW.md) | [tingtmu/review-slices](https://github.com/tingtmu/review-slices) |
| Orca orchestration | [stablyai/orca](https://github.com/stablyai/orca) |
| grilling | [mattpocock/skills](https://github.com/mattpocock/skills) |

## Layout

`skills/spec-lead/`: `SKILL.md` (entry), `GLOSSARY.md` (the words), `references/` (soul, legs, gates, records),
`starters/` (briefs, question sheet, decision entry, tracker, gate packets), `scripts/` (decision-log checker).

```
skills/spec-lead/
├── SKILL.md
├── GLOSSARY.md
├── references/
│   ├── soul.md
│   ├── legs.md
│   ├── gates.md
│   └── records.md
├── starters/
│   ├── brief-propose.md
│   ├── brief-apply.md
│   ├── brief-archive.md
│   ├── question-sheet.md
│   ├── decision-entry.md
│   ├── tracker.md
│   ├── gate-design.md
│   └── gate-push.md
└── scripts/
    ├── check_decisions.py
    └── test_check_decisions.py
```
