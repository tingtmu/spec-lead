## 1. Wait for worker answers

- [x] 1.1 Update the worker briefs and coordinator instructions for both skills. Verify with `git diff --check` and `openspec validate wait-for-worker-answers --strict`.
- [x] 1.2 Exercise a delayed answer in an isolated Orca run for each skill. Verify the worker waits through the automatic notice and resumes after the answer. Exercise relay's dispatch follow-up.

Both workers waited through the automatic notice and printed `REVIEW_MARKER B` after the answer. Dispatch follow-up delivered B in the relay run. An additional Codex run accepted the original `reply` after turn end, so the closed-question error itself was not reproduced.
