# Tracker: <change>

Orca Run: <run id>. Coordinator terminal: <handle>.
Decisions: ./DECISIONS.md (change) and ../WORKFLOW-DECISIONS.md (workflow).

## State (rewritten after every event)

- Leg: <propose | proposal review | design gate | apply | apply review | first push gate | remote checks | archive |
  archive review | second push gate | closed>
- Auto level: <auto-low | auto-medium | auto-high> (<given by user | W-<n> | soul default>)
- Predicted review level: <level | unavailable> (pass <1|2>; paths: <paths>; globs: <globs>)
- Computed review level: <level from review-slices status | not yet>; load: <load>; round: <n>
- Workers: <leg> = <agent model effort>, dispatch <id>, task <id>, terminal <handle>, kept open <yes|no>
- Open question sheets: <Q-<n> paths | none>
- Originated decisions not yet shown at a gate: <D-<n> | none>
- Promote to W?: <D-<n>: why | none>
- Checkpoint tags: <spec-lead/<change>/<boundary> | none>
- Next action: <one action>

## Timeline (appended, one line per event)

- <yyyy-mm-dd hh:mm> <event> (<D-<n> | Q-<n> | none>)
