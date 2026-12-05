# AGENTS.md

Source repo of **spec lead**, a personal agent skill (one user) that carries an OpenSpec change through its legs
with a coordinator and Orca workers. Published as `npx skills add tingtmu/spec-lead`, which ships two skills:
`skills/spec-lead/` (SKILL.md, references/, starters/, scripts/) and its lighter sibling `skills/spec-relay/`
(apply and archive only: the user's session applies, a script hands off to an archive worker; SKILL.md, briefs/,
scripts/). Each skill folder is self-contained: neither links to the other's files.

## Words

`skills/spec-lead/GLOSSARY.md` is binding: use its terms exactly and avoid its _Avoid_ words. Where review-slices
has a term (user, go-ahead, one-way door, review level, review load, review finding, escalation), spec lead uses it
with that meaning. Check a new word against both glossaries before using it. The glossary binds spec-relay too;
spec-relay restates the few words it uses in its own SKILL.md, since it may be installed alone.

## Design rules

- Moderate, sufficient design; no over-engineering. Prefer a rule in prose over a script, a script over a service.
- Both skills are cross-repo. Nothing specific to one project (paths, tools, incident ids, model quirks of one repo)
  goes into `skills/spec-lead/` or `skills/spec-relay/`; for spec lead it belongs in a project's own workflow
  decisions.
- The soul has invariants (no project may loosen them) and defaults (a project may replace them). Keep the two
  visibly separate.
- spec lead depends on openspec, review-slices, Orca orchestration, grilling and openspec-explore; spec-relay on
  openspec, the Orca CLI, `gh`, `python3` and (when a repo uses it) review-slices. Reference them; never copy their content or depend on their
  private internals (for example review-slices script functions).

## Guardrails

- Never push or create remote resources without the user's go-ahead for that push (a brief that names the push
  counts). Never `--no-verify`, never force-push.
- Never write secrets (tokens, keys, SAS `sig=`) anywhere in the repo.
- Never edit installed skill copies under `~/.agents/skills/` or `~/.claude/skills/`; change this repo instead.
- No "done" without shown output: the command, exit code and relevant lines from this session.
- This repo is developed with OpenSpec (`openspec/`). review-slices is not used here (the user's decision): no
  REVIEW.md, no review trailers.
- Commits: Conventional Commits, small and logical, each ending with the committing agent's `Co-Authored-By` line.
