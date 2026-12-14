#!/usr/bin/env bash
set -euo pipefail

# Rebase all local feat/* branches onto base, preserving stacking order.
#
# `git rebase --update-refs` (git >= 2.38) rebases a branch *and* any local
# branches stacked on it in a single pass, so no manual parent detection or
# topological ordering is needed.
#
# Branches that mirror upstream pull requests, e.g.
#   git fetch upstream -f pull/3800/head:feat/virtual-outputs
# are rebased like any other feature branch; the fetch may later overwrite
# the local branch with upstream commits, which is fine.

git fetch origin --prune

for feat in $(git for-each-ref --format='%(refname:short)' 'refs/heads/feat/*'); do
  echo "Rebasing $feat onto base..."
  if ! git rebase base --update-refs "$feat"; then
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
