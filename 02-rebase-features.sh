#!/usr/bin/env bash
set -euo pipefail

# Rebase all local feat/* branches onto base.
#
# - No --update-refs: it would rewrite refs inside the replay range, moving
#   base and coupling branches together.
# - Upstream defaults to merge-base(tip, origin/main), so commits that came
#   from main are dropped even when main is pinned to an older commit.
# - Branches are rebased in stack order (ancestors first), so a stacked branch
#   whose lower branch was already rebased replays without conflicts.
# - Branches mirroring upstream PRs are rebased like any other; a later fetch
#   may overwrite the local branch, which is fine.
#
# Usage: 02-rebase-features.sh [UPSTREAM_REF]   # override auto-detected upstream

git fetch origin --prune

UPSTREAM_REF=${1:-}

# Stack order: git log lists commits newest-first, so reversing gives
# ancestors before descendants. Unrelated branches keep a stable order.
mapfile -t ORDERED < <(
  git log --format='%H' --reverse --branches='feat/*' |
    while read -r c; do
      git for-each-ref --points-at="$c" --format='%(refname:short)' 'refs/heads/feat/*'
    done |
    awk '!seen[$0]++'
)

for feat in "${ORDERED[@]}"; do
  echo "Rebasing $feat onto base..."
  upstream="$UPSTREAM_REF"
  if [ -z "$upstream" ]; then
    upstream=$(git merge-base "$feat" origin/main) || upstream=
  fi
  if [ -n "$upstream" ]; then
    rebase_args=(rebase --onto base "$upstream")
  else
    rebase_args=(rebase)
  fi
  if ! git "${rebase_args[@]}" "$feat"; then
    echo >&2
    echo "error: rebase of $feat hit a conflict." >&2
    echo "Resolve the conflicts, then run:" >&2
    echo "  git rebase --continue" >&2
    echo "or abort with:" >&2
    echo "  git rebase --abort" >&2
    echo "Then rerun this script." >&2
    exit 1
  fi
  git push origin "$feat" --force-with-lease
done
