#!/bin/sh
# Try plugins/foreman/skills/land/scripts/wait-for-run.sh against a stand-in for `gh` (tools/gh_stub.sh).
# Ends with status 1 on any fault. usage: sh tools/test_wait.sh        from the repository's root
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
wait=$root/plugins/foreman/skills/land/scripts/wait-for-run.sh
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir "$t/bin" && cp "$root/tools/gh_stub.sh" "$t/bin/gh" && chmod +x "$t/bin/gh"
PATH=$t/bin:$PATH
export PATH GH_CALLS="$t/calls" GH_RUNS="$t/runs" GH_FAIL='' FOREMAN_WAIT_SECONDS=1 FOREMAN_WAIT_LIMIT=2
sha=0123456789abcdef0123456789abcdef01234567
other=fedcba9876543210fedcba9876543210fedcba98
bad=0
fail() { echo "test_wait: $1"; bad=1; }
runs() { : > "$GH_CALLS"; rm -f "$GH_RUNS".*; printf "$1" > "$GH_RUNS"; }
# try WANT_STATUS WHAT [ARGS...]: run the script, keep what it printed in $out, and compare its status
try() {
  want=$1; what=$2; shift 2
  out=$(sh "$wait" o/r "$sha" "$@" 2>&1); got=$?
  [ "$got" = "$want" ] || fail "$what: status $got, not $want"
}

# 1. every run passed
runs '@\tchecks\tcompleted\tsuccess\n@\tdocs\tcompleted\tskipped\n'
try 0 "runs that passed"
echo "$out" | grep -q '^checks: success$' || fail "a passed run was not printed with its conclusion"

# 2. a failed run and a cancelled run are not a pass, and each is named
runs '@\tchecks\tcompleted\tsuccess\n@\tbrowser\tcompleted\tfailure\n'
try 1 "a failed run"
echo "$out" | grep -q '^browser: failure$' || fail "a failed run was not printed with its conclusion"
runs '@\tchecks\tcompleted\tcancelled\n'
try 1 "a cancelled run"
runs '@\tdocs\tcompleted\tskipped\n'
try 1 "runs that were all skipped"

# 3. a run still going is asked about again, and passes when it ends
runs '@\tchecks\tin_progress\t\n'
printf '@\tchecks\tcompleted\tsuccess\n' > "$GH_RUNS.2"
try 0 "a run that ends on the second ask"
[ "$(wc -l < "$GH_CALLS" | tr -d ' ')" = 2 ] || fail "a run still going was not asked about a second time"

# 4. at the limit: a run still going, no run, and a run on another commit only
runs '@\tchecks\tqueued\t\n'
try 4 "a run still going at the limit"
echo "$out" | grep -q '^checks: queued$' || fail "a run still going was not printed with its status"
runs ''
try 4 "no run at the limit"
runs "$other"'\tchecks\tcompleted\tsuccess\n'
try 4 "a passed run on another commit"

# 5. with a workflow named, only its runs count
runs '@\tlint\tcompleted\tsuccess\n'
try 4 "a passed run of another workflow" checks
runs '@\tlint\tcompleted\tfailure\n@\tchecks\tcompleted\tsuccess\n'
try 0 "the named workflow passed beside a failed other" checks
try 1 "every run counted, one failed"

# 6. a host that cannot be asked is said so with its reason: after three asks, and at once where the limit is 0
runs '@\tchecks\tcompleted\tsuccess\n'
GH_FAIL='HTTP 401: bad credentials'
try 3 "a host that cannot be asked"
[ "$(wc -l < "$GH_CALLS" | tr -d ' ')" = 3 ] || fail "a host that cannot be asked was not asked three times"
echo "$out" | grep -q 'HTTP 401: bad credentials' || fail "the host's own error was not printed"
: > "$GH_CALLS"
FOREMAN_WAIT_LIMIT=0 try 3 "a host that cannot be asked, asked once"
[ "$(wc -l < "$GH_CALLS" | tr -d ' ')" = 1 ] || fail "with the limit at 0 the host was asked more than once"
GH_FAIL=''

# 7. with the limit at 0 a run still going is not waited for
runs '@\tchecks\tin_progress\t\n'
FOREMAN_WAIT_LIMIT=0 try 4 "a run still going, asked once"
[ "$(wc -l < "$GH_CALLS" | tr -d ' ')" = 1 ] || fail "with the limit at 0 a run still going was asked about again"

# 8. a setting that is not a whole number is a wrong call, and the host is not asked
: > "$GH_CALLS"
FOREMAN_WAIT_SECONDS=1x2 FOREMAN_WAIT_LIMIT=0 try 2 "a wait between asks that is not a number"
FOREMAN_WAIT_SECONDS=1 FOREMAN_WAIT_LIMIT=1x2 try 2 "a limit that is not a number"
[ ! -s "$GH_CALLS" ] || fail "the host was asked although a setting was not a number"

# 9. a workflow named by its file counts only that file's runs, whatever name another file's workflow carries
f=.github/workflows
runs "@\tchecks\tcompleted\tsuccess\t$f/docs.yml\tmain\n"
try 4 "a passed run of another file with the same name" checks.yml
echo "$out" | grep -q 'no run of checks.yml' || fail "a file with no run was not named"
try 0 "the same run asked for by name, which cannot tell the two files apart" checks
try 0 "the same run asked for by its whole path" "$f/docs.yml"
runs "@\tchecks\tcompleted\tsuccess\t$f/docs.yml\tmain\n@\tchecks\tcompleted\tfailure\t$f/checks.yml\tmain\n"
try 1 "a failed run of the file named, beside a passed run of another file" checks.yml
runs "@\tchecks\tcompleted\tsuccess\t$f/checks.yml\tmain\n@\tchecks\tcompleted\tfailure\t$f/mychecks.yml\tmain\n"
try 0 "a file whose name only ends like another's" checks.yml

# 10. a branch named counts only the runs started for it: after a landing the merge commit is on two branches
export FOREMAN_WAIT_BRANCH=main
runs "@\tchecks\tcompleted\tsuccess\t$f/checks.yml\twork-1\n"
try 4 "only the working branch's run, when main's was asked for" checks.yml
echo "$out" | grep -q 'for branch main' || fail "a branch with no run was not named"
runs "@\tchecks\tcompleted\tsuccess\t$f/checks.yml\twork-1\n@\tchecks\tcompleted\tfailure\t$f/checks.yml\tmain\n"
try 1 "main's failed run beside the working branch's passed one" checks.yml
runs "@\tchecks\tcompleted\tfailure\t$f/checks.yml\twork-1\n@\tchecks\tcompleted\tsuccess\t$f/checks.yml\tmain\n"
try 0 "main's passed run beside the working branch's failed one" checks.yml
[ "$(echo "$out" | grep -c '^checks: ')" = 1 ] || fail "a run for another branch was printed as counted"
unset FOREMAN_WAIT_BRANCH

[ "$bad" = 0 ] && echo "test_wait: 10 cases passed"
exit $bad
