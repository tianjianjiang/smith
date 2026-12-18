#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$HERE/../../.."
HOOK="$ROOT/smith-ctx-claude/scripts/heredoc-guard.mjs"
. "$ROOT/tools/test/helpers/scratch.sh"
CASES="$ROOT/tools/test/fixtures/smith-git/scripts/lib/incomplete-heredocs/commands.tsv"
WORK="$(scratch_folder)" || { echo "FAIL: setup: mktemp"; exit 2; }
TAB="$(printf '\t')"
. "$ROOT/tools/test/helpers/json-string.sh"
. "$ROOT/tools/test/helpers/heredoc-cases.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$HOOK" ] || fail "smith-ctx-claude/scripts/heredoc-guard.mjs does not exist"

# decide INPUT: runs the hook, sets out, status and err
decide() {
  printf '%s' "$1" > "$WORK/input"
  out=$(node "$HOOK" < "$WORK/input" 2> "$WORK/stderr"); status=$?
  err=$(cat "$WORK/stderr")
}
bash_input() {
  printf '{"hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":%s}}' "$(json_string "$1")"
}

# §cases: every case of the table
denied=0
allowed=0
while IFS="$TAB" read -r expectation name command; do
  case "$expectation" in '' | '#'*) continue ;; esac
  decide "$(bash_input "$(heredoc_command "$command")")"
  [ "$status" = 0 ] || fail "$name: the hook exited with status $status"
  [ -z "$err" ] || fail "$name: the hook wrote to standard error: $err"
  case "$expectation" in
    allow) allowed=$((allowed + 1)); [ -z "$out" ] || fail "$name: expected no output, got: $out" ;;
    deny-empty)
      denied=$((denied + 1))
      printf '%s' "$out" | grep -q '"permissionDecision":"deny"' || fail "$name: expected a denial, got: $out"
      printf '%s' "$out" | grep -q 'has an empty heredoc' || fail "$name: the reason names the empty heredoc, got: $out" ;;
    deny-unterminated)
      denied=$((denied + 1))
      printf '%s' "$out" | grep -q '"permissionDecision":"deny"' || fail "$name: expected a denial, got: $out"
      printf '%s' "$out" | grep -q 'never appears' || fail "$name: the reason names the missing terminator, got: $out" ;;
  esac
done < "$CASES"
[ "$denied" -gt 0 ] && [ "$allowed" -gt 0 ] || fail "no case was read from $CASES"

# §reason: hook event name and the core's text
decide "$(bash_input "$(heredoc_command 'cat > f.md <<EOF<NL>EOF')")"
printf '%s' "$out" | grep -q '"hookEventName":"PreToolUse"' || fail "the output names PreToolUse: $out"
printf '%s' "$out" | grep -q 'Write the body, or write the file with the file tool' || fail "the reason names the fix: $out"

# §spared: other tools and inputs that are not a command
for input in \
  '{"hook_event_name":"PreToolUse","tool_name":"Write","tool_input":{"command":"cat <<EOF"}}' \
  '{"hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{}}' \
  '{"hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":42}}'; do
  decide "$input"
  [ "$status" = 0 ] && [ -z "$out" ] || fail "no verdict for $input, got: $out"
done

# §unreadable-input: status 1 and a note, nothing denied
for input in 'null' 'not json'; do
  decide "$input"
  [ "$status" = 1 ] || fail "input $input: the hook must exit with status 1, got $status"
  [ -z "$out" ] || fail "input $input: nothing may be denied, got: $out"
  printf '%s' "$err" | grep -q '^hook input unreadable' || fail "input $input: the hook must note the unreadable input, got: $err"
done

echo "PASS: claude heredoc-guard"
