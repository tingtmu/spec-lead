# AGENTS.md

Source repo of **spec lead**, a personal agent skill (one user) that carries an OpenSpec change through its legs
with a coordinator and Orca workers. Published as `npx skills add tingtmu/spec-lead`; the skill lives in
`skills/spec-lead/` (SKILL.md, references/, starters/, scripts/).

## Words

`skills/spec-lead/GLOSSARY.md` is binding: use its terms exactly and avoid its _Avoid_ words. Where review-slices
has a term (user, go-ahead, one-way door, review level, review load, review finding, escalation), spec lead uses it
with that meaning. Check a new word against both glossaries before using it.

## Design rules

- Moderate, sufficient design; no over-engineering. Prefer a rule in prose over a script, a script over a service.
- The skill is cross-repo. Nothing specific to one project (paths, tools, incident ids, model quirks of one repo)
  goes into `skills/spec-lead/`; that belongs in a project's own workflow decisions.
- The soul has invariants (no project may loosen them) and defaults (a project may replace them). Keep the two
  visibly separate.
- spec lead depends on openspec, review-slices, Orca orchestration, grilling and openspec-explore. Reference them;
  never copy their content or depend on their private internals (for example review-slices script functions).
- `orchestration/` is the gitignored pilot from another repo: read it for ideas, never commit it, never copy its
  project-specific details.

## Guardrails

- Never push or create remote resources without the user's go-ahead for that push (a brief that names the push
  counts). Never `--no-verify`, never force-push.
- Never write secrets (tokens, keys, SAS `sig=`) anywhere in the repo.
- Never edit installed skill copies under `~/.agents/skills/` or `~/.claude/skills/`; change this repo instead.
- No "done" without shown output: the command, exit code and relevant lines from this session.
- This repo is developed with OpenSpec (`openspec/`). review-slices is not used here (the user's decision): no
  REVIEW.md, no review trailers.
- Commits: Conventional Commits, small and logical, each ending with the committing agent's `Co-Authored-By` line.
