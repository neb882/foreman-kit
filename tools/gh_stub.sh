#!/bin/sh
# A stand-in for `gh` in the kit's own tests (tools/test_wait.sh, tools/test_land.sh). It asks nothing of any host.
#   GH_CALLS  a file that gets one line for every call
#   GH_RUNS   a file of the runs to answer with, one a line: COMMIT, NAME, STATUS and CONCLUSION, tab-separated,
#             and after them, where a case needs them, the workflow's FILE and the BRANCH the run was started for.
#             An @ stands for the commit asked about. A file GH_RUNS.N, where there is one, answers the Nth call.
#   GH_DO     when set and not empty, a command run at each call: what happens while the host is being asked
#   GH_FAIL   when set and not empty, every call fails with this text and status 4
echo call >> "$GH_CALLS"
[ -z "${GH_DO:-}" ] || sh -c "$GH_DO"
if [ -n "${GH_FAIL:-}" ]; then
  echo "something before the reason" >&2
  echo "gh: $GH_FAIL" >&2
  exit 4
fi
n=$(wc -l < "$GH_CALLS" | tr -d ' ')
f=$GH_RUNS
[ ! -f "$GH_RUNS.$n" ] || f=$GH_RUNS.$n
sha=$(printf '%s\n' "$*" | sed -n 's/.*head_sha=\([0-9a-f]*\).*/\1/p')
sed "s/@/$sha/" "$f"
