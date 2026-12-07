#!/usr/bin/env bash
set -e

mapfile -t FEATURES < <(git for-each-ref --format='%(refname:short)' 'refs/heads/feat/*')

git checkout personal
git reset --hard base

if [ ${#FEATURES[@]} -gt 0 ]; then
  git merge --no-edit "${FEATURES[@]}"
fi

git push origin personal --force-with-lease
