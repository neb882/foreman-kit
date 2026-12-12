#!/bin/sh
# Land the working branch on the main branch: an optional quick check, a push of the branch, a merge commit made
# here (never the host's merge button), a push of the main branch, and the working branch brought level with it.
# usage: land.sh MESSAGE_FILE [-- QUICK_CHECK_COMMAND...]
#   MESSAGE_FILE   the merge commit's message, trailer lines included, kept outside the working tree
#   FOREMAN_MAIN   the main branch (default main)
set -eu
usage='usage: land.sh MESSAGE_FILE [-- QUICK_CHECK_COMMAND...]'
[ $# -ge 1 ] || { echo "land: $usage" >&2; exit 2; }
msg=$1
shift
if [ $# -gt 0 ]; then
  [ "$1" = -- ] || { echo "land: $usage" >&2; exit 2; }
  shift
fi
main=${FOREMAN_MAIN:-main}
[ -s "$msg" ] || { echo "land: $msg is missing or empty" >&2; exit 2; }
branch=$(git rev-parse --abbrev-ref HEAD)
[ "$branch" != HEAD ] || { echo "land: run it from the working branch, not a detached head" >&2; exit 2; }
[ "$branch" != "$main" ] || { echo "land: run it from the working branch, not $main" >&2; exit 2; }
[ -z "$(git status --porcelain)" ] || { echo "land: commit or put away the changes in the tree first" >&2; exit 2; }
trap 'echo "land: stopped on branch $(git rev-parse --abbrev-ref HEAD); $main is not pushed unless a line above says so" >&2' EXIT
if [ $# -gt 0 ]; then
  echo "land: running the check: $*"
  "$@"
else
  echo "land: no check run (none given after --)"
fi
git push -q -u origin "$branch"
# FETCH_HEAD, not origin/$main: some checkouts keep no remote-tracking branches.
git fetch -q origin "$main"
git checkout -q "$main" 2>/dev/null || git checkout -q -b "$main" FETCH_HEAD
git merge -q --ff-only FETCH_HEAD
git merge -q --no-ff "$branch" -F "$msg"
git push -q origin "$main"
echo "land: $main pushed at $(git rev-parse --short HEAD)"
git checkout -q "$branch"
git merge -q --ff-only "$main"
git push -q origin "$branch"
trap - EXIT
echo "land: $branch is level with $main. Read the run on $(git rev-parse HEAD) and open what it publishes."
