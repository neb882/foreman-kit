#!/bin/sh
# Try plugins/foreman/skills/land/scripts/land.sh against a scratch remote. Ends with status 1 on any fault.
# usage: sh tools/test_land.sh        from the repository's root
# The clone it makes keeps no remote-tracking branches, as some cloud checkouts do: a script that merges
# `origin/<main>` stops there.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
land=$root/plugins/foreman/skills/land/scripts/land.sh
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
bad=0
fail() { echo "test_land: $1"; bad=1; }
# The host's answer about CI comes from a stand-in for `gh` (tools/gh_stub.sh): a passed run on any commit asked
# about, until a case says otherwise.
realgit=$(command -v git)
mkdir "$t/bin" && cp "$root/tools/gh_stub.sh" "$t/bin/gh" && chmod +x "$t/bin/gh"
PATH=$t/bin:$PATH
export PATH GH_CALLS="$t/calls" GH_RUNS="$t/runs" GH_FAIL='' FOREMAN_REPO=o/r FOREMAN_WORKFLOW=checks
ci() { : > "$GH_CALLS"; printf "$1" > "$GH_RUNS"; }
ci '@\tchecks\tcompleted\tsuccess\n'
rmain() { git ls-remote origin refs/heads/main | cut -f1; }
g() { git -c user.name=test -c user.email=test@example.invalid -c init.defaultBranch=main "$@"; }
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid

g init -q --bare "$t/remote.git"
g init -q "$t/work" && cd "$t/work" || exit 2
git remote add origin "$t/remote.git"
git config --unset-all remote.origin.fetch            # no remote-tracking branches
echo one > a.txt && git add a.txt && git commit -q -m first && git push -q origin main 2>/dev/null
git checkout -q -b work-1
echo two > b.txt && git add b.txt && git commit -q -m second
printf 'Merge work-1\n\nA trailer line\n' > "$t/msg.txt"

# 1. a failing check stops before any push
sh "$land" "$t/msg.txt" "$(git rev-parse HEAD)" -- false >/dev/null 2>&1 && fail "a failing check did not stop the landing"
[ -z "$(git ls-remote origin refs/heads/work-1)" ] || fail "the branch was pushed although the check failed"

# 2. a dirty tree is refused
echo x > c.txt
sh "$land" "$t/msg.txt" "$(git rev-parse HEAD)" >/dev/null 2>&1; [ $? = 2 ] || fail "a dirty tree was not refused with status 2"
rm c.txt

# 3. a landing with a passing check
pre=$(git rev-parse work-1)
out=$(sh "$land" "$t/msg.txt" "$pre" -- true 2>&1) || fail "a good landing ended with an error: $(echo "$out" | tail -2 | tr '\n' ' ')"
head=$(git ls-remote origin refs/heads/main | cut -f1)
[ "$(git rev-list --parents -n 1 "$head" 2>/dev/null | wc -w)" = 3 ] || fail "the remote's main is not a merge commit"
[ "$(git rev-parse "$head^2" 2>/dev/null)" = "$pre" ] || fail "the merge's second parent is not the branch"
[ "$(git log -1 --format=%s "$head" 2>/dev/null)" = "Merge work-1" ] || fail "the merge does not carry the message file's text"
[ "$(git ls-remote origin refs/heads/work-1 | cut -f1)" = "$head" ] || fail "the branch was not brought level with main"
[ "$(git rev-parse --abbrev-ref HEAD)" = work-1 ] || fail "the landing did not end on the working branch"

# 4. main itself is refused
git checkout -q main 2>/dev/null
sh "$land" "$t/msg.txt" "$(git rev-parse HEAD)" >/dev/null 2>&1; [ $? = 2 ] || fail "running on main was not refused with status 2"

# 5. a branch that lacks what the remote's main holds is refused before any push: the two were never tested
#    together. With main merged into it, it lands, while the local main is still behind the remote's
g clone -q "$t/remote.git" "$t/other" 2>/dev/null
(cd "$t/other" && echo o > o.txt && git add o.txt && git commit -q -m other && git push -q origin main 2>/dev/null)
git checkout -q -b work-2
echo three > d.txt && git add d.txt && git commit -q -m third
before=$(git ls-remote origin refs/heads/main | cut -f1)
out=$(sh "$land" "$t/msg.txt" "$(git rev-parse HEAD)" -- true 2>&1); [ $? = 2 ] || fail "a branch without the remote's main was not refused with status 2"
echo "$out" | grep -q 'merge main into work-2' || fail "a branch without the remote's main was not told to merge main into it"
[ "$(git ls-remote origin refs/heads/main | cut -f1)" = "$before" ] || fail "the remote's main moved although the branch lacked it"
[ -z "$(git ls-remote origin refs/heads/work-2)" ] || fail "a branch without the remote's main was pushed"
git fetch -q origin main && git merge -q -m "main into work-2" FETCH_HEAD >/dev/null 2>&1
pre=$(git rev-parse HEAD)
sh "$land" "$t/msg.txt" "$(git rev-parse HEAD)" -- true >/dev/null 2>&1 || fail "a landing with the local main behind the remote's ended with an error"
head=$(git ls-remote origin refs/heads/main | cut -f1)
{ git cat-file -e "$head:o.txt" && git cat-file -e "$head:d.txt"; } 2>/dev/null || fail "the remote's main lacks the other clone's file or the branch's"
[ "$(git rev-parse "$head^{tree}")" = "$(git rev-parse "$pre^{tree}")" ] || fail "what landed on main is not the tree that was reviewed"

# 6. a commit on the local main that was never pushed is not carried to the remote: refused before any push
before=$(git ls-remote origin refs/heads/main | cut -f1)
git checkout -q main 2>/dev/null
echo stray > stray.txt && git add stray.txt && git commit -q -m stray
stray=$(git rev-parse HEAD)
git checkout -q -b work-3 "$before"
echo four > e.txt && git add e.txt && git commit -q -m fourth
sh "$land" "$t/msg.txt" "$(git rev-parse HEAD)" -- true >/dev/null 2>&1; [ $? = 2 ] || fail "a local main with an unpushed commit was not refused with status 2"
[ "$(git ls-remote origin refs/heads/main | cut -f1)" = "$before" ] || fail "the remote's main moved although the landing was refused"
git merge-base --is-ancestor "$stray" "$(git ls-remote origin refs/heads/main | cut -f1)" 2>/dev/null && fail "the unpushed commit reached the remote's main"
[ -z "$(git ls-remote origin refs/heads/work-3)" ] || fail "the branch was pushed although the landing was refused"
[ "$(git rev-parse main)" = "$stray" ] || fail "the local main lost its commit"
[ "$(git rev-parse --abbrev-ref HEAD)" = work-3 ] || fail "the refused landing did not stay on the working branch"

# 7. a branch that moved after its review is refused before any push, and lands once the new head is the one read
git checkout -q main 2>/dev/null && git reset -q --hard "$before"          # put case 6's stray commit away
git checkout -q -b work-4
echo five > f.txt && git add f.txt && git commit -q -m fifth && git push -q origin work-4 2>/dev/null
reviewed=$(git rev-parse HEAD)
echo six > g.txt && git add g.txt && git commit -q -m sixth
later=$(git rev-parse HEAD)
sh "$land" "$t/msg.txt" "$reviewed" -- true >/dev/null 2>&1; [ $? = 2 ] || fail "a branch that moved after its review was not refused with status 2"
[ "$(git ls-remote origin refs/heads/main | cut -f1)" = "$before" ] || fail "the remote's main moved although the branch had moved after its review"
[ "$(git ls-remote origin refs/heads/work-4 | cut -f1)" = "$reviewed" ] || fail "the commit made after the review was pushed"
[ "$(git rev-parse work-4)" = "$later" ] || fail "the commit made after the review was lost"
sh "$land" "$t/msg.txt" "$later" -- true >/dev/null 2>&1 || fail "the branch did not land with its new head named"
[ "$(git rev-parse "$(git ls-remote origin refs/heads/main | cut -f1)^2" 2>/dev/null)" = "$later" ] || fail "the merge's second parent is not the commit named"

# 8. the reviewed commit must be given, as a full id
git checkout -q -b work-5
echo seven > h.txt && git add h.txt && git commit -q -m seventh
before=$(git ls-remote origin refs/heads/main | cut -f1)
sh "$land" "$t/msg.txt" -- true >/dev/null 2>&1; [ $? = 2 ] || fail "a landing with no reviewed commit was not refused with status 2"
sh "$land" "$t/msg.txt" "$(git rev-parse --short HEAD)" -- true >/dev/null 2>&1; [ $? = 2 ] || fail "a short commit id was not refused with status 2"
[ "$(git ls-remote origin refs/heads/main | cut -f1)" = "$before" ] || fail "the remote's main moved with no reviewed commit given"
[ -z "$(git ls-remote origin refs/heads/work-5)" ] || fail "the branch was pushed with no reviewed commit given"

# 9. the host is asked about the reviewed commit, and nothing is merged unless its run has ended and passed
other=fedcba9876543210fedcba9876543210fedcba98
before=$(rmain)
sha=$(git rev-parse HEAD)
refused() {          # refused WHAT: the landing ends with status 2 and the remote's main has not moved
  out=$(sh "$land" "$t/msg.txt" "$sha" -- true 2>&1); got=$?
  [ "$got" = 2 ] || fail "$1: status $got, not 2"
  [ "$(rmain)" = "$before" ] || fail "$1: the remote's main moved"
  [ "$(git rev-parse --abbrev-ref HEAD)" = work-5 ] || fail "$1: the landing did not stay on the working branch"
}
# With no workflow named, a passed run of some other workflow would stand in for the suite that never ran.
noflow() {           # noflow WHAT: refused with status 2 before any push, and the missing setting is named
  [ "$got" = 2 ] || fail "$1: status $got, not 2"
  [ "$(rmain)" = "$before" ] || fail "$1: the remote's main moved"
  [ -z "$(git ls-remote origin refs/heads/work-5)" ] || fail "$1: the branch was pushed"
  echo "$out" | grep -q FOREMAN_WORKFLOW || fail "$1: the missing setting was not named"
}
ci '@\tlint\tcompleted\tsuccess\n'
out=$( (unset FOREMAN_WORKFLOW; sh "$land" "$t/msg.txt" "$sha" -- true) 2>&1); got=$?; noflow "no workflow named"
out=$(FOREMAN_WORKFLOW='' sh "$land" "$t/msg.txt" "$sha" -- true 2>&1); got=$?; noflow "an empty workflow name"
out=$(FOREMAN_WORKFLOW='  ' sh "$land" "$t/msg.txt" "$sha" -- true 2>&1); got=$?; noflow "a workflow name of spaces"
ci '@\tchecks\tcompleted\tfailure\n';                             refused "a failed run"
[ -s "$GH_CALLS" ] || fail "the host was not asked about the reviewed commit"
ci '@\tchecks\tcompleted\tcancelled\n';                           refused "a cancelled run"
ci '@\tchecks\tin_progress\t\n';                                  refused "a run still going"
ci '';                                                            refused "no run"
ci "$other"'\tchecks\tcompleted\tsuccess\n';                      refused "a passed run on another commit"
ci '@\tlint\tcompleted\tsuccess\n';                               refused "a passed run of a workflow that is not the one named"
ci '@\tchecks\tcompleted\tsuccess\n'
GH_FAIL='HTTP 401' refused "a host that cannot be asked"
echo "$out" | grep -q 'HTTP 401' || fail "the host's own error was not printed"
(unset FOREMAN_REPO; sh "$land" "$t/msg.txt" "$sha" -- true >/dev/null 2>&1); [ $? = 2 ] || fail "a landing with no repository named was not refused with status 2"
[ "$(rmain)" = "$before" ] || fail "the remote's main moved with no repository named"
ci '@\tlint\tcompleted\tfailure\n@\tchecks\tcompleted\tsuccess\n'
FOREMAN_WORKFLOW=checks sh "$land" "$t/msg.txt" "$sha" -- true >/dev/null 2>&1 || fail "a passed run of the workflow named did not land"
[ "$(git rev-parse "$(rmain)^2" 2>/dev/null)" = "$sha" ] || fail "the merge's second parent is not the commit whose run passed"
[ "$(git rev-parse main)" = "$(rmain)" ] || fail "the local main was not brought level with the remote's"
ci '@\tchecks\tcompleted\tsuccess\n'

# 10. FOREMAN_CI=none lands without asking the host
git checkout -q -b work-6
echo eight > i.txt && git add i.txt && git commit -q -m eighth
: > "$GH_CALLS"
(unset FOREMAN_REPO FOREMAN_WORKFLOW; FOREMAN_CI=none sh "$land" "$t/msg.txt" "$(git rev-parse HEAD)" -- true >/dev/null 2>&1) || fail "a landing with FOREMAN_CI=none ended with an error"
[ ! -s "$GH_CALLS" ] || fail "the host was asked although FOREMAN_CI=none"

# 11. a branch that would not merge into main as it is now is refused before any push, with the checkout as
#     it was, and lands once main is merged into it
(cd "$t/other" && git pull -q origin main 2>/dev/null && echo theirs > a.txt && git commit -q -am theirs && git push -q origin main 2>/dev/null)
git checkout -q -b work-7
echo ours > a.txt && git commit -q -am ours
before=$(rmain); lmain=$(git rev-parse main); sha=$(git rev-parse HEAD)
sh "$land" "$t/msg.txt" "$sha" -- true >/dev/null 2>&1; [ $? = 2 ] || fail "a merge that does not go was not refused with status 2"
[ -z "$(git ls-remote origin refs/heads/work-7)" ] || fail "a branch that does not merge was pushed"
[ "$(rmain)" = "$before" ] || fail "the remote's main moved although the merge did not go"
[ "$(git rev-parse --abbrev-ref HEAD)" = work-7 ] || fail "a merge that does not go left the checkout off the working branch"
[ "$(git rev-parse HEAD)" = "$sha" ] && [ -z "$(git status --porcelain)" ] || fail "a merge that does not go changed the working branch or its tree"
git rev-parse -q --verify MERGE_HEAD >/dev/null && fail "a merge that does not go left a half-made merge"
[ "$(git rev-parse main)" = "$lmain" ] || fail "a merge that does not go moved the local main"
[ "$(git worktree list | wc -l | tr -d ' ')" = 1 ] || fail "a merge that does not go left its spare worktree"
git fetch -q origin main && git merge -q -X ours -m "main into work-7" FETCH_HEAD >/dev/null 2>&1
sh "$land" "$t/msg.txt" "$(git rev-parse HEAD)" -- true >/dev/null 2>&1 || fail "the branch did not land after main was merged into it"

# 12. a push of main that the remote refuses leaves this checkout as it was, and the next try lands
git checkout -q -b work-8
echo nine > j.txt && git add j.txt && git commit -q -m ninth
before=$(rmain); lmain=$(git rev-parse main); sha=$(git rev-parse HEAD)
printf '#!/bin/sh\n[ "$1" != refs/heads/main ]\n' > "$t/remote.git/hooks/update" && chmod +x "$t/remote.git/hooks/update"
sh "$land" "$t/msg.txt" "$sha" -- true >/dev/null 2>&1; [ $? = 1 ] || fail "a refused push of main did not end with status 1"
rm "$t/remote.git/hooks/update"
[ "$(rmain)" = "$before" ] || fail "the remote's main moved although its push was refused"
[ "$(git rev-parse --abbrev-ref HEAD)" = work-8 ] && [ "$(git rev-parse HEAD)" = "$sha" ] || fail "a refused push of main moved the working branch"
[ "$(git rev-parse main)" = "$lmain" ] || fail "a refused push of main left a merge on the local main"
[ "$(git worktree list | wc -l | tr -d ' ')" = 1 ] || fail "a refused push of main left its spare worktree"
out=$(sh "$land" "$t/msg.txt" "$sha" -- true 2>&1) || fail "the try after a refused push of main did not land: $(echo "$out" | tail -2 | tr '\n' ' ')"
[ "$(git rev-parse "$(rmain)^2" 2>/dev/null)" = "$sha" ] || fail "the try after a refused push of main did not put the branch on main"

# 13. a push of main that reports an error after the remote took it is found out, and the landing is finished
git checkout -q -b work-9
echo ten > k.txt && git add k.txt && git commit -q -m tenth
sha=$(git rev-parse HEAD)
printf '#!/bin/sh\ncase "$1 $*" in "push "*:refs/heads/main) "%s" "$@"; exit 1 ;; esac\nexec "%s" "$@"\n' "$realgit" "$realgit" > "$t/bin/git"
chmod +x "$t/bin/git"
out=$(sh "$land" "$t/msg.txt" "$sha" -- true 2>&1) || fail "a push that went but reported an error ended the landing with an error"
rm "$t/bin/git"
echo "$out" | grep -q 'reported an error' || fail "a push that went but reported an error was not said"
[ "$(git rev-parse "$(rmain)^2" 2>/dev/null)" = "$sha" ] || fail "the remote's main is not the merge after a push that reported an error"
[ "$(git ls-remote origin refs/heads/work-9 | cut -f1)" = "$(rmain)" ] || fail "the branch was not brought level after a push that reported an error"

# 14. a check that leaves changes in the tree stops the landing before any push, and the changes are kept
git checkout -q -b work-10
echo eleven > l.txt && git add l.txt && git commit -q -m eleventh
before=$(rmain); sha=$(git rev-parse HEAD)
sh "$land" "$t/msg.txt" "$sha" -- sh -c 'echo made > made.txt' >/dev/null 2>&1; [ $? = 2 ] || fail "a check that left a new file was not refused with status 2"
[ -f made.txt ] || fail "the file the check left was removed"
rm -f made.txt
sh "$land" "$t/msg.txt" "$sha" -- sh -c 'echo edited >> l.txt' >/dev/null 2>&1; [ $? = 2 ] || fail "a check that edited a file was not refused with status 2"
grep -q edited l.txt || fail "the edit the check left was undone"
git checkout -q -- l.txt
[ "$(rmain)" = "$before" ] || fail "the remote's main moved although the check left changes"
[ -z "$(git ls-remote origin refs/heads/work-10)" ] || fail "the branch was pushed although the check left changes"

# 15. a merge commit that git will not make is said in git's own words, not called a conflict, and nothing moves
printf '#!/bin/sh\necho HOOK_SAYS_NO >&2\nexit 1\n' > .git/hooks/commit-msg && chmod +x .git/hooks/commit-msg
out=$(sh "$land" "$t/msg.txt" "$sha" -- true 2>&1); [ $? = 1 ] || fail "a merge commit that a hook refused did not end with status 1"
rm -f .git/hooks/commit-msg
echo "$out" | grep -q HOOK_SAYS_NO || fail "git's own reason for the failed merge commit was not printed"
echo "$out" | grep -q 'merge main into' && fail "a merge commit that a hook refused was called a conflict"
[ "$(rmain)" = "$before" ] || fail "the remote's main moved although the merge commit was not made"
[ "$(git rev-parse HEAD)" = "$sha" ] && [ "$(git rev-parse --abbrev-ref HEAD)" = work-10 ] || fail "a merge commit that was not made moved the working branch"
[ "$(git worktree list | wc -l | tr -d ' ')" = 1 ] || fail "a merge commit that was not made left its spare worktree"
sh "$land" "$t/msg.txt" "$sha" -- true >/dev/null 2>&1 || fail "the try after the hook was removed did not land"
[ "$(git rev-parse "$(rmain)^{tree}")" = "$(git rev-parse "$sha^{tree}")" ] || fail "what landed on main is not the tree that was reviewed"

# 16. a workflow named by its file: a passed run of another file that carries the same name does not count
git checkout -q -b work-16
echo sixteen > p16.txt && git add p16.txt && git commit -q -m sixteenth
sha=$(git rev-parse HEAD); before=$(rmain)
ci '@\tchecks\tcompleted\tsuccess\t.github/workflows/docs.yml\tdocs\n'
FOREMAN_WORKFLOW=checks.yml sh "$land" "$t/msg.txt" "$sha" -- true >/dev/null 2>&1
[ $? = 2 ] || fail "a passed run of another file with the workflow's name was not refused with status 2"
[ "$(rmain)" = "$before" ] || fail "the remote's main moved on a run of another workflow file"

# 17. a checkout switched to another branch while the host is asked: nothing is merged, and that branch is not moved
git branch aside "$before"
ci '@\tchecks\tcompleted\tsuccess\t.github/workflows/checks.yml\twork-16\n'
GH_DO='git checkout -q aside' sh "$land" "$t/msg.txt" "$sha" -- true >/dev/null 2>&1
[ $? = 2 ] || fail "a checkout switched while the host was asked was not refused with status 2"
[ "$(rmain)" = "$before" ] || fail "the remote's main moved although the checkout was switched before the merge"
[ "$(git rev-parse aside)" = "$before" ] || fail "a checkout switched while the host was asked had its new branch moved"
git checkout -q work-16

# 18. a checkout switched while the main branch is pushed: the merge is on the remote, it is said so with its full
# id, and neither the branch switched to nor the working branch is moved
printf '#!/bin/sh\nwhile read -r l ls r rs; do [ "$r" != refs/heads/main ] || git checkout -q aside; done\n' > .git/hooks/pre-push
chmod +x .git/hooks/pre-push
out=$(sh "$land" "$t/msg.txt" "$sha" -- true 2>&1); got=$?
rm -f .git/hooks/pre-push
[ "$got" = 1 ] || fail "a checkout switched during the push of main ended with status $got, not 1"
[ "$(git rev-parse "$(rmain)^2")" = "$sha" ] || fail "the reviewed commit is not the merge's second parent on the remote's main"
echo "$out" | grep -q "$(rmain)" || fail "the merge that was pushed was not named by its full id"
[ "$(git rev-parse aside)" = "$before" ] || fail "a checkout switched during the push had its new branch moved to the merge"
[ "$(git rev-parse work-16)" = "$sha" ] || fail "the working branch was moved although the checkout had left it"
git checkout -q work-16

[ "$bad" = 0 ] && echo "test_land: 18 cases passed"
exit $bad
