#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$HERE/../../.."
TOOL="$ROOT/smith-gh-pr/scripts/verify-wording.sh"
. "$ROOT/tools/test/helpers/scratch.sh"
WORK="$(scratch_folder)" || { echo "FAIL: setup: mktemp"; exit 2; }
TAB="$(printf '\t')"

failures=0
fail() { echo "FAIL: $1"; failures=$((failures + 1)); }
pass() { echo "PASS: $1"; }

# A planted tree: one document, `doc.md`, made of the lines given.
plant() {
  mkdir -p "$WORK/$1/tree" || { echo "FAIL: setup: mkdir"; exit 2; }
  cat > "$WORK/$1/tree/doc.md"
}
row() { printf '%s\t%s\t%s\t%s\t%s' "$1" "$2" "$3" "$4" "$5"; }

# verdict «case» «exit status» «text of the output» «message»
verdict() {
  out="$(sh "$TOOL" "$WORK/$1/tree" "$WORK/$1/wording.txt" 2>&1)"
  status=$?
  [ "$status" = "$2" ] || { fail "$4: exit $status, expected $2: $out"; return; }
  case "$out" in
    *"$3"*) pass "$4" ;;
    *) fail "$4: output lacks '$3': $out" ;;
  esac
}

plant has <<'EOF'
## Body

The body is text. A screenshot
made by a script.
EOF
printf '%s\n' "$(row has doc.md - - 'the body is text')" > "$WORK/has/wording.txt"
verdict has 0 'verify-wording: PASS (1 checks)' "a phrase present, in any case, passes"
printf '%s\n' "$(row has doc.md - - 'a screenshot made by a script')" > "$WORK/has/wording.txt"
verdict has 0 'verify-wording: PASS' "a phrase that wraps over two lines is found"
printf '%s\n' "$(row has doc.md - - 'goes stale')" > "$WORK/has/wording.txt"
verdict has 1 'has doc.md: goes stale' "a phrase that is absent fails and is named"

printf '%s\n' "$(row lacks doc.md - - 'screenshot')" > "$WORK/has/wording.txt"
verdict has 1 'lacks doc.md: screenshot' "a phrase that must be absent and is present fails"
printf '%s\n' "$(row lacks doc.md - - 'mermaid')" > "$WORK/has/wording.txt"
verdict has 0 'verify-wording: PASS' "a phrase that must be absent and is absent passes"

plant scoped <<'EOF'
## First

alpha only here

## Second

- Item: beta
  continues here
- Other: gamma

Para: delta
epsilon

next paragraph zeta
EOF
{
  row has doc.md '## Second' - beta
  echo
  row lacks doc.md '## Second' - alpha
} > "$WORK/scoped/wording.txt"
verdict scoped 0 'verify-wording: PASS (2 checks)' "a section holds its own text and not the text of another section"
row has doc.md '## Second' - alpha > "$WORK/scoped/wording.txt"
verdict scoped 1 'has doc.md ## Second: alpha' "a phrase of another section does not satisfy a section scope"
row has doc.md '## Second' '- Item:' 'continues here' > "$WORK/scoped/wording.txt"
verdict scoped 0 'verify-wording: PASS' "a list item runs over its indented lines"
row has doc.md '## Second' '- Item:' gamma > "$WORK/scoped/wording.txt"
verdict scoped 1 'has doc.md ## Second - Item:: gamma' "a list item stops at the next item"
row has doc.md - 'Para:' epsilon > "$WORK/scoped/wording.txt"
verdict scoped 0 'verify-wording: PASS' "a paragraph runs over its lines"
row has doc.md - 'Para:' zeta > "$WORK/scoped/wording.txt"
verdict scoped 1 'has doc.md Para:: zeta' "a paragraph stops at the blank line"
plant bold <<'EOF'
Para: delta
**Note:** zeta
- Item: beta

1. Step: gamma
**Bold** stops a numbered step
EOF
row has doc.md - 'Para:' zeta > "$WORK/bold/wording.txt"
verdict bold 0 'verify-wording: PASS' "a bold line continues a paragraph"
row has doc.md - 'Para:' beta > "$WORK/bold/wording.txt"
verdict bold 1 'has doc.md Para:: beta' "a paragraph stops at a list item"
row has doc.md - '1. Step:' Bold > "$WORK/bold/wording.txt"
verdict bold 1 'has doc.md 1. Step:: Bold' "a bold line ends a numbered step"
row has doc.md - 'Nothing:' beta > "$WORK/scoped/wording.txt"
verdict scoped 1 'no text under' "a block label that matches no line fails"
row has doc.md '## Third' - beta > "$WORK/scoped/wording.txt"
verdict scoped 1 'no text under' "a section heading that matches no line fails"

row exact doc.md - 'Para:' 'Para: delta epsilon' > "$WORK/scoped/wording.txt"
verdict scoped 0 'verify-wording: PASS' "exact text equals the flattened block"
row exact doc.md - 'Para:' 'Para: delta' > "$WORK/scoped/wording.txt"
verdict scoped 1 'exact doc.md Para:' "exact text that differs from the block fails"

row first doc.md - - '## First' > "$WORK/scoped/wording.txt"
verdict scoped 0 'verify-wording: PASS' "the first heading is the one named"
row first doc.md - - '## Second' > "$WORK/scoped/wording.txt"
verdict scoped 1 'first doc.md' "another first heading fails"

row has absent.md - - x > "$WORK/scoped/wording.txt"
verdict scoped 1 'absent.md is not readable' "a document that cannot be read fails and is not taken as empty"
printf 'has\tdoc.md\tbeta\n' > "$WORK/scoped/wording.txt"
verdict scoped 1 'MALFORMED line 1' "a line of three fields is reported malformed"
row dream doc.md - - beta > "$WORK/scoped/wording.txt"
verdict scoped 1 'MALFORMED line 1' "an unknown kind is reported malformed"
: > "$WORK/scoped/wording.txt"
verdict scoped 1 'no check' "a wording file with no check fails and is not taken as passing"
sh "$TOOL" "$WORK/scoped/tree" "$WORK/scoped/absent.txt" > /dev/null 2>&1
[ "$?" = 1 ] && pass "an absent wording file fails" || fail "an absent wording file must exit 1"
sh "$TOOL" > /dev/null 2>&1
[ "$?" = 2 ] && pass "no argument: usage and exit 2" || fail "no argument must exit 2"

out="$(sh "$TOOL" "$ROOT" 2>&1)"
[ "$?" = 0 ] && case "$out" in *'verify-wording: PASS'*) true ;; *) false ;; esac \
  && pass "the approved wording holds in this repository" \
  || fail "the approved wording does not hold in this repository: $out"

[ "$failures" = 0 ] || exit 1
echo "PASS: verify-wording"
