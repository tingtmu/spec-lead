#!/usr/bin/env bash
# relay-archive.sh: wait for the pushed SHA's remote checks, then start the archive worker in this worktree.
#
# Usage: relay-archive.sh <change> <sha> [--remote <r>] [--branch <b>] [--agent <id>] [--model <id>]
#          [--effort <level>] [--timeout <s>] [--interval <s>] [--grace <s>] [--no-ci-ok]
#
# Exit codes:
#   0  checks green (or none, with --no-ci-ok) and the archive worker started; prints its handle
#   1  a check is red; prints the failing checks; nothing started
#   2  no check reported after the grace period; nothing started (rerun with --no-ci-ok on the user's word)
#   3  checks still pending at the timeout; nothing started
#   4  bad arguments, unreadable CI, HEAD moved, dirty worktree, or the launch was not confirmed
set -uo pipefail

die() { echo "relay-archive: $*" >&2; exit 4; }

[ $# -ge 2 ] || die "usage: relay-archive.sh <change> <sha> [options]"
change=$1 sha=$2
shift 2
remote="" branch="" agent=codex model=gpt-6.2-sol effort=medium
timeout=3600 interval=30 grace=300 no_ci_ok=0
while [ $# -gt 0 ]; do
  case $1 in
    --remote) remote=${2:?}; shift 2 ;;
    --branch) branch=${2:?}; shift 2 ;;
    --agent) agent=${2:?}; shift 2 ;;
    --model) model=${2:?}; shift 2 ;;
    --effort) effort=${2:?}; shift 2 ;;
    --timeout) timeout=${2:?}; shift 2 ;;
    --interval) interval=${2:?}; shift 2 ;;
    --grace) grace=${2:?}; shift 2 ;;
    --no-ci-ok) no_ci_ok=1; shift ;;
    *) die "unknown option: $1" ;;
  esac
done

root=$(git rev-parse --show-toplevel 2>/dev/null) || die "not in a git repository"
cd "$root" || die "cannot enter $root"
full_sha=$(git rev-parse --verify --quiet "$sha^{commit}") || die "unknown commit: $sha"

# Push target: the upstream, else the only remote and the current branch.
if [ -z "$remote" ] || [ -z "$branch" ]; then
  if up=$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null); then
    remote=${remote:-${up%%/*}} branch=${branch:-${up#*/}}
  elif [ "$(git remote | wc -l)" -eq 1 ]; then
    remote=${remote:-$(git remote)} branch=${branch:-$(git branch --show-current)}
  else
    die "cannot tell the push target; pass --remote and --branch"
  fi
fi
[ -n "$branch" ] || die "detached HEAD; pass --branch"

# owner/repo and host from the remote URL (scp-like, https or ssh).
url=$(git remote get-url "$remote" 2>/dev/null) || die "unknown remote: $remote"
path=${url%.git}
case $path in
  *://*) path=${path#*://}; path=${path#*@}; host=${path%%/*}; path=${path#*/} ;;
  *:*) path=${path#*@}; host=${path%%:*}; path=${path#*:} ;;
  *) die "cannot read owner/repo from $url" ;;
esac
host=${host%%:*}
gh_host=()
[ "$host" = github.com ] || gh_host=(--hostname "$host")

# Prints one of green|red|pending|none; failing checks go to stdout after "red". Returns 4 when unreadable.
ci_state() {
  local runs statuses
  runs=$(gh api "${gh_host[@]}" --paginate \
    --jq '.check_runs[] | "\(.name)\t\(.status)\t\(.conclusion // "")"' \
    "repos/$path/commits/$full_sha/check-runs") || return 4
  statuses=$(gh api "${gh_host[@]}" \
    --jq '.statuses[] | "\(.context)\t\(.state)"' \
    "repos/$path/commits/$full_sha/status") || return 4
  local failing="" pending=0 count=0 name st concl
  while IFS=$'\t' read -r name st concl; do
    [ -n "$name" ] || continue
    count=$((count + 1))
    if [ "$st" != completed ]; then pending=1
    else case $concl in success|neutral|skipped) ;; *) failing+="check-run $name: $concl"$'\n' ;; esac
    fi
  done <<< "$runs"
  while IFS=$'\t' read -r name st; do
    [ -n "$name" ] || continue
    count=$((count + 1))
    case $st in success) ;; pending) pending=1 ;; *) failing+="status $name: $st"$'\n' ;; esac
  done <<< "$statuses"
  if [ -n "$failing" ]; then printf 'red\n%s' "$failing"
  elif [ "$count" -eq 0 ]; then echo none
  elif [ "$pending" -eq 1 ]; then echo pending
  else echo green
  fi
}

start=$SECONDS
ci_text=""
while :; do
  out=$(ci_state) || die "cannot read checks for $full_sha on $host/$path (gh failed)"
  state=${out%%$'\n'*}
  elapsed=$((SECONDS - start))
  case $state in
    green) ci_text="all remote checks green"; break ;;
    red) echo "red checks for $full_sha:"; printf '%s\n' "${out#*$'\n'}"; exit 1 ;;
    none)
      if [ "$no_ci_ok" -eq 1 ]; then ci_text="no check reported, archive approved by the user"; break; fi
      if [ "$elapsed" -ge "$grace" ]; then echo "no check reported for $full_sha after ${grace}s"; exit 2; fi ;;
    pending) ;;
  esac
  if [ "$elapsed" -ge "$timeout" ]; then echo "checks for $full_sha still pending after ${timeout}s"; exit 3; fi
  sleep "$interval"
done

# Launch guard: the worktree must still be the pushed SHA, clean.
[ "$(git rev-parse HEAD)" = "$full_sha" ] || die "HEAD moved from $full_sha; nothing started"
[ -z "$(git status --porcelain)" ] || die "worktree has uncommitted changes; nothing started"

reviews=off
grep -q '^```review-slices' REVIEW.md 2>/dev/null && reviews=review-slices

brief_file="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../briefs/archive.md"
brief=$(cat "$brief_file") || die "cannot read $brief_file"
brief=${brief//"{{change}}"/$change}
brief=${brief//"{{repo}}"/$root}
brief=${brief//"{{branch}}"/$branch}
brief=${brief//"{{remote}}"/$remote}
brief=${brief//"{{sha}}"/$full_sha}
brief=${brief//"{{ci}}"/$ci_text}
brief=${brief//"{{reviews}}"/$reviews}
case $brief in *"{{"*) die "unfilled placeholder in $brief_file" ;; esac

# Orca executable, as the orca-cli skill resolves it.
if [ -n "${ORCA_CLI_COMMAND:-}" ]; then orca=$ORCA_CLI_COMMAND
elif [ -n "${ORCA_DEV_REPO_ROOT:-}" ]; then orca=orca-dev
elif [ "$(uname -s)" = Linux ] && [ -z "${ORCA_TERMINAL_HANDLE:-}" ]; then orca=orca-ide
else orca=orca
fi

receipt=$("$orca" agent launch --agent "$agent" --model "$model" --effort "$effort" --prompt "$brief" --json) \
  || die "orca agent launch failed: $receipt"
handle=$(printf '%s' "$receipt" | python3 -c '
import json, sys
r = json.load(sys.stdin)
l = (r.get("result") or {})
l = l.get("launch") or l
ok = r.get("ok") and (l.get("prompt") or {}).get("outcome") in ("journaled", "handed-to-terminal")
h = (l.get("outcome") or {}).get("handle")
print(h if ok and h else "")
') || die "cannot read the launch receipt: $receipt"
[ -n "$handle" ] || die "launch not confirmed (prompt not delivered or no handle): $receipt"
echo "archive worker started: $handle ($agent $model $effort), CI: $ci_text"
