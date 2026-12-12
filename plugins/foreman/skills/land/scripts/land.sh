#!/bin/sh
# Land the working branch on the main branch: an optional quick check, a push of the branch, a merge commit made
# here (never the host's merge button), a push of the main branch, and the working branch brought level with it.
# usage: land.sh MESSAGE_FILE REVIEWED_COMMIT [-- QUICK_CHECK_COMMAND...]
#   MESSAGE_FILE     the merge commit's message, trailer lines included, kept outside the working tree
#   REVIEWED_COMMIT  the full id of the commit that was reviewed and whose CI run was read. Take it from the
#                    review, not from this checkout: it is what shows that the branch has not moved since.
#   FOREMAN_MAIN     the main branch (default main)
set -eu
usage='usage: land.sh MESSAGE_FILE REVIEWED_COMMIT [-- QUICK_CHECK_COMMAND...]'
[ $# -ge 2 ] || { echo "land: $usage" >&2; exit 2; }
msg=$1
sha=$2
shift 2
case $sha in *[!0-9a-f]*) sha= ;; esac
[ ${#sha} = 40 ] || { echo "land: REVIEWED_COMMIT must be a full commit id. $usage" >&2; exit 2; }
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
at_reviewed() {
  [ "$(git rev-parse HEAD)" = "$sha" ] || {
    echo "land: $branch is at $(git rev-parse --short HEAD), not at the commit reviewed" >&2
    echo "land: have the new head reviewed and its run read first" >&2
    exit 2
  }
}
at_reviewed
# The local main must hold nothing the remote's lacks: a commit left there would be merged and pushed unread.
# FETCH_HEAD, not origin/$main: some checkouts keep no remote-tracking branches.
git fetch -q origin "$main"
if git rev-parse -q --verify "refs/heads/$main" >/dev/null; then
  git merge-base --is-ancestor "refs/heads/$main" FETCH_HEAD || {
    echo "land: the local $main holds commits the remote's $main does not; push them or move them off it first" >&2
    exit 2
  }
fi
stopped() {
  echo "land: stopped on branch $(git rev-parse --abbrev-ref HEAD); $main is not pushed unless a line above says so" >&2
}
trap stopped EXIT
if [ $# -gt 0 ]; then
  echo "land: running the check: $*"
  "$@"
else
  echo "land: no check run (none given after --)"
fi
at_reviewed
git push -q origin "$sha:refs/heads/$branch"
git fetch -q origin "$main"
base=$(git rev-parse --verify 'FETCH_HEAD^{commit}')
git checkout -q "$main" 2>/dev/null || git checkout -q -b "$main" FETCH_HEAD
git merge -q --ff-only FETCH_HEAD
[ "$(git rev-parse HEAD)" = "$base" ] || { echo "land: the local $main is not the remote's $main" >&2; exit 2; }
git merge -q --no-ff "$sha" -F "$msg"
git push -q origin "$main"
echo "land: $main pushed at $(git rev-parse --short HEAD)"
git checkout -q "$branch"
git merge -q --ff-only "$main"
git push -q -u origin "$branch"
trap - EXIT
echo "land: $branch is level with $main. Read the run on $(git rev-parse HEAD) and open what it publishes."
