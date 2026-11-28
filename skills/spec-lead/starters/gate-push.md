# Push gate <1 | 2>: <change>

Push: <branch> to <remote>, commits <base>..<head>. Auto level <level>.

## What review-slices asks for its go-ahead

<paste what review-slices requires before a push: the commits, review level, load and rounds, anything unreviewed,
the suite's pass stamp, and the `status` output it names>

## Originated decisions since the last gate

- <D-<n>: choice, door, sheet path> (or "none")

## Proposed workflow decisions

- <promote to W?: D-<n>, the rule it would become, why it holds for every change here> (or "none")

## Go-ahead

Push only on the user's go-ahead for this push. <After push 1: the archive leg waits for every remote check to be
green.>

Derived decisions are not listed here: see ./DECISIONS.md.
