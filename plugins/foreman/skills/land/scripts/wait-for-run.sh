#!/bin/sh
# Wait for the CI runs on one commit to end, asking the host once a minute. It only reads.
# usage: wait-for-run.sh OWNER/NAME FULL_COMMIT_ID
# Prints each run's name and conclusion when all have ended (status 0), or gives up after 50 minutes (status 1).
# Run it in the tool's background mode: a tracked watcher also keeps an idle cloud machine from being given back.
set -eu
usage='usage: wait-for-run.sh OWNER/NAME FULL_COMMIT_ID'
[ $# -eq 2 ] || { echo "wait-for-run: $usage" >&2; exit 2; }
repo=$1
sha=$2
case $repo in */*) ;; *) echo "wait-for-run: $usage" >&2; exit 2 ;; esac
case $sha in *[!0-9a-f]*) echo "wait-for-run: give the full commit id from git rev-parse" >&2; exit 2 ;; esac
[ ${#sha} -eq 40 ] || { echo "wait-for-run: give the full commit id from git rev-parse" >&2; exit 2; }
tab=$(printf '\t')
end=$(( $(date +%s) + 50 * 60 ))
while :; do
  runs=$(gh api "repos/$repo/actions/runs?head_sha=$sha" \
    --jq '.workflow_runs[] | [.name, .status, (.conclusion // "none")] | @tsv' 2>/dev/null) || runs=''
  if [ -n "$runs" ] && ! printf '%s\n' "$runs" | cut -f2 | grep -qv '^completed$'; then
    printf '%s\n' "$runs" | while IFS="$tab" read -r name status conclusion; do
      echo "$name: $conclusion"
    done
    exit 0
  fi
  if [ "$(date +%s)" -ge "$end" ]; then
    echo "wait-for-run: the runs on $sha had not all ended after 50 minutes" >&2
    [ -z "$runs" ] || printf '%s\n' "$runs" | while IFS="$tab" read -r name status conclusion; do
      echo "$name: $status" >&2
    done
    exit 1
  fi
  sleep 60
done
