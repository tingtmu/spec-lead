# spec lead

A personal agent skill (one user, published in the open) that carries one OpenSpec change through its legs,
propose, apply and archive, with a coordinator agent and Orca workers. Each leg is reviewed with review-slices, and
the user keeps the decisions that are theirs: the design gate, the go-ahead for each push, and every decision a stop
trigger names. A change's intent comes only from the user: from their own explore or grilling, or stated directly.

Every coordinator decision is written down in the project's `.spec-lead/` folder (question sheets, decision logs,
a tracker), so the user can audit it and a fresh coordinator can resume after `/clear`.

The repo also ships a lighter sibling, **spec relay** (`/spec-relay`), for apply and archive only, with no
coordinator: your session applies, and a script hands off to an archive worker. See [spec relay](#spec-relay).

## Workflow

One change moves through three legs — propose, apply and archive — each done by an Orca worker from a brief and
reviewed with review-slices. The coordinator carries the change between legs; you hold the design gate and both push
gates.

```mermaid
%%{init: {"flowchart": {"nodeSpacing": 28, "rankSpacing": 32}}}%%
flowchart TD
    START(["User: /spec-lead &lt;change&gt; [auto level] [intent]"]) --> PRE{"Preflight OK?"}
    PRE -- "no" --> STOP1["Stop: name each missing dependency"]
    PRE -- "yes" --> STATE["Read state; resume at the leg it shows"]

    STATE --> INTENT{"Explore record<br/>or proposal?"}
    INTENT -- "no, unclear" --> STOP2["Stop: ask for intent,<br/>or suggest explore / grilling"]
    INTENT -- "no, clear" --> SAVE["Save intent verbatim<br/>to explore.md"]
    INTENT -- "yes" --> PRED1["Predict review level"]
    SAVE --> PRED1

    PRED1 --> P_WORKER

    subgraph PROPOSE["Propose leg"]
        P_WORKER["Propose worker"] --> P_REVIEW["Proposal review"]
        P_REVIEW -- "findings" --> P_WORKER
    end

    P_REVIEW -- "converged" --> PRED2["Predict review level (pass 2)"]
    PRED2 --> DESIGN{"Design gate due?"}
    DESIGN -- "no" --> A_WORKER
    DESIGN -- "yes" --> GATE1["Design gate: user decides"]
    GATE1 -- "approved" --> A_WORKER
    GATE1 -- "changes requested" --> P_WORKER

    subgraph APPLY["Apply leg"]
        A_WORKER["Apply worker"] --> A_REVIEW["Apply review"]
        A_REVIEW -- "findings" --> A_WORKER
    end

    A_REVIEW -- "converged" --> SUITE1["Suite run"]
    SUITE1 --> GATE2["Push gate 1: go-ahead?"]
    GATE2 -- "no" --> STOP3["No push; wait"]
    GATE2 -- "yes" --> PUSH1["Push proposal + apply work"]
    PUSH1 --> CI{"Remote checks green?"}
    CI -- "no" --> STOP4["Stop: report the failure"]
    CI -- "yes" --> ARCH_WORKER

    subgraph ARCHIVE["Archive leg"]
        ARCH_WORKER["Archive worker"] --> AR_REVIEW["Archive review"]
        AR_REVIEW -- "findings" --> ARCH_WORKER
    end

    AR_REVIEW -- "converged" --> SUITE2["Suite run"]
    SUITE2 --> GATE3["Push gate 2: go-ahead?"]
    GATE3 -- "no" --> STOP5["No push; wait"]
    GATE3 -- "yes" --> PUSH2["Push archive"] --> DONE(["Change closed"])

    STATE -. "checked at every step" .-> TRIG["Stop triggers at every auto level:<br/>one-way door ahead · scope change ·<br/>answer contradicting a user decision ·<br/>Critical or escalated review"]

    classDef worker fill:#e3f2fd,stroke:#1565c0
    classDef review fill:#e8f5e9,stroke:#2e7d32
    classDef gate fill:#fff8e1,stroke:#b8860b,stroke-width:2px
    classDef stop fill:#ffebee,stroke:#b00020
    classDef done fill:#e0f2f1,stroke:#00695c,stroke-width:2px

    class P_WORKER,A_WORKER,ARCH_WORKER worker
    class P_REVIEW,A_REVIEW,AR_REVIEW review
    class GATE1,GATE2,GATE3 gate
    class STOP1,STOP2,STOP3,STOP4,STOP5,TRIG stop
    class DONE done
```

The diagram shows a change end to end; a later `/spec-lead <change>` resumes at the leg the state shows. Workers run
the leg's OpenSpec skill (`openspec-propose`, `openspec-apply-change`, `openspec-archive-change`), and each review
follows the review level and load review-slices computes. At each leg boundary the coordinator creates a local
checkpoint tag (`proposal-reviewed`, `apply-reviewed`, `archive-reviewed`). Stop triggers interrupt the flow at any
point, whatever the auto level.

## Install

```
npx skills add tingtmu/spec-lead
```

This offers both skills, `spec-lead` and `spec-relay`; install either or both. Each is self-contained.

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

## spec relay

Use spec relay instead of spec lead when you have finished explore (if needed) and committed the proposal yourself,
since those need you most, and want apply and archive carried with as few tokens as possible. There is **no
coordinator** and no relay records: no `.spec-lead/` folder, question sheets, decision logs, tracker or gate
packets. You run it in your own agent session, which applies the change and asks you directly; a script connects
the legs.

```
/spec-relay <change>
```

- **Starts only from a committed proposal.** Planning artifacts must be done and committed; otherwise it says to
  finish propose first.
- **Apply in your session**, then push gate 1: it shows the commits and Verify output and pushes on your go-ahead.
- **CI handoff by script.** `scripts/relay-archive.sh` waits up to 60 minutes for the pushed SHA's GitHub checks; on
  green it starts a Codex archive worker (gpt-6.1-terra, medium) in the same worktree with `orca agent launch`. You
  switch to its tab; it asks you directly and holds push gate 2. Red CI → your session fixes on your word and goes
  back to push gate 1. No checks → it asks you.
- **Resume from the repo**: a new `/spec-relay <change>` continues open tasks, opens a push gate, or reruns the
  handoff; it asks you whether an archive worker is already running before starting one.
- **Reviews** follow REVIEW.md: with a review-slices block each leg reviews its own work; without one, none.
- **Archive syncs** delta specs, asking you only when a capability is sync-blocked, the archive folder exists,
  tasks are incomplete, strict validation fails, or the archive skill stops anywhere else.

Dependencies: OpenSpec CLI with its apply and archive skills, the Orca CLI, `gh`, `python3`, and review-slices when
the repo uses it.

## Dependencies

spec lead references these and never copies them; it checks for them before the first leg and names what is missing.

| Dependency | Source |
|---|---|
| OpenSpec CLI and skills (propose, apply, archive, explore) | [Fission-AI/OpenSpec](https://github.com/Fission-AI/OpenSpec) |
| review-slices, set up in the repo (REVIEW.md) | [tingtmu/review-slices](https://github.com/tingtmu/review-slices) |
| Orca orchestration | [stablyai/orca](https://github.com/stablyai/orca) |
| grilling | [mattpocock/skills](https://github.com/mattpocock/skills) |

## Layout

`skills/spec-relay/`: `SKILL.md` (the whole flow), `briefs/` (archive), `scripts/` (CI handoff), `agents/`.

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

```
skills/spec-relay/
├── SKILL.md
├── briefs/
│   └── archive.md
├── scripts/
│   └── relay-archive.sh
└── agents/
    └── openai.yaml
```
