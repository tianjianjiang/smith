#!/bin/bash
# The successor of a foreground session hosted in Orca: `orca agent launch`,
# behind a profile guard. `claude` and `orca` are stubs on PATH; no real
# session starts. See docs/smith-ctx-claude/scripts/enforce-clear.sh/spec.md
# EC-8 to EC-10.
HERE="$(cd "$(dirname "$0")" && pwd)"
HOOK="$HERE/../enforce-clear.sh"
STATE_SCRIPT="$HERE/../ctx-reset-state.sh"
source "$HERE/../lib-context.sh"

readonly CRITICAL_PCT=60
readonly SONNET_4_CONTEXT_TOKENS=200000
readonly LABEL=zq_orca_label
readonly NULL_ACCOUNT='{"ok":true,"result":{"accounts":[],"activeAccountId":null}}'

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: enforce-clear-orca-launch - $1"; }

new_sandbox() {
  TMP=$(mktemp -d)
  mkdir -p "$TMP/.claude/plans" "$TMP/bin"
  export HOME="$TMP"
  export _SMITH_PPID=12345
  export ORCA_TERMINAL_HANDLE=term_stub
  unset CLAUDE_CONFIG_DIR CLAUDE_JOB_DIR CTX_CONTEXT_CRITICAL_PCT CTX_AUTO_RESET_DISPATCH
  CLAUDE_LOG="$TMP/claude-calls.log"
  ORCA_LOG="$TMP/orca-calls.log"
  RESTORE_FLAG="$TMP/.claude/plans/.pending-memory-restore-20260101T010000-1"
  PHYSICAL_KEY=$(session_key "" "$(cd "$TMP" && pwd -P)")
  write_fake_claude
  write_fake_orca 0 "$NULL_ACCOUNT" 0 "launched"
}

write_fake_claude() {
  printf '#!/bin/bash\necho "$@" >> "%s"\necho "backgrounded · abc12345"\n' "$CLAUDE_LOG" > "$TMP/bin/claude"
  chmod +x "$TMP/bin/claude"
}

# write_fake_orca «account query status» «account query output» «launch status» «launch output»
write_fake_orca() {
  printf '%s' "$2" > "$TMP/account.json"
  printf '#!/bin/bash\ncase "$1 $2" in\n  "account list") echo "account list $*" >> "%s"; cat "%s"; exit %s ;;\n  "agent launch") printf "%%s\\n" "$*" >> "%s"; echo "%s"; exit %s ;;\nesac\nexit 2\n' \
    "$ORCA_LOG" "$TMP/account.json" "$1" "$ORCA_LOG.launch" "$4" "$3" > "$TMP/bin/orca"
  chmod +x "$TMP/bin/orca"
}

launches_of_orca() { [ -f "$ORCA_LOG.launch" ] && wc -l < "$ORCA_LOG.launch" | tr -d ' ' || echo 0; }
calls_of_claude() { [ -f "$CLAUDE_LOG" ] && wc -l < "$CLAUDE_LOG" | tr -d ' ' || echo 0; }

make_transcript() {
  local tokens=$((SONNET_4_CONTEXT_TOKENS * $1 / 100))
  printf '%s\n' "{\"type\":\"assistant\",\"message\":{\"role\":\"assistant\",\"model\":\"claude-sonnet-4-20250514\",\"usage\":{\"input_tokens\":$tokens,\"output_tokens\":0}}}" > "$TMP/transcript.jsonl"
}

stop_of() {
  printf '%s' "{\"stop_hook_active\":$2,\"cwd\":\"$TMP\",\"session_id\":\"$1\",\"transcript_path\":\"$TMP/transcript.jsonl\"}" | PATH="$TMP/bin:$PATH" bash "$HOOK"
}

reach_checkpointed_by_the_hook() {
  make_transcript "$CRITICAL_PCT"
  FIRST_BLOCK=$(stop_of s1 false)
  printf 'smith-checkpoint\n2026-01-01T01:00:00+0000\n%s\n%s\n%s\n' "$(cd "$TMP" && pwd -P)" "$LABEL" "$PHYSICAL_KEY" > "$RESTORE_FLAG"
  "$STATE_SCRIPT" s1 checkpoint-written "label=$LABEL" "flag=$RESTORE_FLAG" > /dev/null
}

code_of() {
  printf '%s' "$1" | jq -r '(.reason // .systemMessage // "") | capture("^\\[(?<c>[A-Z_]+)\\]").c // "none"'
}

# EC-8: a foreground session in an Orca host with the profile shown to stay the same
new_sandbox
reach_checkpointed_by_the_hook
[ "$(code_of "$FIRST_BLOCK")" = SMITH_CTX_AUTO_RESET_BLOCKED ] || fail "the first block should carry the auto-reset code: $FIRST_BLOCK"
OUT=$(stop_of s1 false)
[ "$(launches_of_orca)" -eq 1 ] || fail "orca agent launch should be called once, got $(launches_of_orca)"
LAUNCH=$(cat "$ORCA_LOG.launch")
case "$LAUNCH" in "agent launch --agent claude --worktree current --prompt "*"$LABEL"*) ;; *) fail "the launch should name the agent, the worktree and a prompt with the label: $LAUNCH" ;; esac
[ "$(calls_of_claude)" -eq 0 ] || fail "claude should not be called in an Orca host"
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "a recognized launch should block once: $OUT"
[ "$(code_of "$OUT")" = SMITH_CTX_CONTINUED ] || fail "the block should carry the continued code: $OUT"
[ "$("$STATE_SCRIPT" s1 show)" = "state=continued" ] || fail "the session should be continued"
[ "$("$STATE_SCRIPT" s1 show-field successor)" = orca ] || fail "the successor should be recorded as orca"
[ -f "$TMP/.claude/plans/.consumed-memory-restore-20260101T010000-1" ] || fail "the restore flag should be consumed"
OUT=$(stop_of s1 true)
[ "$(launches_of_orca)" -eq 1 ] || fail "a later stop should not launch again"
[ "$(code_of "$OUT")" = SMITH_CTX_ALREADY_CONTINUED ] || fail "a later stop should give the already-continued notice: $OUT"
pass "a foreground Orca session at the threshold gets one successor from orca agent launch, and claude is not called"

# EC-8: a background session keeps claude --bg
new_sandbox
export CLAUDE_JOB_DIR="$TMP"
reach_checkpointed_by_the_hook
stop_of s1 false > /dev/null
[ "$(calls_of_claude)" -eq 1 ] || fail "a background session should call claude once, got $(calls_of_claude)"
[ "$(launches_of_orca)" -eq 0 ] || fail "a background session should not call orca agent launch"
[ ! -e "$ORCA_LOG" ] || fail "a background session should not ask orca about accounts"
pass "a background session in an Orca host keeps claude --bg"

# EC-9: every case where the profile is not shown to stay the same starts no successor
assert_no_successor() {
  local description=$1
  reach_checkpointed_by_the_hook
  [ "$(code_of "$FIRST_BLOCK")" = none ] || fail "$description: the first block should be the uncoded one: $FIRST_BLOCK"
  case "$(printf '%s' "$FIRST_BLOCK" | jq -r .reason)" in *"/clear"*) ;; *) fail "$description: the block should tell to /clear: $FIRST_BLOCK" ;; esac
  OUT=$(stop_of s1 false)
  [ "$(launches_of_orca)" -eq 0 ] || fail "$description: orca agent launch should not be called"
  [ "$(calls_of_claude)" -eq 0 ] || fail "$description: claude should not be called"
  [ "$(code_of "$OUT")" = SMITH_CTX_CHECKPOINT_WRITTEN ] || fail "$description: the stop should give the checkpoint-written notice: $OUT"
  [ -f "$RESTORE_FLAG" ] || fail "$description: the restore flag should stay for /clear"
}

new_sandbox
export CLAUDE_CONFIG_DIR="$TMP/.claude"
assert_no_successor "a profile variable is set in the hook"
[ ! -e "$ORCA_LOG" ] || fail "a set profile variable should end the guard before orca is asked"

new_sandbox
write_fake_orca 0 '{"ok":true,"result":{"accounts":[{"id":"a1"}],"activeAccountId":"a1"}}' 0 launched
assert_no_successor "Orca selects an account"

new_sandbox
write_fake_orca 1 '' 0 launched
assert_no_successor "the account query fails"

new_sandbox
write_fake_orca 0 '{"ok":true,"result":{"accounts":[]}}' 0 launched
assert_no_successor "the answer names no active account"

new_sandbox
write_fake_orca 0 'not json' 0 launched
assert_no_successor "the answer is not JSON"
pass "no successor starts when the profile is not shown to stay the same, and the user is told to /clear"

# EC-10: outside Orca, and CTX_AUTO_RESET_DISPATCH=0, nothing changes
new_sandbox
unset ORCA_TERMINAL_HANDLE
assert_no_successor "a foreground session outside Orca"
[ ! -e "$ORCA_LOG" ] || fail "a session outside Orca should not ask orca"

new_sandbox
export CTX_AUTO_RESET_DISPATCH=0
assert_no_successor "dispatch turned off"
pass "a foreground session outside Orca, or with dispatch off, gets today's texts and no launch"

# A failing launch is reported and never retried
new_sandbox
write_fake_orca 0 "$NULL_ACCOUNT" 1 "orca is not running"
reach_checkpointed_by_the_hook
OUT=$(stop_of s1 false)
[ "$(code_of "$OUT")" = SMITH_CTX_DISPATCH_FAILED ] || fail "a failed launch should give the dispatch-failed code: $OUT"
case "$(printf '%s' "$OUT" | jq -r .systemMessage)" in *"orca is not running"*"/clear"*) ;; *) fail "the notice should give the reason and /clear: $OUT" ;; esac
[ -f "$RESTORE_FLAG" ] || fail "the restore flag should stay for /clear"
OUT=$(stop_of s1 true)
[ "$(launches_of_orca)" -eq 1 ] || fail "a failed launch should never be retried"
pass "a failed Orca launch is reported with its reason, keeps the restore flag and is not retried"

# The notices that say no session was started name the session that would have run
text_of() { printf '%s' "$1" | jq -r '.systemMessage // .reason // ""'; }

expect_orca_noun() {
  local description=$1 output=$2 code=$3
  [ "$(code_of "$output")" = "$code" ] || fail "$description: wanted $code: $output"
  case "$(text_of "$output")" in *"new Orca session"*) ;; *) fail "$description: the notice should name a new Orca session: $output" ;; esac
  case "$(text_of "$output")" in *"background session"*) fail "$description: the notice should not name a background session: $output" ;; esac
}

blocked_once_in_an_orca_host() {
  new_sandbox
  make_transcript "$CRITICAL_PCT"
  FIRST_BLOCK=$(stop_of s1 false)
}

blocked_once_in_an_orca_host
mv "$TMP/transcript.jsonl" "$TMP/moved-transcript.jsonl"
expect_orca_noun "an unreadable transcript" "$(stop_of s1 true)" SMITH_CTX_TRANSCRIPT_UNREADABLE

blocked_once_in_an_orca_host
make_transcript $((CRITICAL_PCT - 1))
jq -cn --arg error "$(printf '%s' "$FIRST_BLOCK" | jq -r .reason)" '{type:"system",subtype:"stop_hook_summary",toolUseID:"batch-1",hookErrors:[$error]}' >> "$TMP/transcript.jsonl"
expect_orca_noun "a context below the threshold after the block" "$(stop_of s1 true)" SMITH_CTX_CONTEXT_NO_LONGER_CRITICAL

blocked_once_in_an_orca_host
expect_orca_noun "no checkpoint after the block" "$(stop_of s1 true)" SMITH_CTX_NO_CHECKPOINT

new_sandbox
reach_checkpointed_by_the_hook
make_transcript 0
expect_orca_noun "a checkpoint with an unmeasurable context" "$(stop_of s1 false)" SMITH_CTX_CONTEXT_UNMEASURED

new_sandbox
reach_checkpointed_by_the_hook
"$STATE_SCRIPT" s1 stop high=1 active=0 dispatch=on worked=0 > /dev/null
expect_orca_noun "a launch that was never reported" "$(stop_of s1 true)" SMITH_CTX_ALREADY_CONTINUED
pass "in an Orca host the notices that no session was started name a new Orca session"

new_sandbox
export CLAUDE_JOB_DIR="$TMP"
make_transcript "$CRITICAL_PCT"
stop_of s1 false > /dev/null
OUT=$(stop_of s1 true)
[ "$(code_of "$OUT")" = SMITH_CTX_NO_CHECKPOINT ] || fail "a background session: wanted the no-checkpoint code: $OUT"
case "$(text_of "$OUT")" in *"background session"*) ;; *) fail "a background session: the notice should still name a background session: $OUT" ;; esac
pass "in a background session the notice still names a background session"

echo "PASS: enforce-clear-orca-launch"
