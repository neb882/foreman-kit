#!/bin/sh
# Try plugins/foreman/skills/land/scripts/land.sh against a scratch remote. Ends with status 1 on any fault.
# usage: sh tools/test_land.sh        from the repository's root
# The clone it makes keeps no remote-tracking branches, as some cloud checkouts do: a script that merges
# `origin/<main>` stops there.
set -u
land=$(cd "$(dirname "$0")/.." && pwd)/plugins/foreman/skills/land/scripts/land.sh
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
bad=0
fail() { echo "test_land: $1"; bad=1; }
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

# 5. a local main that is behind the remote's is brought up and the landing goes through
g clone -q "$t/remote.git" "$t/other" 2>/dev/null
(cd "$t/other" && echo o > o.txt && git add o.txt && git commit -q -m other && git push -q origin main 2>/dev/null)
git checkout -q -b work-2
echo three > d.txt && git add d.txt && git commit -q -m third
sh "$land" "$t/msg.txt" "$(git rev-parse HEAD)" -- true >/dev/null 2>&1 || fail "a landing with the local main behind the remote's ended with an error"
head=$(git ls-remote origin refs/heads/main | cut -f1)
{ git cat-file -e "$head:o.txt" && git cat-file -e "$head:d.txt"; } 2>/dev/null || fail "the remote's main lacks the other clone's file or the branch's"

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

[ "$bad" = 0 ] && echo "test_land: 8 cases passed"
exit $bad
