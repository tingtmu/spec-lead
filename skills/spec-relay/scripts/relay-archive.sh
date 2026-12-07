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
remote="" branch="" agent=codex model=gpt-6.1-terra effort=medium
timeout=3600 interval=30 grace=300 no_ci_ok=0
while [ $# -gt 0 ]; do
  case $1 in
    --no-ci-ok) no_ci_ok=1; shift; continue ;;
    --remote|--branch|--agent|--model|--effort|--timeout|--interval|--grace)
      [ $# -ge 2 ] && [ -n "$2" ] || die "$1 needs a value" ;;
    *) die "unknown option: $1" ;;
  esac
  case $1 in
    --remote) remote=$2 ;; --branch) branch=$2 ;; --agent) agent=$2 ;; --model) model=$2 ;;
    --effort) effort=$2 ;; --timeout) timeout=$2 ;; --interval) interval=$2 ;; --grace) grace=$2 ;;
  esac
  shift 2
done
for n in "$timeout" "$interval" "$grace"; do
  case $n in ''|*[!0-9]*) die "--timeout, --interval and --grace take whole seconds" ;; esac
done
[ "$interval" -gt 0 ] || die "--interval must be at least 1"
if { [ -n "$remote" ] || [ -n "$branch" ]; } && { [ -z "$remote" ] || [ -z "$branch" ]; }; then
  die "pass --remote and --branch together"
fi
command -v python3 >/dev/null || die "python3 is needed to read Orca's launch receipt"

root=$(git rev-parse --show-toplevel 2>/dev/null) || die "not in a git repository"
cd "$root" || die "cannot enter $root"
full_sha=$(git rev-parse --verify --quiet --end-of-options "$sha^{commit}") || die "unknown commit: $sha"

# Push target: the branch's upstream (remote and merge ref from git config), else the only remote and this branch.
if [ -z "$remote" ]; then
  cur=$(git branch --show-current)
  [ -n "$cur" ] || die "detached HEAD; pass --remote and --branch"
  if remote=$(git config "branch.$cur.remote") && merge=$(git config "branch.$cur.merge"); then
    branch=${merge#refs/heads/}
  elif [ "$(git remote | wc -l)" -eq 1 ]; then
    remote=$(git remote) branch=$cur
  else
    die "cannot tell the push target; pass --remote and --branch"
  fi
fi

# One handoff at a time per repo; the lock goes when this script exits.
lock="$(git rev-parse --git-common-dir)/relay-archive.lock"
mkdir "$lock" 2>/dev/null || die "another relay-archive is running (or a stale $lock: remove it once none runs)"
trap 'rmdir "$lock" 2>/dev/null' EXIT

# owner/repo and host from the remote's push URL (scp-like, https or ssh).
urls=$(git remote get-url --push --all "$remote" 2>/dev/null) || die "unknown remote: $remote"
[ "$(printf '%s\n' "$urls" | wc -l)" -eq 1 ] || die "remote $remote has several push URLs; ask the user which repo's CI counts"
url=$urls
path=${url%.git}
case $path in
  *://*) path=${path#*://}; path=${path#*@}; host=${path%%/*}; path=${path#*/} ;;
  *:*) path=${path#*@}; host=${path%%:*}; path=${path#*:} ;;
  *) die "cannot read owner/repo from $url" ;;
esac
host=${host%%:*}
gh_host=()
[ "$host" = github.com ] || gh_host=(--hostname "$host")
case $path in */*/*|/*|*/) die "cannot read owner/repo from $url" ;; */?*) ;; *) die "cannot read owner/repo from $url" ;; esac

# Prints one of green|red|pending|none; failing checks go to stdout after "red". Returns 4 when unreadable.
# Check runs: every page. Commit statuses: the combined state covers all of them; page 1 names the failing ones.
ci_state() {
  local runs combined
  runs=$(gh api "${gh_host[@]}" --paginate \
    --jq '.check_runs[] | "\(.status)\t\(.conclusion // "-")\t\(.name | gsub("[\t\n\r]"; " "))"' \
    "repos/$path/commits/$full_sha/check-runs") || return 4
  combined=$(gh api "${gh_host[@]}" \
    --jq '"\(.state)\t\(.total_count)", (.statuses[] | select(.state == "failure" or .state == "error")
          | "\(.state)\t\(.context | gsub("[\t\n\r]"; " "))")' \
    "repos/$path/commits/$full_sha/status") || return 4
  local failing="" pending=0 count=0 st concl name sstate stotal
  while IFS=$'\t' read -r st concl name; do
    [ -n "$st" ] || continue
    count=$((count + 1))
    if [ "$st" != completed ]; then pending=1
    else case $concl in success|neutral|skipped) ;; *) failing+="check run $name: $concl"$'\n' ;; esac
    fi
  done <<< "$runs"
  IFS=$'\t' read -r sstate stotal <<< "${combined%%$'\n'*}"
  case $stotal in ''|*[!0-9]*) return 4 ;; esac
  if [ "$stotal" -gt 0 ]; then
    count=$((count + stotal))
    case $sstate in
      success) ;;
      pending) pending=1 ;;
      *) failing+="commit status: $sstate"$'\n'
         [ "$combined" = "${combined#*$'\n'}" ] || failing+="${combined#*$'\n'}"$'\n' ;;
    esac
  fi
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
dirty=$(git status --porcelain --untracked-files=normal) || die "git status failed; nothing started"
[ -z "$dirty" ] || die "worktree has uncommitted or untracked changes; nothing started"

reviews=off
grep -q '^```review-slices' REVIEW.md 2>/dev/null && reviews=review-slices

brief_file="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../briefs/archive.md"
brief=$(cat "$brief_file") || die "cannot read $brief_file"
brief=${brief//"{{change}}"/"$change"}
brief=${brief//"{{repo}}"/"$root"}
brief=${brief//"{{branch}}"/"$branch"}
brief=${brief//"{{remote}}"/"$remote"}
brief=${brief//"{{sha}}"/"$full_sha"}
brief=${brief//"{{ci}}"/"$ci_text"}
brief=${brief//"{{reviews}}"/"$reviews"}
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
print(h if ok and isinstance(h, str) and h.strip() else "")
') || die "cannot read the launch receipt: $receipt"
[ -n "$handle" ] || die "launch not confirmed (prompt not delivered or no handle): $receipt"
echo "archive worker started: $handle ($agent $model $effort), CI: $ci_text"
