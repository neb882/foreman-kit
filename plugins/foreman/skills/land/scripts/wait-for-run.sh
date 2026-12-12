#!/bin/sh
# Ask the host for the CI runs on one commit until all have ended, and say whether they passed. It only reads.
# usage: wait-for-run.sh OWNER/NAME FULL_COMMIT_ID [WORKFLOW]
#   WORKFLOW              count only this workflow's runs. A value that ends in .yml or .yaml is the workflow's file
#                         (`ci.yml`, or the whole path the host gives). Any other value is its name. Two workflows can
#                         share a name and never a file. Without it every run on the commit counts.
#   FOREMAN_WAIT_BRANCH   count only the runs started for this branch. After a landing the merge commit is on two.
#   FOREMAN_WAIT_SECONDS  seconds between asks (default 60)
#   FOREMAN_WAIT_LIMIT    seconds to keep asking (default 3000). 0 asks once: for a run that should have ended already.
# Prints each counted run's name and conclusion once all have ended. Status:
#   0  every run that counts ended in success, skipped or neutral, and at least one in success
#   1  a run that counts ended some other way (failure, cancelled, timed out)
#   3  the host could not be asked: three times running, or on the last ask. Its own error is printed.
#   4  at the limit no run counts yet, or one is still going
#   2  a wrong call
# Run a long wait in the tool's background mode: a tracked watcher also keeps an idle cloud machine from being given back.
set -eu
usage='usage: wait-for-run.sh OWNER/NAME FULL_COMMIT_ID [WORKFLOW]'
[ $# -eq 2 ] || [ $# -eq 3 ] || { echo "wait-for-run: $usage" >&2; exit 2; }
repo=$1
sha=$2
want=${3:-}
onbranch=${FOREMAN_WAIT_BRANCH:-}
case $repo in */*) ;; *) echo "wait-for-run: $usage" >&2; exit 2 ;; esac
case $sha in *[!0-9a-f]*) echo "wait-for-run: give the full commit id from git rev-parse" >&2; exit 2 ;; esac
[ ${#sha} -eq 40 ] || { echo "wait-for-run: give the full commit id from git rev-parse" >&2; exit 2; }
step=${FOREMAN_WAIT_SECONDS:-60}
left=${FOREMAN_WAIT_LIMIT:-3000}
for n in "$step" "$left"; do
  case $n in
    '' | *[!0-9]*) echo "wait-for-run: FOREMAN_WAIT_SECONDS and FOREMAN_WAIT_LIMIT are whole seconds" >&2; exit 2 ;;
  esac
done
[ "$step" -ge 1 ] || step=1
tab=$(printf '\t')
said=$(mktemp)
trap 'rm -f "$said"' EXIT
errs=0
while :; do
  runs=''
  if all=$(gh api "repos/$repo/actions/runs?head_sha=$sha&per_page=100" \
    --jq '.workflow_runs[] | [.head_sha, .name, .status, (.conclusion // "none"), (.path // "-"),
      (.head_branch // "-")] | @tsv' 2>"$said"); then
    errs=0
    # Only runs on this very commit, and of the workflow and for the branch named where one is: another commit's
    # green run is not this one's, and neither is a run of another file that happens to carry the same name.
    runs=$(printf '%s\n' "$all" | awk -F "$tab" -v s="$sha" -v w="$want" -v b="$onbranch" '
      function named(   n) {
        if (w == "") return 1
        if (w !~ /\.ya?ml$/) return $2 == w
        n = length($5) - length(w)
        return $5 == w || (n > 0 && substr($5, n) == "/" w)
      }
      $1 == s && named() && (b == "" || $6 == b)')
    if [ -n "$runs" ] && ! printf '%s\n' "$runs" | cut -f3 | grep -qv '^completed$'; then
      printf '%s\n' "$runs" | while IFS="$tab" read -r commit name status conclusion file onto; do
        echo "$name: $conclusion"
      done
      if printf '%s\n' "$runs" | cut -f4 | grep -Eqv '^(success|skipped|neutral)$'; then
        echo "wait-for-run: a run on $sha ended without passing" >&2
        exit 1
      fi
      printf '%s\n' "$runs" | cut -f4 | grep -q '^success$' || {
        echo "wait-for-run: no run on $sha ended in success" >&2
        exit 1
      }
      exit 0
    fi
  else
    errs=$((errs + 1))
    if [ "$errs" -ge 3 ] || [ "$left" -le 0 ]; then
      echo "wait-for-run: the host could not be asked: $(tail -n 1 "$said")" >&2
      exit 3
    fi
  fi
  if [ "$left" -le 0 ]; then
    if [ -z "$runs" ]; then
      echo "wait-for-run: no run${want:+ of $want}${onbranch:+ for branch $onbranch} on $sha yet" >&2
    else
      echo "wait-for-run: the runs on $sha have not all ended" >&2
      printf '%s\n' "$runs" | while IFS="$tab" read -r commit name status conclusion file onto; do
        echo "$name: $status" >&2
      done
    fi
    exit 4
  fi
  sleep "$step"
  left=$((left - step))
done
