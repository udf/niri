#!/usr/bin/env bash
set -euo pipefail

# Rebase all local feat/* branches onto base.
#
# - No --update-refs: it would rewrite refs inside the replay range, moving
#   base and coupling branches together.
# - Upstream defaults to merge-base(tip, origin/main), so commits that came
#   from main are dropped even when main is pinned to an older commit.
# - Stacked branches (based on another feat/* branch) are rebased onto their
#   parent, so only their own commits are replayed. If the parent is missing
#   locally it is fetched from origin first; otherwise the branch falls back
#   to a plain rebase onto base.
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

# Snapshot tips before rewriting anything, so detection stays valid even
# after earlier iterations of this script have moved some branches.
declare -A TIP
for feat in "${ORDERED[@]}"; do
  TIP[$feat]=$(git rev-parse "$feat")
done

# A branch is stacked when another feat/* branch is an ancestor of it
# (i.e. it was created on top of that branch). The parent is the newest
# such ancestor.
declare -A PARENT
for feat in "${ORDERED[@]}"; do
  parent=
  for other in "${ORDERED[@]}"; do
    [ "$other" = "$feat" ] && continue
    if git merge-base --is-ancestor "${TIP[$other]}" "${TIP[$feat]}"; then
      # Keep the newest ancestor (closest to the branch tip).
      if [ -z "$parent" ] ||
        git merge-base --is-ancestor "${TIP[$parent]}" "${TIP[$other]}"; then
        parent=$other
      fi
    fi
  done
  PARENT[$feat]=$parent
done

echo "Branches to rebase:"
for feat in "${ORDERED[@]}"; do
  parent=${PARENT[$feat]}
  if [ -n "$parent" ]; then
    echo "  $feat (stacked on $parent)"
  else
    echo "  $feat (onto base)"
  fi
done

for feat in "${ORDERED[@]}"; do
  parent=${PARENT[$feat]}
  if [ -n "$parent" ] && ! git show-ref --verify --quiet "refs/heads/$parent"; then
    # Parent may exist only on origin (not fetched locally yet).
    git fetch origin "$parent:refs/remotes/origin/$parent" 2>/dev/null || true
    if git show-ref --verify --quiet "refs/remotes/origin/$parent"; then
      git branch "$parent" "origin/$parent"
    else
      parent=
    fi
  fi
  onto=
  if [ -n "$parent" ]; then
    # Stacked: replay only this branch's own commits onto the rebased parent.
    # The parent's tip (as snapshotted before this run) is the merge-base.
    echo "Rebasing $feat onto $parent (stacked)..."
    onto_target=$parent
    onto=${TIP[$parent]}
  else
    echo "Rebasing $feat onto base..."
    upstream="$UPSTREAM_REF"
    if [ -z "$upstream" ]; then
      upstream=$(git merge-base "$feat" origin/main) || upstream=
    fi
    if [ -n "$upstream" ]; then
      onto_target=base
      onto=$upstream
    else
      onto_target=
    fi
  fi
  if [ -n "$onto_target" ]; then
    rebase_args=(rebase --onto "$onto_target" "$onto")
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
