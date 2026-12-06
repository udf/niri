#!/usr/bin/env bash
set -e

git checkout main
git fetch upstream
git reset --hard upstream/main
git push origin main --force-with-lease
