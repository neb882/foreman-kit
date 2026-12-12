#!/bin/sh
# Scan the kit for what CLAUDE.md's hard rules forbid, hold the line limits, and parse each script and JSON file.
# usage: sh tools/check.sh        from the repository's root; ends with status 1 on any fault
# Words that must not appear but cannot be listed in a public file (the names of the owner's projects) are read
# from tools/private-words.txt, one extended regular expression a line, if that file is there. Git ignores it.
# Every file under the root is scanned but .git, node_modules, that list and this script. A scan that cannot run,
# such as one for an expression grep cannot read, is a fault and not a pass.
set -u
cd "$(dirname "$0")/.." || exit 2
bad=0
err=$(mktemp); trap 'rm -f "$err"' EXIT
scan() { # scan PATTERN WHAT PATH...
  pat=$1; what=$2; shift 2
  out=$(grep -rnIiE --exclude-dir=.git --exclude-dir=node_modules --exclude=private-words.txt --exclude=check.sh \
    -e "$pat" "$@" 2>"$err")
  [ $? -lt 2 ] || { echo "check: the scan for $what could not run: $(head -n 1 "$err")"; bad=1; }
  [ -z "$out" ] || { echo "check: $what:"; echo "$out" | cut -c1-160; bad=1; }
}
all=.
scan 'claude-(opus|sonnet|haiku|fable|[0-9])|(opus|sonnet|fable|haiku) [0-9]' 'a model identifier' $all
scan '/home/|/Users/|[A-Za-z]:\\Users' 'a home-folder path' $all
scan '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.(com|net|org|io|dev)' 'an email address' $all
scan '\b(sn|sc|tf)-(builder|reader|reviewer|skeptic|adviser|inspector|measurer)\b' "a project's own role name" $all
if [ -f tools/private-words.txt ]; then
  # `|| [ -n "$w" ]`: a last line with no newline after it is a line all the same.
  while IFS= read -r w || [ -n "$w" ]; do
    [ -z "$w" ] || scan "$w" 'a word from tools/private-words.txt' $all
  done < tools/private-words.txt
else
  echo "check: tools/private-words.txt is absent, so project names were not scanned for"
fi
for f in plugins/foreman/skills/*/SKILL.md; do
  [ -f "$f" ] || continue
  n=$(wc -l < "$f"); [ "$n" -lt 150 ] || { echo "check: $f has $n lines (limit 150)"; bad=1; }
  head -1 "$f" | grep -q '^---$' || { echo "check: $f has no frontmatter"; bad=1; }
done
for f in plugins/foreman/agents/*.md; do
  [ -f "$f" ] || continue
  n=$(wc -l < "$f"); [ "$n" -lt 70 ] || { echo "check: $f has $n lines (limit 70)"; bad=1; }
done
for f in .claude-plugin/marketplace.json plugins/*/.claude-plugin/plugin.json; do
  grep -q '"version"' "$f" && { echo "check: $f names a version"; bad=1; }
done
for f in $(find plugins tools -name '*.sh' -not -path '*/node_modules/*'); do
  sh -n "$f" || { echo "check: $f does not parse as a shell script"; bad=1; }
done
for f in $(find .claude-plugin plugins -name '*.json' -not -name 'tsconfig.json' -not -path '*/node_modules/*' -not -path '*/.claude-plugin/types/*'); do
  python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$f" 2>/dev/null || { echo "check: $f is not valid JSON"; bad=1; }
done
for f in $(find plugins -name '*.py' -not -path '*/node_modules/*'); do
  python3 -c 'import ast,sys; ast.parse(open(sys.argv[1]).read())' "$f" 2>/dev/null || { echo "check: $f does not parse as Python"; bad=1; }
done
[ "$bad" = 0 ] && echo "check: nothing found"
exit $bad
