#!/usr/bin/env bash
set -e
mapfile -t FEATURES < <(git for-each-ref --format='%(refname:short)' 'refs/heads/feat/*')

for feat in "${FEATURES[@]}"; do
  echo "Rebasing $feat..."
  git checkout "$feat"
  git rebase base
  git push origin "$feat" --force-with-lease
done
