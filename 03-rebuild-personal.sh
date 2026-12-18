#!/usr/bin/env bash
set -e

mapfile -t FEATURES < <(git for-each-ref --format='%(refname:short)' 'refs/heads/feat/*')

git checkout personal
git reset --hard base

if [ ${#FEATURES[@]} -gt 0 ]; then
  git merge --no-edit "${FEATURES[@]}"
fi

MAIN_HASH=$(git rev-parse --short main)
TAG="personal-main@${MAIN_HASH}"
if [ ${#FEATURES[@]} -gt 0 ]; then
  # Hash of the sorted feature branch names, so the tag only changes when
  # branches are added/removed (regardless of their content)
  FEAT_HASH=$(git for-each-ref --format='%(refname:short)' 'refs/heads/feat/*' | sort | git hash-object --stdin | cut -c1-8)
  TAG="${TAG}-feat#${FEAT_HASH}"
fi

git tag -f -m "" "$TAG"

git push origin personal --force-with-lease
git push origin "refs/tags/${TAG}" --force
