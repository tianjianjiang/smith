#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
HOOK="$HERE/../../../smith-ctx-claude/scripts/askuserquestion-arity.mjs"

fail() { echo "FAIL: $1"; exit 1; }
# HI-5: input the shared reader rejects ends the hook with status 1 (a
# non-blocking error), with the reader's note as the only output.
unreadable() {
  got=$(printf '%s' "$2" | node "$HOOK" 2>&1)
  status=$?
  [ "$status" = 1 ] || fail "$1: expected exit status 1, got $status"
  [ "$got" = "hook input unreadable: $3" ] || fail "$1: expected only the unreadable-input note, got: $got"
}
assert_exit() {
  printf '%s' "$2" | node "$HOOK" >/dev/null 2>&1
  got=$?
  [ "$got" = "$3" ] || fail "$1 (expected exit $3, got $got)"
}

assert_exit "two questions blocked" \
  '{"tool_name":"AskUserQuestion","tool_input":{"questions":[{"question":"a"},{"question":"b"}]}}' 2
assert_exit "four questions blocked" \
  '{"tool_name":"AskUserQuestion","tool_input":{"questions":[{},{},{},{}]}}' 2
assert_exit "one question allowed" \
  '{"tool_name":"AskUserQuestion","tool_input":{"questions":[{"question":"a"}]}}' 0
assert_exit "empty questions allowed" \
  '{"tool_name":"AskUserQuestion","tool_input":{"questions":[]}}' 0
assert_exit "non-array questions allowed" \
  '{"tool_name":"AskUserQuestion","tool_input":{"questions":"nope"}}' 0
assert_exit "other tool allowed" \
  '{"tool_name":"Read","tool_input":{"file_path":"/x"}}' 0
unreadable "malformed stdin" 'not json' 'SyntaxError after reading 8 characters'
unreadable "wrong-shape stdin" '[]' 'not a JSON object after reading 2 characters'

echo "PASS: askuserquestion-arity"
