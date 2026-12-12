#!/bin/sh
# Try tools/check.sh on a copy of the kit's tracked files, clean and then with one fault planted at a time.
# Ends with status 1 on any fault. usage: sh tools/test_check.sh        from the repository's root
# The planted words are put together from pieces here, so that the scan of this file finds none of them.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
bad=0
fail() { echo "test_check: $1"; bad=1; }
mkdir "$t/kit"
(cd "$root" && git ls-files -z | xargs -0 tar cf -) | (cd "$t/kit" && tar xf -)
check() { (cd "$t/kit" && sh tools/check.sh) > "$t/out" 2>&1; }
# planted PATH TEXT WHAT: with TEXT in PATH the scan must end with status 1
planted() {
  mkdir -p "$(dirname "$t/kit/$1")"
  printf '%s' "$2" > "$t/kit/$1"
  check; [ $? = 1 ] || fail "$3 passed the scan"
  rm -f "$t/kit/$1"
}
nl='
'
at=@
slash=/
mail="someone${at}example.com$nl"
path="${slash}home${slash}someone${slash}work$nl"

# 1. the copy as it is passes, and says that the list of private words is absent
check || fail "the clean copy did not pass: $(tail -n 1 "$t/out")"
grep -q 'private-words.txt is absent' "$t/out" || fail "a scan with no list of private words did not say so"

# 2. an address or a home-folder path is found wherever it is put
planted docs/probe.md "$mail" "an email address under docs"
planted plugins/usage-meter/probe.md "$mail" "an email address in the meter's folder"
planted tools/probe.txt "$mail" "an email address under tools"
planted NOTES.md "$path" "a home-folder path in a new file at the root"
planted .github/probe.yml "$path" "a home-folder path under .github"

# 3. the list of private words: a last line with no newline counts, and an expression grep cannot read is a fault
planted tools/private-words.txt "foreman" "a private word on a last line with no newline"
planted tools/private-words.txt "[$nl" "a private expression that grep cannot read"
grep -q 'could not run' "$t/out" || fail "a scan that could not run did not say so"

[ "$bad" = 0 ] && echo "test_check: 3 cases passed"
exit $bad
