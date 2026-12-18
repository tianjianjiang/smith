#!/bin/bash
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../../tools/test/helpers/scratch.sh"
LIB="$HERE/../../../../smith-git/scripts/lib/hook-utils.mjs"

fail() { echo "FAIL: $1"; exit 1; }

command -v node >/dev/null 2>&1 || { echo "SKIP: hook-utils - node not installed"; exit 0; }

TMP=$(scratch_folder)
read_input() {
  printf '%s' "$1" | node --input-type=module -e "
import { readHookInput } from '$LIB';
process.stdout.write(JSON.stringify(readHookInput()));
" >"$TMP/out" 2>"$TMP/err"
}

# HI-1, HI-3: the reader never returns for input it rejects; it ends the
# process with status 1, which Claude Code reads as a non-blocking error.
expect_rejected() {
  status=0
  read_input "$2" || status=$?
  [ "$status" = 1 ] || fail "$1: expected exit status 1, got $status"
  [ ! -s "$TMP/out" ] || fail "$1: the reader must not return, got: $(cat "$TMP/out")"
}

for text in '[]' 'null' '5' '"text"'; do
  expect_rejected "HI-1 $text" "$text"
  [ "$(cat "$TMP/err")" = "hook input unreadable: not a JSON object after reading ${#text} characters" ] ||
    fail "HI-1 $text: standard error must say why, got: $(cat "$TMP/err")"
done

read_input '{"tool_name":"Bash"}' || fail "HI-2: reader crashed"
[ "$(cat "$TMP/out")" = '{"tool_name":"Bash"}' ] || fail "HI-2: object must be returned, got: $(cat "$TMP/out")"
[ ! -s "$TMP/err" ] || fail "HI-2: standard error must be empty, got: $(cat "$TMP/err")"

expect_rejected "HI-3 not json" 'not json'
[ "$(cat "$TMP/err")" = "hook input unreadable: SyntaxError after reading 8 characters" ] ||
  fail "HI-3: existing note changed, got: $(cat "$TMP/err")"

expect_rejected "HI-3 empty" ''
[ "$(cat "$TMP/err")" = "hook input unreadable: SyntaxError after reading 0 characters" ] ||
  fail "HI-3 empty: existing note changed, got: $(cat "$TMP/err")"

echo "PASS: hook-utils"
