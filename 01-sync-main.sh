#!/usr/bin/env bash
set -e

# Usage: 01-sync-main.sh [MAIN_REF]
#
# MAIN_REF defaults to upstream/main. Pass a specific commit (e.g. a hash or
# tag) to pin main there instead, e.g. when testing a regression against an
# older niri release.

MAIN_REF=${1:-upstream/main}

git checkout main
git fetch upstream
git reset --hard "$MAIN_REF"
git push origin main --force-with-lease

git checkout base
# Drop commits from the *previous* main that aren't in the new one (e.g. when
# pinning main to an older commit): replay only base's own commits, which are
# everything after the merge-base of base and the previous origin/main.
PREV_MAIN=$(git merge-base base origin/main 2>/dev/null || true)
if [ -n "$PREV_MAIN" ]; then
  git rebase --onto main "$PREV_MAIN" base
else
  git rebase main
fi
git push origin base --force-with-lease
