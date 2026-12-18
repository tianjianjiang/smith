#!/bin/sh
# Rejects invisible and control characters in tracked text files.
# Every character here is written as an octal escape, so this file holds none.
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
FAILURES=0

fail() {
  echo "FAIL: invisible-characters: $1"
  FAILURES=$((FAILURES + 1))
}

pass() { echo "PASS: invisible-characters: $1"; }

# C1 controls, no-break space, soft hyphen, Arabic letter mark, Ogham space,
# Mongolian vowel separator, U+2000-200F (spaces, zero-width, direction marks),
# U+2028-202F (separators, bidirectional controls, narrow no-break space),
# U+205F-206F (spaces, word joiner, invisible operators, isolates), ideographic
# space, variation selectors, byte order mark, Unicode tag characters,
# and C0 controls other than tab, line feed and carriage return.
PATTERN='(*UTF)[\x{0080}-\x{009F}\x{00A0}\x{00AD}\x{061C}\x{1680}\x{180E}\x{2000}-\x{200F}\x{2028}-\x{202F}\x{205F}-\x{206F}\x{3000}\x{FE00}-\x{FE0F}\x{FEFF}\x{E0000}-\x{E007F}\x{E0100}-\x{E01EF}]|[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'

scan() { LC_ALL="${2:-C}" git -C "$1" grep -InP -e "$PATTERN" 2>&1; }

WORK="$(scratch_folder)" || { fail "mktemp"; exit 1; }
repo="$WORK/fixture"
mkdir -p "$repo" || { fail "could not create the fixture folder"; exit 1; }
git -C "$repo" init -q || { fail "could not init the fixture"; exit 1; }

# name, octal bytes of one character
for case in \
  'c1-control:\302\205' \
  'no-break-space:\302\240' \
  'soft-hyphen:\302\255' \
  'zero-width-space:\342\200\213' \
  'bidirectional-control:\342\200\256' \
  'word-joiner:\342\201\240' \
  'byte-order-mark:\357\273\277' \
  'variation-selector:\357\270\217' \
  'tag-character:\363\240\200\201' \
  'escape-control:\033' \
  'delete-control:\177'
do
  name="${case%%:*}"
  printf 'before %b after\n' "${case#*:}" > "$repo/$name.txt"
  git -C "$repo" add "$name.txt" || fail "could not add $name"
done

out="$(scan "$repo")"
for case in \
  c1-control no-break-space soft-hyphen zero-width-space bidirectional-control \
  word-joiner byte-order-mark variation-selector tag-character escape-control \
  delete-control
do
  case "$out" in
    *"$case.txt:1:"*) pass "$case is reported" ;;
    *) fail "$case is not reported: got: $out" ;;
  esac
done

printf 'tab\there\r\ncaf\303\251 \342\200\224 text\n' > "$repo/layout.txt"
git -C "$repo" add layout.txt || fail "could not add layout"
case "$(scan "$repo")" in
  *layout.txt*) fail "tab, carriage return and visible non-ASCII are reported" ;;
  *) pass "tab, carriage return and visible non-ASCII are not reported" ;;
esac

utf8_locale="$(locale -a 2>/dev/null | grep -i -m1 'utf-\?8')"
if [ -n "$utf8_locale" ]; then
  [ "$(scan "$repo" C)" = "$(scan "$repo" "$utf8_locale")" ] \
    && pass "the result is the same under C and $utf8_locale" \
    || fail "the result differs between C and $utf8_locale"
else
  echo "SKIP: invisible-characters: no UTF-8 locale installed"
fi

root="$(git -C "$HERE" rev-parse --show-toplevel)" || { fail "no repository root"; exit 1; }
out="$(scan "$root")"
if [ -z "$out" ]; then
  pass "repository"
else
  fail "tracked files hold invisible characters:
$out"
fi

[ "$FAILURES" -eq 0 ]
