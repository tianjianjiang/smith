#!/bin/bash
HERE="$(cd "$(dirname "$0")" && pwd)"
LIB="$HERE/../../../../smith-git/scripts/lib/hook-utils.mjs"

fail() { echo "FAIL: $1"; exit 1; }

command -v node >/dev/null 2>&1 || { echo "SKIP: hook-utils - node not installed"; exit 0; }

TMP=$(mktemp -d)
read_input() {
  printf '%s' "$1" | node --input-type=module -e "
import { readHookInput } from '$LIB';
process.stdout.write(JSON.stringify(readHookInput()));
" >"$TMP/out" 2>"$TMP/err"
}

for text in '[]' 'null' '5' '"text"'; do
  read_input "$text" || fail "HI-1 $text: reader crashed"
  [ "$(cat "$TMP/out")" = "null" ] || fail "HI-1 $text: expected null, got: $(cat "$TMP/out")"
  [ "$(cat "$TMP/err")" = "hook input unreadable: not a JSON object after reading ${#text} characters" ] ||
    fail "HI-1 $text: standard error must say why, got: $(cat "$TMP/err")"
done

read_input '{"tool_name":"Bash"}' || fail "HI-2: reader crashed"
[ "$(cat "$TMP/out")" = '{"tool_name":"Bash"}' ] || fail "HI-2: object must be returned, got: $(cat "$TMP/out")"
[ ! -s "$TMP/err" ] || fail "HI-2: standard error must be empty, got: $(cat "$TMP/err")"

read_input 'not json' || fail "HI-3: reader crashed"
[ "$(cat "$TMP/out")" = "null" ] || fail "HI-3: expected null, got: $(cat "$TMP/out")"
[ "$(cat "$TMP/err")" = "hook input unreadable: SyntaxError after reading 8 characters" ] ||
  fail "HI-3: existing note changed, got: $(cat "$TMP/err")"

echo "PASS: hook-utils"
