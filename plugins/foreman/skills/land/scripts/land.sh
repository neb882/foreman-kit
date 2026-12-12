#!/bin/sh
# Land the working branch on the main branch: an optional quick check, a push of the branch, a question to the host
# about the CI run on the reviewed commit, a merge commit made here (never the host's merge button), a push of the
# main branch, and the working branch brought level with it. The reviewed commit must already hold the remote's
# main branch, so the files that land are exactly the files that were reviewed and run. The merge is made in a
# spare worktree: this checkout stays on the working branch throughout, and a merge commit that is not made or a
# push that is refused changes nothing here.
# usage: land.sh MESSAGE_FILE REVIEWED_COMMIT [-- QUICK_CHECK_COMMAND...]
#   MESSAGE_FILE      the merge commit's message, trailer lines included, kept outside the working tree
#   REVIEWED_COMMIT   the full id of the commit that was reviewed and whose CI run was read. Take it from the
#                     review, not from this checkout: it is what shows that the branch has not moved since.
#   FOREMAN_REPO      OWNER/NAME on the host. The script asks for the runs on REVIEWED_COMMIT and lands only if every
#                     one has ended and passed (wait-for-run.sh, asked once). Needed unless FOREMAN_CI=none.
#   FOREMAN_WORKFLOW  the name of the workflow whose run counts: the project's whole suite. Only its runs are
#                     counted, so another workflow's passed run cannot stand in for it. Needed unless
#                     FOREMAN_CI=none.
#   FOREMAN_CI        `none` lands without asking: only for a project with no CI on the host
#   FOREMAN_MAIN      the main branch (default main)
# Status: 0 landed; 2 refused before anything was merged (the message says why); 1 the check, the merge or a push
# failed. The run on the new main commit is a second run on another commit: read it after this ends.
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
repo=${FOREMAN_REPO:-}
ci=${FOREMAN_CI:-}
if [ "$ci" != none ]; then
  case $repo in
    */*) ;;
    *)
      echo "land: set FOREMAN_REPO=OWNER/NAME, so that the run on the reviewed commit can be asked for" >&2
      echo "land: (FOREMAN_CI=none lands without asking, for a project with no CI on the host)" >&2
      exit 2 ;;
  esac
  case ${FOREMAN_WORKFLOW:-} in
    *[![:space:]]*) ;;
    *)
      echo "land: set FOREMAN_WORKFLOW to the workflow whose run counts: its file, such as ci.yml, or its name" >&2
      echo "land: without it, another workflow's passed run could stand in for a suite that never ran" >&2
      exit 2 ;;
  esac
fi
here=$(cd "$(dirname "$0")" && pwd)
[ -s "$msg" ] || { echo "land: $msg is missing or empty" >&2; exit 2; }
case $msg in /*) ;; *) msg=$(pwd)/$msg ;; esac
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
# The local main must hold nothing the remote's lacks: it is brought level at the end, and a commit left on it
# would be lost from it. FETCH_HEAD, not origin/$main: some checkouts keep no remote-tracking branches.
git fetch -q origin "$main"
if git rev-parse -q --verify "refs/heads/$main" >/dev/null; then
  git merge-base --is-ancestor "refs/heads/$main" FETCH_HEAD || {
    echo "land: the local $main holds commits the remote's $main does not; push them or move them off it first" >&2
    exit 2
  }
fi
# The reviewed commit must hold all of the remote's main. The merge commit's files are then the reviewed commit's
# files, the ones CI ran on. Two changes that each pass can fail together, and a merge of them is tested nowhere.
holds_main() {
  git merge-base --is-ancestor FETCH_HEAD "$sha" || {
    echo "land: the remote's $main holds commits $branch does not, so the two were never tested together" >&2
    echo "land: merge $main into $branch, have the new head reviewed and its run read, and land again" >&2
    exit 2
  }
}
holds_main
tmp=''
stopped() {
  if [ -n "$tmp" ]; then
    git worktree remove --force "$tmp/merge" >/dev/null 2>&1 || :
    rm -rf "$tmp"
    git worktree prune >/dev/null 2>&1 || :
  fi
  [ "$1" = 0 ] || echo "land: stopped on branch $branch; $main is not pushed unless a line above says so" >&2
}
trap 'stopped $?' EXIT
if [ $# -gt 0 ]; then
  echo "land: running the check: $*"
  "$@"
else
  echo "land: no check run (none given after --)"
fi
at_reviewed
[ "$(git rev-parse --abbrev-ref HEAD)" = "$branch" ] || { echo "land: the check left the checkout off $branch" >&2; exit 2; }
[ -z "$(git status --porcelain)" ] || {
  echo "land: the check left changes in the tree, and they are kept. Nothing is pushed" >&2
  echo "land: remove them or put them away and land again; a new commit needs its own review and run" >&2
  exit 2
}
git push -q origin "$sha:refs/heads/$branch"
if [ "$ci" = none ]; then
  echo "land: the host was not asked about CI (FOREMAN_CI=none)"
else
  echo "land: asking $repo for the run on $sha"
  FOREMAN_WAIT_BRANCH='' FOREMAN_WAIT_LIMIT=0 sh "$here/wait-for-run.sh" "$repo" "$sha" "$FOREMAN_WORKFLOW" || {
    echo "land: no passed run on the reviewed commit, so nothing is merged. $branch is pushed at it" >&2
    exit 2
  }
fi
# Asking the host and pushing take time, and a checkout can be switched meanwhile. What is moved at the end is the
# branch the landing began on, at the reviewed commit, and nothing else.
still_here() { [ "$(git rev-parse --abbrev-ref HEAD)" = "$branch" ] && [ "$(git rev-parse HEAD)" = "$sha" ]; }
still_here || {
  echo "land: the checkout is no longer on $branch at the reviewed commit. Nothing is merged" >&2
  exit 2
}
git fetch -q origin "$main"
holds_main
base=$(git rev-parse --verify 'FETCH_HEAD^{commit}')
if git merge-base --is-ancestor "$sha" "$base"; then
  echo "land: the reviewed commit is already in the remote's $main" >&2
  exit 2
fi
tmp=$(mktemp -d)
git worktree add -q --detach "$tmp/merge" "$base"
(cd "$tmp/merge" && git merge -q --no-ff "$sha" -F "$msg") >"$tmp/said" 2>&1 || {
  cat "$tmp/said" >&2
  echo "land: git did not make the merge commit, for the reason it gives above. Nothing is pushed to $main" >&2
  exit 1
}
merge=$(git -C "$tmp/merge" rev-parse HEAD)
[ "$(git rev-parse "$merge^1")" = "$base" ] && [ "$(git rev-parse "$merge^2")" = "$sha" ] || {
  echo "land: the merge made is not the remote's $main with the reviewed commit" >&2
  exit 1
}
[ "$(git rev-parse "$merge^{tree}")" = "$(git rev-parse "$sha^{tree}")" ] || {
  echo "land: the merge's files are not the reviewed commit's files. Nothing is pushed to $main" >&2
  exit 1
}
if ! git push -q origin "$merge:refs/heads/$main"; then
  # A push can report an error after the remote has taken it. Ask the remote before saying which it was.
  now=$(git ls-remote origin "refs/heads/$main" | cut -f1) || now=''
  [ "$now" = "$merge" ] || {
    echo "land: the push of $main did not go: the remote's $main is at ${now:-a commit that could not be read}" >&2
    echo "land: nothing in this checkout was changed. Land again once the cause is known" >&2
    exit 1
  }
  echo "land: the push of $main reported an error, and the remote's $main is at the merge all the same"
fi
echo "land: $main pushed at $(git rev-parse --short "$merge")"
still_here || {
  echo "land: $main is pushed at $merge, and the checkout has left $branch at the reviewed commit" >&2
  echo "land: nothing here was moved. Bring $branch level with $main by hand. Do not land again" >&2
  exit 1
}
git merge -q --ff-only "$merge" || {
  echo "land: $main is pushed at $merge, and $branch here could not be brought level with it" >&2
  echo "land: the remote's $branch is still at the reviewed commit. Bring both level by hand. Do not land again" >&2
  exit 1
}
if git rev-parse -q --verify "refs/heads/$main" >/dev/null; then
  git branch -q -f "$main" "$merge" 2>/dev/null || echo "land: the local $main is checked out elsewhere and was left as it was"
fi
git push -q -u origin "$branch"
echo "land: $branch is level with $main. Read the run on $(git rev-parse HEAD) and open what it publishes."
