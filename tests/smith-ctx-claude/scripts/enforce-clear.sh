#!/bin/bash
# Each section runs in its own subshell and keeps its own helpers: the hook
# with the dispatch off, then with it on, then the recorded session state,
# the state with the dispatch, and the Orca launch of the successor.
(
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
HOOK="$HERE/../../../smith-ctx-claude/scripts/enforce-clear.sh"
source "$HERE/../../../tools/test/helpers/set-aside.sh"

readonly DEFAULT_CRITICAL_PCT=60
readonly SONNET_4_CONTEXT_TOKENS=200000

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: enforce-clear - $1"; }

TMP=$(scratch_folder)
mkdir -p "$TMP/plans"
export CLAUDE_CONFIG_DIR="$TMP"
export _SMITH_PPID=12345
export CLAUDE_JOB_DIR="$TMP"
export CTX_AUTO_RESET_DISPATCH=0
unset CTX_CONTEXT_CRITICAL_PCT

make_transcript() {
  local pct=$1
  local tokens=$((SONNET_4_CONTEXT_TOKENS * pct / 100))
  printf '%s\n' "{\"type\":\"assistant\",\"message\":{\"role\":\"assistant\",\"model\":\"claude-sonnet-4-20250514\",\"usage\":{\"input_tokens\":$tokens,\"output_tokens\":0}}}" > "$TMP/transcript.jsonl"
}

run_hook() {
  printf '%s' "{\"cwd\":\"$TMP\",\"session_id\":\"s1\",\"transcript_path\":\"$TMP/transcript.jsonl\"}" | bash "$HOOK"
}

make_transcript $((DEFAULT_CRITICAL_PCT - 1))
OUT=$(run_hook)
[ -z "$OUT" ] || fail "one point below the critical threshold should produce no output: $OUT"
pass "below threshold silent"

make_transcript "$DEFAULT_CRITICAL_PCT"
OUT=$(run_hook)
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "the critical threshold should block: $OUT"
[ "$(printf '%s' "$OUT" | jq -r .reason)" = "Context at ${DEFAULT_CRITICAL_PCT}%. Checkpoint this session, then /clear." ] || fail "unexpected reason: $OUT"
pass "critical blocks with checkpoint reason"

printf '%s' "$OUT" | grep -q 'body=' && fail "hook output must not name a body file: $OUT"
printf '%s' "$OUT" | grep -q 'Checkpoint Parameters' && fail "hook output must not carry checkpoint parameters: $OUT"
pass "output names no checkpoint parameters"

printf '%s' '{"stop_hook_active":true}' | bash "$HOOK" > "$TMP/out" 2>&1
[ ! -s "$TMP/out" ] || fail "stop_hook_active should be silent"
pass "stop_hook_active silent"

STATE_FILE="$TMP/plans/.plan-state-$(source "$HERE/../../../smith-ctx-claude/scripts/lib-context.sh" && plan_state_key "$TMP")"
FLAG_FILE="$TMP/plans/.pending-reload-$(source "$HERE/../../../smith-ctx-claude/scripts/lib-context.sh" && session_key "" "$TMP")"

make_transcript "$DEFAULT_CRITICAL_PCT"
open_items=("- [ ] top-level open" "  - [ ] nested open")
{ printf '# Plan\n\n- [x] done\n'; printf '%s\n' "${open_items[@]}"; } > "$TMP/plan.md"
printf 's1\n%s\n0\n\n%s\n' "$TMP/transcript.jsonl" "$TMP/plan.md" > "$STATE_FILE"
OUT=$(run_hook)
[ "$(printf '%s' "$OUT" | jq -r .reason)" = "Context at ${DEFAULT_CRITICAL_PCT}% (${#open_items[@]} pending). Checkpoint this session, then /clear." ] || fail "pending plan reason: $OUT"
pass "pending plan reason counts its unchecked items"
[ "$(sed -n 1p "$FLAG_FILE")" = "$TMP/plan.md" ] || fail "pending reload flag should name the plan: $(cat "$FLAG_FILE")"
[ "$(sed -n 5p "$FLAG_FILE")" = plan-pending ] || fail "pending reload flag type: $(cat "$FLAG_FILE")"
pass "pending plan reload flag names the plan"

make_transcript "$DEFAULT_CRITICAL_PCT"
printf '# Plan\n\n- [x] done\n' > "$TMP/plan.md"
printf 's1\n%s\n0\n\n%s\n' "$TMP/transcript.jsonl" "$TMP/plan.md" > "$STATE_FILE"
OUT=$(run_hook)
[ "$(printf '%s' "$OUT" | jq -r .reason)" = "Context at ${DEFAULT_CRITICAL_PCT}% (plan completed). Checkpoint this session, then /clear." ] || fail "completed plan reason: $OUT"
pass "completed plan reason says plan completed"

make_transcript "$DEFAULT_CRITICAL_PCT"
printf 's1\n%s\n0\n\n%s\n' "$TMP/transcript.jsonl" "$TMP/missing.md" > "$STATE_FILE"
OUT=$(run_hook)
[ "$(printf '%s' "$OUT" | jq -r .reason)" = "Context at ${DEFAULT_CRITICAL_PCT}%. Checkpoint this session, then /clear." ] || fail "deleted plan reason: $OUT"
pass "deleted plan reason names no plan"
[ "$(sed -n 5p "$FLAG_FILE")" = no-plan ] || fail "deleted plan reload flag type: $(cat "$FLAG_FILE")"
pass "deleted plan reload flag type is no-plan"

reset_flags() { set_aside "$STATE_FILE" "$FLAG_FILE" "$FLAG_FILE.exit-marker"; }
readonly NO_PLAN_REASON="Context at ${DEFAULT_CRITICAL_PCT}%. Checkpoint this session, then /clear."

reset_flags
make_transcript "$DEFAULT_CRITICAL_PCT"
OUT=$(run_hook)
STATUS=$?
[ "$STATUS" -eq 0 ] || fail "a block should exit 0, got $STATUS"
[ "$(printf '%s' "$OUT" | jq -c 'keys')" = '["decision","hookSpecificOutput","reason"]' ] || fail "unexpected block keys: $OUT"
[ "$(printf '%s' "$OUT" | jq -r .hookSpecificOutput.hookEventName)" = Stop ] || fail "block should name the Stop event: $OUT"
case "$(printf '%s' "$OUT" | jq -r .hookSpecificOutput.additionalContext)" in
  "Session: "*) ;;
  *) fail "additional context should open with the session summary: $OUT" ;;
esac
pass "block exits 0 with decision, reason and a session summary"

[ "$(sed -n 2p "$FLAG_FILE")" = s1 ] || fail "reload flag should name the session: $(cat "$FLAG_FILE")"
sed -n 3p "$FLAG_FILE" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}[+-][0-9]{4}$' || fail "reload flag timestamp: $(cat "$FLAG_FILE")"
[ "$(sed -n 4p "$FLAG_FILE")" = "$TMP" ] || fail "reload flag should name the working directory: $(cat "$FLAG_FILE")"
pass "reload flag names the session, a timestamp and the working directory"
! ls "$TMP"/session-facts-*.md >/dev/null 2>&1 || fail "a block must leave no session facts file in the job folder: nothing reads it"
pass "block leaves no session facts file"

reset_flags
OUT=$(printf '%s' "{\"cwd\":\"$TMP\",\"transcript_path\":\"$TMP/transcript.jsonl\"}" | bash "$HOOK")
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "an input without a session id should still block at the threshold: $OUT"
[ "$(sed -n 4p "$FLAG_FILE")" = "$TMP" ] || fail "an input without a session id should still record the working directory: $(cat "$FLAG_FILE")"
pass "an input without a session id keeps every other field"

reset_flags
mkdir -p "$TMP/no-facts/smith-ctx-claude/scripts" "$TMP/no-facts/smith-checkpoint/scripts"
cp "$HERE/../../../smith-ctx-claude/scripts/tests"/../*.sh "$TMP/no-facts/smith-ctx-claude/scripts/"
printf '#!/bin/bash\nexit 0\n' > "$TMP/no-facts/smith-checkpoint/scripts/extract-session-facts.sh"
chmod +x "$TMP/no-facts/smith-checkpoint/scripts/extract-session-facts.sh"
OUT=$(printf '%s' "{\"cwd\":\"$TMP\",\"session_id\":\"s1\",\"transcript_path\":\"$TMP/transcript.jsonl\"}" | bash "$TMP/no-facts/smith-ctx-claude/scripts/enforce-clear.sh")
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "a block is expected when the facts script prints nothing: $OUT"
[ "$(printf '%s' "$OUT" | jq -r '.hookSpecificOutput | has("additionalContext")')" = false ] || fail "no session summary should be given when the facts script prints nothing: $OUT"
pass "a facts script that prints nothing gives no session summary"

reset_flags
OUT=$(printf '%s' "{\"cwd\":\"$TMP\",\"session_id\":\"s1\",\"transcript_path\":\"$TMP/missing.jsonl\"}" | bash "$HOOK")
STATUS=$?
[ "$STATUS" -eq 0 ] && [ -z "$OUT" ] || fail "a missing transcript should be silent with exit 0: status $STATUS, $OUT"
[ ! -e "$FLAG_FILE" ] || fail "a missing transcript should leave no reload flag"
pass "missing transcript silent, no reload flag"

OUT=$(printf '%s' "{\"cwd\":\"$TMP\",\"session_id\":\"s1\"}" | bash "$HOOK")
STATUS=$?
[ "$STATUS" -eq 0 ] && [ -z "$OUT" ] || fail "an input without a transcript path should be silent with exit 0: status $STATUS, $OUT"
pass "no transcript path silent"

reset_flags
make_transcript "$DEFAULT_CRITICAL_PCT"
printf '\ns1\n' > "$FLAG_FILE"
: > "$FLAG_FILE.exit-marker"
OUT=$(run_hook)
[ -z "$OUT" ] || fail "an exit marker of the same session should allow the stop: $OUT"
[ ! -e "$FLAG_FILE.exit-marker" ] || fail "the exit marker should be consumed"
pass "exit marker of the same session allows the stop once"

printf '\ns1\n' > "$FLAG_FILE"
: > "$FLAG_FILE.exit-marker"
OUT=$(SMITH_PLAN_LIB="$TMP/no-plan-library.sh" run_hook 2>&1)
[ -z "$OUT" ] || fail "without the plan library an exit marker of the same session should still allow the stop: $OUT"
[ ! -e "$FLAG_FILE.exit-marker" ] || fail "without the plan library the exit marker should still be consumed"
pass "exit marker consumed without the plan library"

printf '\nother-session\n' > "$FLAG_FILE"
: > "$FLAG_FILE.exit-marker"
OUT=$(run_hook)
[ "$(printf '%s' "$OUT" | jq -r .reason)" = "$NO_PLAN_REASON" ] || fail "an exit marker of another session should still block: $OUT"
[ ! -e "$FLAG_FILE.exit-marker" ] || fail "the exit marker of another session should be consumed"
pass "exit marker of another session still blocks"

reset_flags
readonly LOWERED_PCT=$((DEFAULT_CRITICAL_PCT - 10))
readonly RAISED_PCT=$((DEFAULT_CRITICAL_PCT + 10))
make_transcript "$LOWERED_PCT"
OUT=$(CTX_CONTEXT_CRITICAL_PCT=$LOWERED_PCT run_hook)
[ "$(printf '%s' "$OUT" | jq -r .reason)" = "Context at ${LOWERED_PCT}%. Checkpoint this session, then /clear." ] || fail "a lowered threshold should block at its own value: $OUT"
make_transcript "$DEFAULT_CRITICAL_PCT"
OUT=$(CTX_CONTEXT_CRITICAL_PCT=$RAISED_PCT run_hook)
[ -z "$OUT" ] || fail "a raised threshold should be silent at the default value: $OUT"
pass "threshold follows CTX_CONTEXT_CRITICAL_PCT"

reset_flags
mkdir -p "$TMP/bin"
printf '#!/bin/sh\necho "$@" >> "%s"\n' "$TMP/orca-calls.log" > "$TMP/bin/orca"
chmod +x "$TMP/bin/orca"
make_transcript "$DEFAULT_CRITICAL_PCT"
OUT=$(PATH="$TMP/bin:$PATH" ORCA_TERMINAL_HANDLE=term_characterization run_hook)
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "inside an Orca terminal the critical threshold should still block: $OUT"
[ "$(printf '%s' "$OUT" | jq -r .reason)" = "$NO_PLAN_REASON" ] || fail "inside an Orca terminal the reason should be unchanged: $OUT"
[ ! -e "$TMP/orca-calls.log" ] || fail "the hook should not call orca: $(cat "$TMP/orca-calls.log")"
pass "inside an Orca terminal the block is unchanged and orca is not called"
) || exit 1

(
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
HOOK="$HERE/../../../smith-ctx-claude/scripts/enforce-clear.sh"
source "$HERE/../../../smith-ctx-claude/scripts/lib-plan.sh"
source "$HERE/../../../tools/test/helpers/set-aside.sh"

readonly DEFAULT_CRITICAL_PCT=60
readonly SONNET_4_CONTEXT_TOKENS=200000
readonly LABEL=zq_dispatch_probe_label
readonly BACKGROUND_ID=abc12345
readonly OLDER=202601010000.00
readonly NEWER=202601010100.00

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: enforce-clear - $1"; }

TMP=$(scratch_folder)
mkdir -p "$TMP/plans" "$TMP/bin" "$TMP/failing-bin" "$TMP/silent-bin"
export CLAUDE_CONFIG_DIR="$TMP"
export _SMITH_PPID=12345
export CLAUDE_JOB_DIR="$TMP"
unset CTX_CONTEXT_CRITICAL_PCT CTX_AUTO_RESET_DISPATCH

PHYSICAL_TMP=$(cd "$TMP" && pwd -P)
CWD_KEY=$(session_key "" "$TMP")
PHYSICAL_KEY=$(session_key "" "$PHYSICAL_TMP")
PENDING_RELOAD="$TMP/plans/.pending-reload-$CWD_KEY"
RESTORE_FLAG="$TMP/plans/.pending-memory-restore-20260101T010000-1"
STATE_FILE="$TMP/plans/.plan-state-$(plan_state_key "$TMP")"
CALLS_LOG="$TMP/claude-calls.log"
OTHER_PROGRAMS_LOG="$TMP/other-programs.log"

write_fake_claude() {
  local folder=$1 exit_status=$2 output=$3
  cat > "$folder/claude" <<EOF
#!/bin/bash
stdin_kind=other
[ -p /dev/stdin ] && stdin_kind=pipe
[ -c /dev/stdin ] && stdin_kind=character-device
{ printf 'call cwd=%s stdin=%s\n' "\$PWD" "\$stdin_kind"; printf '%s\n' "\$@"; } >> "$CALLS_LOG"
printf '%s' "\${@: -1}" > "$CALLS_LOG.last"
printf '%s' "\${@: -2:1}" > "$CALLS_LOG.penultimate"
printf '%s\n' "$output"
exit $exit_status
EOF
  chmod +x "$folder/claude"
}

write_fake_other_program() {
  local folder=$1 name=$2
  printf '#!/bin/sh\necho "%s $*" >> "%s"\n' "$name" "$OTHER_PROGRAMS_LOG" > "$folder/$name"
  chmod +x "$folder/$name"
}

write_fake_claude "$TMP/bin" 0 "backgrounded · $BACKGROUND_ID"
write_fake_claude "$TMP/failing-bin" 1 "error: background sessions are unavailable"
write_fake_claude "$TMP/silent-bin" 0 "started"
mkdir -p "$TMP/scripted-bin"
FAKE_STDOUT="$TMP/fake-stdout"
FAKE_STDERR="$TMP/fake-stderr"
cat > "$TMP/scripted-bin/claude" <<EOF
#!/bin/bash
printf 'call cwd=%s\n' "\$PWD" >> "$CALLS_LOG"
printf '%s\n' "\$@" >> "$CALLS_LOG"
[ -f "$FAKE_STDOUT" ] && cat "$FAKE_STDOUT"
[ -f "$FAKE_STDERR" ] && cat "$FAKE_STDERR" >&2
exit 1
EOF
chmod +x "$TMP/scripted-bin/claude"
for folder in "$TMP/bin" "$TMP/failing-bin" "$TMP/silent-bin" "$TMP/scripted-bin"; do
  for program in orca osascript tmux; do write_fake_other_program "$folder" "$program"; done
done

make_transcript() {
  local pct=$1
  local tokens=$((SONNET_4_CONTEXT_TOKENS * pct / 100))
  printf '%s\n' "{\"type\":\"assistant\",\"message\":{\"role\":\"assistant\",\"model\":\"claude-sonnet-4-20250514\",\"usage\":{\"input_tokens\":$tokens,\"output_tokens\":0}}}" > "$TMP/transcript.jsonl"
}

HOOK_ENV=()

run_hook() {
  printf '%s' "{\"cwd\":\"$TMP\",\"session_id\":\"s1\",\"transcript_path\":\"$TMP/transcript.jsonl\"}" | env "${HOOK_ENV[@]}" bash "$HOOK"
}

run_continuing_stop() {
  local permission_mode=${1:-}
  local mode_field=""
  [ -n "$permission_mode" ] && mode_field=",\"permission_mode\":\"$permission_mode\""
  printf '%s' "{\"stop_hook_active\":true,\"cwd\":\"$TMP\",\"session_id\":\"s1\",\"transcript_path\":\"$TMP/transcript.jsonl\"$mode_field}" | env "${HOOK_ENV[@]}" bash "$HOOK"
}

write_pending_reload() {
  printf '\ns1\n2026-01-01T00:00:00+0000\n%s\nno-plan\n' "$TMP" > "$PENDING_RELOAD"
  touch -t "$OLDER" "$PENDING_RELOAD"
}

write_restore_flag() {
  local label=$1 key=$2 stamp=${3:-$NEWER}
  printf 'smith-checkpoint\n2026-01-01T01:00:00+0000\n%s\n%s\n%s\n' "$PHYSICAL_TMP" "$label" "$key" > "$RESTORE_FLAG"
  touch -t "$stamp" "$RESTORE_FLAG"
}

reset_state() {
  set_aside "$TMP"/plans/.[!.]* "$CALLS_LOG" "$CALLS_LOG.last" "$CALLS_LOG.penultimate" "$OTHER_PROGRAMS_LOG"
  make_transcript "$DEFAULT_CRITICAL_PCT"
}

call_count() {
  [ -f "$CALLS_LOG" ] || { echo 0; return; }
  grep -c '^call cwd=' "$CALLS_LOG"
}

call_arguments() {
  sed -n '2,$p' "$CALLS_LOG"
}

expect_no_dispatch() {
  local description=$1 output=$2 status=$3
  [ "$status" -eq 0 ] || fail "$description: exit status should be 0, got $status"
  [ -z "$output" ] || fail "$description: should print nothing: $output"
  [ "$(call_count)" -eq 0 ] || fail "$description: claude should not be called: $(cat "$CALLS_LOG")"
  [ ! -e "$OTHER_PROGRAMS_LOG" ] || fail "$description: no other program should be called: $(cat "$OTHER_PROGRAMS_LOG")"
}

expect_no_checkpoint_notice() {
  local description=$1 output=$2 status=$3
  [ "$status" -eq 0 ] || fail "$description: exit status should be 0, got $status"
  [ "$(call_count)" -eq 0 ] || fail "$description: claude should not be called: $(cat "$CALLS_LOG")"
  [ ! -e "$OTHER_PROGRAMS_LOG" ] || fail "$description: no other program should be called: $(cat "$OTHER_PROGRAMS_LOG")"
  [ "$(printf '%s' "$output" | jq -r 'has("decision")' 2>/dev/null)" = false ] || fail "$description: the notice must not block: $output"
  local message
  message=$(printf '%s' "$output" | jq -r '.systemMessage // empty' 2>/dev/null)
  case "$message" in "[SMITH_CTX_NO_CHECKPOINT] "*) ;; *) fail "$description: the notice should start with its code: $output" ;; esac
  case "$message" in
    *"no checkpoint"*"/clear"*) ;;
    *) fail "$description: should say that no checkpoint was written and that /clear still works: $output" ;;
  esac
}

readonly UNCHANGED_REASON="Context at ${DEFAULT_CRITICAL_PCT}%. Checkpoint this session, then /clear."
readonly MISSING_PLAN_LIB="$TMP/missing-lib-plan.sh"

expect_step_off() {
  local description=$1
  shift
  HOOK_ENV=("$@")
  reset_state
  make_transcript "$DEFAULT_CRITICAL_PCT"
  write_pending_reload
  write_restore_flag "$LABEL" "$PHYSICAL_KEY"
  OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
  STATUS=$?
  expect_no_dispatch "$description, matching fresh flag" "$OUT" "$STATUS"
  [ -f "$RESTORE_FLAG" ] || fail "$description: the restore flag should stay"
  set_aside "$RESTORE_FLAG"
  OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
  STATUS=$?
  expect_no_dispatch "$description, no checkpoint after the block" "$OUT" "$STATUS"
  OUT=$(PATH="$TMP/bin:$PATH" run_hook)
  [ "$(printf '%s' "$OUT" | jq -r .reason)" = "$UNCHANGED_REASON" ] || fail "$description: the block reason should be unchanged: $OUT"
  [ "$(call_count)" -eq 0 ] || fail "$description: a block should not call claude"
  [ ! -e "/tmp/session-facts-$CWD_KEY.md" ] || fail "$description: a block must leave no session facts file in /tmp"
  HOOK_ENV=()
}

expect_step_off "foreground session" -u CLAUDE_JOB_DIR
pass "a foreground session dispatches nothing, keeps the block reason and prints no notice"
expect_step_off "background session with the switch set to 0" CTX_AUTO_RESET_DISPATCH=0
pass "the switch set to 0 turns the step off in a background session"
expect_step_off "missing plan library" SMITH_PLAN_LIB="$MISSING_PLAN_LIB"
pass "without the shared restore wording the step stays off"

for value in "" 1 true; do
  reset_state
  write_pending_reload
  write_restore_flag "$LABEL" "$PHYSICAL_KEY"
  if [ -z "$value" ]; then
    OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
  else
    OUT=$(PATH="$TMP/bin:$PATH" CTX_AUTO_RESET_DISPATCH=$value run_continuing_stop acceptEdits)
  fi
  [ "$(call_count)" -eq 1 ] || fail "switch ${value:-unset}: a background session should dispatch, got $(call_count) calls: $OUT"
done
pass "unset, 1 and true all leave the step on in a background session"

reset_state
make_transcript "$DEFAULT_CRITICAL_PCT"
OUT=$(PATH="$TMP/bin:$PATH" run_hook)
STATUS=$?
[ "$STATUS" -eq 0 ] || fail "switch on, block should exit 0, got $STATUS"
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "switch on, the critical threshold should still block: $OUT"
[ "$(printf '%s' "$OUT" | jq -r .reason)" = "[SMITH_CTX_AUTO_RESET_BLOCKED] Context at ${DEFAULT_CRITICAL_PCT}%. Checkpoint this session; a fresh background session then continues from the checkpoint." ] || fail "switch on, unexpected reason: $OUT"
[ "$(printf '%s' "$OUT" | jq -c 'keys')" = '["decision","hookSpecificOutput","reason"]' ] || fail "switch on, unexpected block keys: $OUT"
[ -f "$PENDING_RELOAD" ] || fail "switch on, a block should still write the pending reload flag"
[ "$(call_count)" -eq 0 ] || fail "switch on, a block should not call claude: $(cat "$CALLS_LOG")"
pass "switch on: the block names the background continuation and dispatches nothing"

reset_state
make_transcript "$DEFAULT_CRITICAL_PCT"
open_items=("- [ ] top-level open" "  - [ ] nested open")
{ printf '# Plan\n\n- [x] done\n'; printf '%s\n' "${open_items[@]}"; } > "$TMP/plan.md"
printf 's1\n%s\n0\n\n%s\n' "$TMP/transcript.jsonl" "$TMP/plan.md" > "$STATE_FILE"
OUT=$(PATH="$TMP/bin:$PATH" run_hook)
[ "$(printf '%s' "$OUT" | jq -r .reason)" = "[SMITH_CTX_AUTO_RESET_BLOCKED] Context at ${DEFAULT_CRITICAL_PCT}% (${#open_items[@]} pending). Checkpoint this session; a fresh background session then continues from the checkpoint." ] || fail "switch on, pending plan reason: $OUT"
printf '# Plan\n\n- [x] done\n' > "$TMP/plan.md"
OUT=$(PATH="$TMP/bin:$PATH" run_hook)
[ "$(printf '%s' "$OUT" | jq -r .reason)" = "[SMITH_CTX_AUTO_RESET_BLOCKED] Context at ${DEFAULT_CRITICAL_PCT}% (plan completed). Checkpoint this session; a fresh background session then continues from the checkpoint." ] || fail "switch on, completed plan reason: $OUT"
pass "switch on: the plan forms of the status stay as today"

reset_state
make_transcript "$DEFAULT_CRITICAL_PCT"
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_hook)
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "switch on, stop_hook_active false should block: $OUT"
[ "$(call_count)" -eq 0 ] || fail "switch on, stop_hook_active false should not dispatch: $(cat "$CALLS_LOG")"
[ -f "$RESTORE_FLAG" ] || fail "switch on, stop_hook_active false should keep the restore flag"
make_transcript $((DEFAULT_CRITICAL_PCT - 1))
OUT=$(PATH="$TMP/bin:$PATH" run_hook)
STATUS=$?
expect_no_dispatch "switch on, below the threshold with a fresh flag" "$OUT" "$STATUS"
pass "switch on: a stop that is not a continuation blocks or stays silent and never dispatches"

reset_state
make_transcript "$DEFAULT_CRITICAL_PCT"
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
[ "$STATUS" -eq 0 ] || fail "dispatch should exit 0, got $STATUS"
[ "$(call_count)" -eq 1 ] || fail "dispatch should call claude once, got $(call_count)"
args=()
while IFS= read -r line; do args+=("$line"); done < <(call_arguments)
[ "${args[0]}" = --bg ] || fail "first argument should be --bg: ${args[*]}"
[ "${args[1]}" = "--name=2026-01-01T01:00 $LABEL" ] || fail "the name should be one --name= argument of exactly the checkpoint time to the minute, then the label: ${args[1]}"
[ "${args[2]}" = --permission-mode ] && [ "${args[3]}" = acceptEdits ] || fail "the permission mode of the input should be passed on: ${args[*]}"
[ "${args[4]}" = -- ] || fail "-- should follow the options: ${args[*]}"
[ "$(cat "$CALLS_LOG.penultimate")" = -- ] || fail "-- should come immediately before the prompt: $(cat "$CALLS_LOG.penultimate")"
PROMPT=$(cat "$CALLS_LOG.last")
case "$PROMPT" in *"$LABEL"*) ;; *) fail "the prompt should name the label: $PROMPT" ;; esac
case "$PROMPT" in *"$CHECKPOINT_READ_ONE_BACKEND"*) ;; *) fail "the prompt should carry the shared one-backend wording: $PROMPT" ;; esac
case "$PROMPT" in *"continue the work thread.") ;; *) fail "the prompt should end by telling the session to continue the work thread: $PROMPT" ;; esac
case "$(head -1 "$CALLS_LOG")" in
  "call cwd=$TMP "*|"call cwd=$PHYSICAL_TMP "*) ;;
  *) fail "claude should run in the hook's cwd: $(head -1 "$CALLS_LOG")" ;;
esac
case "$(head -1 "$CALLS_LOG")" in *" stdin=character-device") ;; *) fail "claude should read stdin from /dev/null: $(head -1 "$CALLS_LOG")" ;; esac
[ ! -e "$OTHER_PROGRAMS_LOG" ] || fail "no program other than claude should be called: $(cat "$OTHER_PROGRAMS_LOG")"
pass "dispatch runs claude --bg --name=«name» --permission-mode «mode» -- «prompt» in the hook's cwd"
[ ! -e "$RESTORE_FLAG" ] || fail "a successful dispatch should consume the restore flag"
[ -f "$PENDING_RELOAD" ] || fail "a successful dispatch should leave the pending reload file alone"
pass "a successful dispatch consumes the restore flag"
[ "$(printf '%s' "$OUT" | jq -r 'has("decision")')" = false ] || fail "a dispatch must not block: $OUT"
MESSAGE=$(printf '%s' "$OUT" | jq -r .systemMessage)
case "$MESSAGE" in "[SMITH_CTX_CONTINUED] "*) ;; *) fail "the system message should start with its code: $OUT" ;; esac
case "$MESSAGE" in *"$BACKGROUND_ID"*) ;; *) fail "the system message should name the background session id: $OUT" ;; esac
case "$MESSAGE" in *"${args[1]#--name=}"*) ;; *) fail "the system message should name the session name: $OUT" ;; esac
pass "a successful dispatch reports the id and the name in a system message"

OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
[ "$STATUS" -eq 0 ] && [ -z "$OUT" ] || fail "a second continuation stop should be silent: status $STATUS, $OUT"
[ "$(call_count)" -eq 1 ] || fail "a second continuation stop should not dispatch again, got $(call_count) calls"
pass "a second stop after a dispatch dispatches nothing"

reset_state
write_pending_reload
write_restore_flag "$LABEL" "$CWD_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop)
[ "$(call_count)" -eq 1 ] || fail "a flag keyed over the hook cwd should dispatch, got $(call_count) calls: $OUT"
args=()
while IFS= read -r line; do args+=("$line"); done < <(call_arguments)
[ "${args[2]}" = -- ] || fail "without a permission mode in the input, -- should follow the name: ${args[*]}"
grep -qx -- --permission-mode "$CALLS_LOG" && fail "without a permission mode in the input none should be passed: ${args[*]}"
pass "a flag keyed over the hook cwd dispatches, without --permission-mode when the input has none"

reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OLDER_MATCHING_FLAG="$TMP/plans/.pending-memory-restore-20260101T090000-9"
mv "$RESTORE_FLAG" "$OLDER_MATCHING_FLAG"
write_named_flag() {
  local path=$1 label=$2 key=$3 stamp=$4
  printf 'smith-checkpoint\n2026-01-01T00:00:00+0000\n%s\n%s\n%s\n' "$PHYSICAL_TMP" "$label" "$key" > "$path"
  touch -t "$stamp" "$path"
}
FIRST_IN_GLOB_ORDER_FLAG="$TMP/plans/.pending-memory-restore-20260101T000000-1"
write_named_flag "$FIRST_IN_GLOB_ORDER_FLAG" zq_first_in_glob_order_label "$PHYSICAL_KEY" 202601010130.00
NEWEST_FLAG="$TMP/plans/.pending-memory-restore-20260101T040000-4"
write_named_flag "$NEWEST_FLAG" zq_newest_label "$PHYSICAL_KEY" 202601010200.00
write_named_flag "$TMP/plans/.pending-memory-restore-20260101T030000-3" zq_other_session_label notmykey12345678 202601010300.00
write_named_flag "$TMP/plans/.pending-memory-restore-20260101T060000-6" "" "$PHYSICAL_KEY" 202601010400.00
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
[ "$(call_count)" -eq 1 ] || fail "several matching flags should dispatch once, got $(call_count) calls: $OUT"
args=()
while IFS= read -r line; do args+=("$line"); done < <(call_arguments)
[ "${args[1]}" = "--name=2026-01-01T00:00 zq_newest_label" ] || fail "the newest matching flag should win over glob order and over newer flags that do not match: ${args[1]}"
[ ! -e "$NEWEST_FLAG" ] || fail "the dispatched flag should be consumed"
[ -f "$OLDER_MATCHING_FLAG" ] && [ -f "$FIRST_IN_GLOB_ORDER_FLAG" ] || fail "the older flags should stay"
pass "the newest of several matching fresh flags is dispatched and consumed"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
[ "$(call_count)" -eq 1 ] || fail "older flags superseded by a dispatched one should not start a second continuation, got $(call_count) calls: $OUT"
[ -f "$OLDER_MATCHING_FLAG" ] && [ -f "$FIRST_IN_GLOB_ORDER_FLAG" ] || fail "superseded older flags should stay in place"
pass "older fresh flags are superseded by the dispatched newest one"

reset_state
write_pending_reload
write_named_flag "$RESTORE_FLAG" "$LABEL" "" "$NEWER"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_checkpoint_notice "fresh flag with an empty session key" "$OUT" "$STATUS"
[ -f "$RESTORE_FLAG" ] || fail "a fresh flag with an empty session key should stay"
pass "a fresh flag with an empty session key never dispatches"

reset_state
write_pending_reload
write_restore_flag "$LABEL" notmykey12345678
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_checkpoint_notice "flag of another session" "$OUT" "$STATUS"
[ -f "$RESTORE_FLAG" ] || fail "flag of another session should stay"
pass "a flag of another session key dispatches nothing and the notice says no checkpoint was written"

reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY" 202512312300.00
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_checkpoint_notice "flag older than the pending reload file" "$OUT" "$STATUS"
[ -f "$RESTORE_FLAG" ] || fail "an older flag should stay"
pass "a flag older than the pending reload file dispatches nothing and the notice says no checkpoint was written"

reset_state
printf '%s\n' '{"type":"system","subtype":"stop_hook_summary","hookErrors":["another hook blocked this stop"],"toolUseID":"batch-other-hook"}' >> "$TMP/transcript.jsonl"
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "no pending reload file" "$OUT" "$STATUS"
[ -f "$RESTORE_FLAG" ] || fail "without a pending reload file the flag should stay"
pass "without a pending reload file nothing is dispatched"

reset_state
printf '%s\n' '{"type":"system","subtype":"stop_hook_summary","hookErrors":["another hook blocked this stop"],"toolUseID":"batch-other-hook"}' >> "$TMP/transcript.jsonl"
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "high context, latest stop blocked by another hook only" "$OUT" "$STATUS"
[ -f "$RESTORE_FLAG" ] || fail "a stop that this hook did not block should leave the flag"
pass "at or above the threshold no successor starts when the latest stop was blocked by another hook only"

reset_state
write_pending_reload
write_restore_flag "" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_checkpoint_notice "empty label" "$OUT" "$STATUS"
[ -f "$RESTORE_FLAG" ] || fail "a flag with an empty label should stay"
pass "a flag with an empty label dispatches nothing and the notice says no checkpoint was written"

for variant in failing-bin silent-bin; do
  reset_state
  write_pending_reload
  write_restore_flag "$LABEL" "$PHYSICAL_KEY"
  OUT=$(PATH="$TMP/$variant:$PATH" run_continuing_stop acceptEdits)
  STATUS=$?
  [ "$STATUS" -eq 0 ] || fail "$variant: a failed dispatch should exit 0, got $STATUS"
  [ "$(call_count)" -eq 1 ] || fail "$variant: claude should be tried once, got $(call_count)"
  [ -f "$RESTORE_FLAG" ] || fail "$variant: a failed dispatch should keep the restore flag"
  [ "$(printf '%s' "$OUT" | jq -r 'has("decision")')" = false ] || fail "$variant: a failed dispatch must not block: $OUT"
  MESSAGE=$(printf '%s' "$OUT" | jq -r .systemMessage)
  case "$MESSAGE" in
    *"/clear"*) ;;
    *) fail "$variant: the system message should say that /clear still restores the checkpoint: $OUT" ;;
  esac
  case "$MESSAGE" in *"$LABEL"*) ;; *) fail "$variant: the system message should name the label: $OUT" ;; esac
  case "$variant" in
    failing-bin) FIRST_OUTPUT_LINE="error: background sessions are unavailable" ;;
    silent-bin) FIRST_OUTPUT_LINE="started" ;;
  esac
  case "$MESSAGE" in *"$FIRST_OUTPUT_LINE"*) ;; *) fail "$variant: the system message should carry the first line of the claude output: $OUT" ;; esac
  OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
  STATUS=$?
  [ "$STATUS" -eq 0 ] || fail "$variant: a later stop after a failed dispatch should exit 0, got $STATUS"
  [ "$(call_count)" -eq 1 ] || fail "$variant: a later stop should not try the same flag again, got $(call_count) calls: $OUT"
  [ -f "$RESTORE_FLAG" ] || fail "$variant: the flag should stay after the later stop so /clear can restore it"
  [ "$(printf '%s' "$OUT" | jq -r 'has("decision")' 2>/dev/null)" != true ] || fail "$variant: a later stop must not block: $OUT"
done
pass "a failing claude or one that prints no id keeps the flag and reports the label, the first output line and that /clear still restores it"
pass "a flag whose dispatch failed is not tried again on a later stop and stays for /clear"

reset_state
write_pending_reload
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_checkpoint_notice "pending reload file without a restore flag" "$OUT" "$STATUS"
pass "a continuing stop after a block without a new checkpoint says no background session was started"

OUT=$(PATH="$TMP/bin:$PATH" CTX_AUTO_RESET_DISPATCH=0 run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "switch off, pending reload file without a restore flag" "$OUT" "$STATUS"
pass "switch off: a pending reload file without a restore flag stays silent"

reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/failing-bin:$PATH" run_continuing_stop acceptEdits)
[ "$(call_count)" -eq 1 ] || fail "flag A should be tried once, got $(call_count): $OUT"
FLAG_B="$TMP/plans/.pending-memory-restore-20260101T000000-0"
write_named_flag "$FLAG_B" zq_flag_b_label "$PHYSICAL_KEY" 202601010200.00
OUT=$(PATH="$TMP/failing-bin:$PATH" run_continuing_stop acceptEdits)
[ "$(call_count)" -eq 2 ] || fail "a newer flag B after a failed flag A should be tried, got $(call_count) calls: $OUT"
[ "$(grep -c '^--name=2026-01-01T00:00 zq_flag_b_label$' "$CALLS_LOG")" -eq 1 ] || fail "the second call should be for flag B: $(cat "$CALLS_LOG")"
OUT=$(PATH="$TMP/failing-bin:$PATH" run_continuing_stop acceptEdits)
[ "$(call_count)" -eq 2 ] || fail "after A and B both failed, a later stop should make no call, got $(call_count) calls: $OUT"
[ -f "$RESTORE_FLAG" ] && [ -f "$FLAG_B" ] || fail "both failed flags should stay for /clear"
pass "every failed flag is skipped later, and a newer flag is still tried"

reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
write_named_flag "$FLAG_B" zq_flag_b_label "$PHYSICAL_KEY" 202601010200.00
OUT=$(PATH="$TMP/failing-bin:$PATH" run_continuing_stop acceptEdits)
[ "$(call_count)" -eq 1 ] && [ "$(grep -c '^--name=2026-01-01T00:00 zq_flag_b_label$' "$CALLS_LOG")" -eq 1 ] || fail "with two eligible flags the first stop should try B only: $(cat "$CALLS_LOG")"
for later_stop in second third; do
  OUT=$(PATH="$TMP/failing-bin:$PATH" run_continuing_stop acceptEdits)
  [ "$(call_count)" -eq 1 ] || fail "the $later_stop stop after B failed should make no call, got $(call_count) calls: $OUT"
done
[ -f "$RESTORE_FLAG" ] && [ -f "$FLAG_B" ] || fail "both flags should stay for /clear"
pass "with two eligible flags a failed attempt on the newest supersedes the older one"

expect_failure_reason() {
  local description=$1 expected=$2
  reset_state
  write_pending_reload
  write_restore_flag "$LABEL" "$PHYSICAL_KEY"
  OUT=$(PATH="$TMP/scripted-bin:$PATH" run_continuing_stop acceptEdits)
  STATUS=$?
  [ "$STATUS" -eq 0 ] || fail "$description: exit status should be 0, got $STATUS"
  MESSAGE=$(printf '%s' "$OUT" | jq -r .systemMessage)
  [ "$MESSAGE" = "[SMITH_CTX_DISPATCH_FAILED] Context reset: dispatching a background session for checkpoint \"$LABEL\" failed${expected}; /clear still restores the checkpoint." ] || fail "$description: unexpected failure message: $MESSAGE"
  set_aside "$FAKE_STDOUT" "$FAKE_STDERR"
}

printf 'error: written to stderr only\n' > "$FAKE_STDERR"
expect_failure_reason "stderr only" " (error: written to stderr only)"
pass "a failure written only to stderr is reported"

printf '\n   \n   padded reason with spaces   \nsecond line\n' > "$FAKE_STDOUT"
expect_failure_reason "leading blank lines" " (padded reason with spaces)"
pass "the reported line skips blank lines and is trimmed"

LONG_LINE=$(printf 'x%.0s' $(seq 1 250))
printf '%s\n' "$LONG_LINE" > "$FAKE_STDOUT"
expect_failure_reason "long line" " (${LONG_LINE:0:200})"
pass "a reported line longer than 200 characters is cut to 200"

expect_failure_reason "empty output" ""
pass "an empty output gives the failure message without an empty parenthesis"

OWN_MARKER="$TMP/plans/.auto-reset-attempt-$CWD_KEY"
OTHER_MARKER="$TMP/plans/.auto-reset-attempt-notmykey12345678"
reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/failing-bin:$PATH" run_continuing_stop acceptEdits)
[ -f "$OWN_MARKER" ] || fail "a failed dispatch should leave this session's attempt marker: $(ls -a "$TMP/plans")"
set_aside "$PENDING_RELOAD"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
[ ! -e "$OWN_MARKER" ] || fail "a stop without a pending reload file should remove this session's marker"
pass "a stop without a pending reload file removes this session's marker"

reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/failing-bin:$PATH" run_continuing_stop acceptEdits)
printf '%s\n' "$TMP/plans/.pending-memory-restore-gone" > "$OTHER_MARKER"
touch -t 202601010030.00 "$OWN_MARKER" "$OTHER_MARKER"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
[ ! -e "$OTHER_MARKER" ] || fail "an attempt marker of another key older than an hour should be deleted"
[ -f "$OWN_MARKER" ] || fail "this session's old marker should stay while its pending reload file exists"
[ "$(call_count)" -eq 1 ] || fail "the failed flag should not be tried again after the sweep, got $(call_count) calls: $OUT"
pass "the hourly sweep deletes old markers of other keys and keeps this session's own"

reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
make_transcript $((DEFAULT_CRITICAL_PCT - 1))
printf '%s\n' '{"type":"system","subtype":"stop_hook_summary","hookErrors":["another hook blocked this stop"],"toolUseID":"batch-other-hook"}' >> "$TMP/transcript.jsonl"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "below the threshold with a matching fresh flag" "$OUT" "$STATUS"
[ -f "$RESTORE_FLAG" ] || fail "below the threshold the restore flag should stay"
set_aside "$RESTORE_FLAG"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "below the threshold without a flag" "$OUT" "$STATUS"
pass "a continuing stop below the critical threshold neither dispatches nor prints a notice"

readonly RAISED_CRITICAL_PCT=$((DEFAULT_CRITICAL_PCT + 20))
readonly LOWERED_CRITICAL_PCT=$((DEFAULT_CRITICAL_PCT - 20))
HOOK_ENV=(CTX_CONTEXT_CRITICAL_PCT=$RAISED_CRITICAL_PCT)
reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
make_transcript "$DEFAULT_CRITICAL_PCT"
printf '%s\n' '{"type":"system","subtype":"stop_hook_summary","hookErrors":["another hook blocked this stop"],"toolUseID":"batch-other-hook"}' >> "$TMP/transcript.jsonl"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "raised threshold, context at the default threshold" "$OUT" "$STATUS"
[ -f "$RESTORE_FLAG" ] || fail "below a raised threshold the restore flag should stay"
make_transcript "$RAISED_CRITICAL_PCT"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
[ "$(call_count)" -eq 1 ] || fail "at a raised threshold a continuing stop should dispatch, got $(call_count) calls: $OUT"
HOOK_ENV=(CTX_CONTEXT_CRITICAL_PCT=$LOWERED_CRITICAL_PCT)
reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
make_transcript $((DEFAULT_CRITICAL_PCT - 1))
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
[ "$(call_count)" -eq 1 ] || fail "at a lowered threshold a continuing stop below the default should dispatch, got $(call_count) calls: $OUT"
HOOK_ENV=()
pass "a continuing stop compares the context with the configured critical threshold"

reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
expect_unreadable_transcript_notice() {
  local description=$1 output=$2 status=$3 shown_path=$4
  [ "$status" -eq 0 ] || fail "$description: exit status should be 0, got $status"
  [ "$(call_count)" -eq 0 ] || fail "$description: claude should not be called: $(cat "$CALLS_LOG")"
  [ "$(printf '%s' "$output" | jq -r '.systemMessage // empty' 2>/dev/null)" = "[SMITH_CTX_TRANSCRIPT_UNREADABLE] Context reset: the transcript $shown_path cannot be read, and .pending-reload-$CWD_KEY records a block of this session that no attempt has handled. No background session was started; checkpoint this session if it has not been checkpointed, then type /clear." ] || fail "$description: unexpected notice: $output"
}
OUT=$(printf '%s' "{\"stop_hook_active\":true,\"cwd\":\"$TMP\",\"session_id\":\"s1\",\"permission_mode\":\"acceptEdits\"}" | PATH="$TMP/bin:$PATH" bash "$HOOK")
STATUS=$?
expect_unreadable_transcript_notice "no transcript path with a matching fresh flag" "$OUT" "$STATUS" "(no path given)"
[ -f "$RESTORE_FLAG" ] || fail "without a transcript path the restore flag should stay"
OUT=$(printf '%s' "{\"stop_hook_active\":true,\"cwd\":\"$TMP\",\"session_id\":\"s1\",\"transcript_path\":\"$TMP/missing.jsonl\"}" | PATH="$TMP/bin:$PATH" bash "$HOOK")
STATUS=$?
expect_unreadable_transcript_notice "missing transcript file with a matching fresh flag" "$OUT" "$STATUS" "$TMP/missing.jsonl"
OUT=$(printf '%s' "{\"stop_hook_active\":true,\"cwd\":\"$TMP\",\"session_id\":\"s2\",\"transcript_path\":\"$TMP/missing.jsonl\"}" | PATH="$TMP/bin:$PATH" bash "$HOOK")
STATUS=$?
expect_no_dispatch "missing transcript file, pending reload file of another session" "$OUT" "$STATUS"
touch -t "$NEWER" "$OWN_MARKER"
OUT=$(printf '%s' "{\"stop_hook_active\":true,\"cwd\":\"$TMP\",\"session_id\":\"s1\",\"transcript_path\":\"$TMP/missing.jsonl\"}" | PATH="$TMP/bin:$PATH" bash "$HOOK")
STATUS=$?
expect_no_dispatch "missing transcript file, block already attempted" "$OUT" "$STATUS"
set_aside "$OWN_MARKER" "$RESTORE_FLAG"
OUT=$(printf '%s' "{\"stop_hook_active\":true,\"cwd\":\"$TMP\",\"session_id\":\"s1\"}" | PATH="$TMP/bin:$PATH" bash "$HOOK")
STATUS=$?
expect_unreadable_transcript_notice "no transcript path without a flag" "$OUT" "$STATUS" "(no path given)"
set_aside "$PENDING_RELOAD"
OUT=$(printf '%s' "{\"stop_hook_active\":true,\"cwd\":\"$TMP\",\"session_id\":\"s1\"}" | PATH="$TMP/bin:$PATH" bash "$HOOK")
STATUS=$?
expect_no_dispatch "no transcript path without a pending reload file" "$OUT" "$STATUS"
pass "an unreadable transcript is reported only while this session's block is unhandled; a stale pending reload file stays silent"

reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
[ "$(call_count)" -eq 1 ] || fail "at the critical threshold a continuing stop should still dispatch, got $(call_count) calls: $OUT"
pass "at the critical threshold a continuing stop still dispatches"

reset_state
write_pending_reload
printf '%s\n' "$TMP/plans/.pending-memory-restore-from-an-earlier-block" > "$OWN_MARKER"
touch -t 202512312300.00 "$OWN_MARKER"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_checkpoint_notice "attempt marker older than the pending reload file" "$OUT" "$STATUS"
pass "an attempt marker from an earlier block does not silence the no-checkpoint notice"

reset_state
write_pending_reload
printf '%s\n' "$TMP/plans/.pending-memory-restore-of-another-session" > "$OTHER_MARKER"
FIVE_MINUTES_AGO=$(date -v-5M +%Y%m%d%H%M.%S 2>/dev/null || date -d '-5 minutes' +%Y%m%d%H%M.%S)
touch -t "$FIVE_MINUTES_AGO" "$OTHER_MARKER"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
[ -f "$OTHER_MARKER" ] || fail "a fresh attempt marker of another key should survive a stop"
pass "a fresh attempt marker of another key survives the sweep"

reset_state
write_pending_reload
OTHER_PENDING_RELOAD="$TMP/plans/.pending-reload-notmykey12345678"
printf '\ns2\n2026-01-01T00:00:00+0000\n%s\nno-plan\n' "$TMP" > "$OTHER_PENDING_RELOAD"
printf '%s\n' "$TMP/plans/.pending-memory-restore-of-another-session" > "$OTHER_MARKER"
touch -t 202601010030.00 "$OTHER_MARKER"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
[ -f "$OTHER_MARKER" ] || fail "an old attempt marker of another key should survive while that key's pending reload file exists"
pass "an old attempt marker of another key survives while its pending reload file exists"

mkdir -p "$TMP/odd-id-bin"
readonly ODD_BACKGROUND_ID=Ab_12-cd
write_fake_claude "$TMP/odd-id-bin" 0 "backgrounded · $ODD_BACKGROUND_ID"
reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/odd-id-bin:$PATH" run_continuing_stop acceptEdits)
case "$(printf '%s' "$OUT" | jq -r .systemMessage)" in
  *"background session $ODD_BACKGROUND_ID named"*) ;;
  *) fail "the success message should carry the whole id with uppercase letters, underscores and hyphens: $OUT" ;;
esac
pass "an id with uppercase letters, an underscore and a hyphen is reported whole"

readonly BLOCK_REASON="[SMITH_CTX_AUTO_RESET_BLOCKED] Context at ${DEFAULT_CRITICAL_PCT}%. Checkpoint this session; a fresh background session then continues from the checkpoint."

STOP_BATCH=0

append_stop_hook_summary() {
  STOP_BATCH=$((STOP_BATCH + 1))
  jq -cn --arg error "$1" --arg command "$HOOK" --arg id "batch-$STOP_BATCH" '{type:"system",subtype:"stop_hook_summary",hookInfos:[{command:$command}],hookErrors:[$error],stopReason:"",level:"suggestion",toolUseID:$id}' >> "$TMP/transcript.jsonl"
}

append_blocking_error_attachment() {
  STOP_BATCH=$((STOP_BATCH + 1))
  jq -cn --arg error "$1" --arg command "$HOOK" --arg id "batch-$STOP_BATCH" '{type:"attachment",attachment:{type:"hook_blocking_error",hookEvent:"Stop",hookName:"Stop",toolUseID:$id,blockingError:{blockingError:$error,command:$command}}}' >> "$TMP/transcript.jsonl"
}

append_transcript_entry() {
  printf '%s\n' "$1" >> "$TMP/transcript.jsonl"
}

expect_explained_stop() {
  local description=$1 output=$2 status=$3 code=$4 pattern=$5
  [ "$status" -eq 0 ] || fail "$description: exit status should be 0, got $status"
  [ "$(call_count)" -eq 0 ] || fail "$description: claude should not be called: $(cat "$CALLS_LOG")"
  [ "$(printf '%s' "$output" | jq -r 'has("decision")' 2>/dev/null)" = false ] || fail "$description: the notice must not block: $output"
  local message
  message=$(printf '%s' "$output" | jq -r '.systemMessage // empty' 2>/dev/null)
  case "$message" in "[$code] "*) ;; *) fail "$description: the notice should start with [$code]: $output" ;; esac
  printf '%s' "$message" | grep -Eq "$pattern" || fail "$description: the notice should give the reason: $output"
  case "$message" in *". No background session was started; checkpoint this session if it has not been checkpointed, then type /clear.") ;; *) fail "$description: the notice should say that nothing started and what to do: $output" ;; esac
}

OTHER_KEY=$(session_key 99999 "$TMP")

reset_state
append_stop_hook_summary "$BLOCK_REASON"
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
printf '\ns1\n2026-01-01T00:00:00+0000\n%s\nno-plan\n' "$TMP" > "$TMP/plans/.pending-reload-$OTHER_KEY"
touch -t "$OLDER" "$TMP/plans/.pending-reload-$OTHER_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "block filed under another key" "$OUT" "$STATUS" SMITH_CTX_PENDING_RELOAD_MISSING "\.pending-reload-$CWD_KEY is missing.*filed under the session key $OTHER_KEY"
pass "a blocked session whose pending reload file is under another key says so"

reset_state
append_stop_hook_summary "$BLOCK_REASON"
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "block with a deleted pending reload file" "$OUT" "$STATUS" SMITH_CTX_PENDING_RELOAD_MISSING "\.pending-reload-$CWD_KEY is missing"
case "$OUT" in *"filed under"*) fail "block with a deleted pending reload file: no other key exists to name: $OUT" ;; esac
pass "a blocked session whose pending reload file was deleted says so"

reset_state
append_stop_hook_summary "another hook blocked this stop"
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
printf '\ns1\n2026-01-01T00:00:00+0000\n%s\nno-plan\n' "$TMP" > "$TMP/plans/.pending-reload-$OTHER_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "no block in the transcript" "$OUT" "$STATUS"
pass "a stop of a session this hook never blocked stays silent, whatever pending reload files exist"

reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_transcript_entry "$(jq -cn --arg text "$BLOCK_REASON" '{type:"assistant",message:{role:"assistant",content:[{type:"text",text:("フックの理由: " + $text)}]}}')"
append_transcript_entry "$(jq -cn --arg text "$BLOCK_REASON" '{type:"user",message:{role:"user",content:[{type:"tool_result",content:$text}]}}')"
append_stop_hook_summary "Stop hook said: $BLOCK_REASON"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "the code quoted by the model, a tool result or inside another error" "$OUT" "$STATUS"
pass "only a stop hook summary whose error starts with the code counts as this hook's block"

reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_stop_hook_summary "$BLOCK_REASON"
append_stop_hook_summary "another hook blocked this stop"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "an older block followed by another hook's block" "$OUT" "$STATUS"
pass "only the latest stop hook summary counts"

reset_state
append_transcript_entry "not json"
append_stop_hook_summary "$BLOCK_REASON"
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "a malformed transcript line" "$OUT" "$STATUS" SMITH_CTX_PENDING_RELOAD_MISSING "\.pending-reload-$CWD_KEY is missing"
pass "a malformed transcript line does not hide the block"

reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_transcript_entry '{"type":"system","subtype":"stop_hook_record","errors":["[SMITH_CTX_AUTO_RESET_BLOCKED] Context at 60%."]}'
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "a transcript with no stop hook record" "$OUT" "$STATUS" SMITH_CTX_TRANSCRIPT_FORMAT_UNKNOWN "no stop hook record in a known format"
[ -f "$RESTORE_FLAG" ] || fail "a transcript with no stop hook record: the restore flag should stay"
pass "a readable transcript with no stop hook record says the format is unknown instead of staying silent"

reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_transcript_entry '{"type":"system","subtype":"stop_hook_summary","hookErrors":"[SMITH_CTX_AUTO_RESET_BLOCKED] Context at 60%.","toolUseID":"batch-string"}'
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "hookErrors that is not an array" "$OUT" "$STATUS" SMITH_CTX_TRANSCRIPT_FORMAT_UNKNOWN "no stop hook record in a known format"
reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_transcript_entry '{"type":"system","subtype":"stop_hook_summary","toolUseID":"batch-renamed","hook_errors":["[SMITH_CTX_AUTO_RESET_BLOCKED] Context at 60%."]}'
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "a renamed hookErrors field" "$OUT" "$STATUS" SMITH_CTX_TRANSCRIPT_FORMAT_UNKNOWN "no stop hook record in a known format"
pass "a stop hook summary whose errors field is missing or not an array is reported as an unknown format"

reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_blocking_error_attachment "$BLOCK_REASON"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "a block recorded only as an attachment" "$OUT" "$STATUS" SMITH_CTX_PENDING_RELOAD_MISSING "\.pending-reload-$CWD_KEY is missing"
pass "a block whose stop hook summary was skipped is still found in its blocking error attachment"

reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_transcript_entry "$(jq -cn --arg error "$BLOCK_REASON" '{type:"system",subtype:"stop_hook_summary",hookErrors:["another hook warned", $error],toolUseID:"batch-two-errors"}')"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "the code in the second of several errors" "$OUT" "$STATUS" SMITH_CTX_PENDING_RELOAD_MISSING "\.pending-reload-$CWD_KEY is missing"
reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_transcript_entry '{"type":"system","subtype":"stop_hook_summary","hookErrors":[],"hookAdditionalContext":["keep going"],"toolUseID":"batch-context"}'
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "another hook continuing with additional context" "$OUT" "$STATUS"
reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_stop_hook_summary "another hook blocked this stop"
append_transcript_entry "$(jq -cn --arg error "$BLOCK_REASON" '{type:"system",subtype:"stop_hook_summary",hookLabel:"PreToolUse",hookErrors:[$error],toolUseID:"batch-labelled"}')"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "a coded summary of another hook event" "$OUT" "$STATUS"
pass "several errors, another hook's additional context and summaries of other hook events are read correctly"

readonly CLAUDE_CODE_SAMPLE="$HERE/../../../evals/smith-ctx-claude/scripts/enforce-clear.sh/stop-hook-summary.claude-code-2.1.325.jsonl"
[ "$(jq -r '.subtype' "$CLAUDE_CODE_SAMPLE")" = stop_hook_summary ] || fail "the recorded Claude Code sample should be a stop hook summary"
reset_state
jq -c --arg error "$BLOCK_REASON" '.hookErrors = [$error]' "$CLAUDE_CODE_SAMPLE" >> "$TMP/transcript.jsonl"
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "the recorded Claude Code sample" "$OUT" "$STATUS" SMITH_CTX_PENDING_RELOAD_MISSING "\.pending-reload-$CWD_KEY is missing"
pass "a stop hook summary in the recorded Claude Code format is read as this hook's block"

reset_state
cat "$CLAUDE_CODE_SAMPLE" >> "$TMP/transcript.jsonl"
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "the recorded sample with its uncoded reason" "$OUT" "$STATUS"
pass "the uncoded reason of the recorded sample does not count as this hook's block"

readonly CLAUDE_CODE_ATTACHMENT_SAMPLE="$HERE/../../../evals/smith-ctx-claude/scripts/enforce-clear.sh/hook-blocking-error.claude-code-2.1.325.jsonl"
[ "$(jq -r '.attachment.type' "$CLAUDE_CODE_ATTACHMENT_SAMPLE")" = hook_blocking_error ] || fail "the recorded attachment sample should be a blocking error"
reset_state
jq -c --arg error "$BLOCK_REASON" '.attachment.blockingError.blockingError = $error' "$CLAUDE_CODE_ATTACHMENT_SAMPLE" >> "$TMP/transcript.jsonl"
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "the recorded attachment sample with the coded reason" "$OUT" "$STATUS" SMITH_CTX_PENDING_RELOAD_MISSING "\.pending-reload-$CWD_KEY is missing"
reset_state
cat "$CLAUDE_CODE_ATTACHMENT_SAMPLE" >> "$TMP/transcript.jsonl"
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "the recorded attachment sample with its uncoded reason" "$OUT" "$STATUS"
pass "a blocking error attachment in the recorded Claude Code format is read, and only its coded reason counts"

reset_state
make_transcript $((DEFAULT_CRITICAL_PCT - 1))
append_stop_hook_summary "$BLOCK_REASON"
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
[ "$STATUS" -eq 0 ] || fail "below the threshold after this hook's block: exit status should be 0, got $STATUS"
[ "$(call_count)" -eq 0 ] || fail "below the threshold after this hook's block: claude should not be called"
[ -f "$RESTORE_FLAG" ] || fail "below the threshold after this hook's block: the restore flag should stay"
[ "$(printf '%s' "$OUT" | jq -r '.systemMessage // empty')" = "[SMITH_CTX_CONTEXT_NO_LONGER_CRITICAL] Context reset: after this hook blocked the stop, context is at $((DEFAULT_CRITICAL_PCT - 1))%, below the critical ${DEFAULT_CRITICAL_PCT}%, so no background session was started and none is needed." ] || fail "below the threshold after this hook's block: unexpected notice: $OUT"
reset_state
make_transcript $((DEFAULT_CRITICAL_PCT - 1))
append_stop_hook_summary "another hook blocked this stop"
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "below the threshold after another hook's block" "$OUT" "$STATUS"
pass "below the threshold, a block by this hook is explained and a stale pending reload file stays silent"

reset_state
: > "$TMP/transcript.jsonl"
append_stop_hook_summary "$BLOCK_REASON"
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "a context level that cannot be measured after this hook's block" "$OUT" "$STATUS" SMITH_CTX_CONTEXT_UNMEASURED "context level could not be measured"
[ -f "$RESTORE_FLAG" ] || fail "an unmeasured context level: the restore flag should stay"
case "$OUT" in *"none is needed"*) fail "an unmeasured context level must not be reported as no longer critical: $OUT" ;; esac
pass "a context level that cannot be measured is not reported as 0% and no longer critical"

for transcript_kind in measured unmeasured; do
  reset_state
  if [ "$transcript_kind" = measured ]; then make_transcript $((DEFAULT_CRITICAL_PCT - 1)); else : > "$TMP/transcript.jsonl"; fi
  append_stop_hook_summary "$BLOCK_REASON"
  write_pending_reload
  write_restore_flag "$LABEL" "$PHYSICAL_KEY"
  touch -t "$NEWER" "$OWN_MARKER"
  OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
  STATUS=$?
  expect_no_dispatch "this hook's block already attempted, $transcript_kind context below the threshold" "$OUT" "$STATUS"
done
pass "below the threshold, a block of this hook that was already attempted stays silent"

for transcript_kind in measured unmeasured; do
  reset_state
  if [ "$transcript_kind" = measured ]; then make_transcript $((DEFAULT_CRITICAL_PCT - 1)); else : > "$TMP/transcript.jsonl"; fi
  append_transcript_entry '{"type":"system","subtype":"stop_hook_summary","hook_errors":["renamed"],"toolUseID":"batch-renamed"}'
  write_pending_reload
  write_restore_flag "$LABEL" "$PHYSICAL_KEY"
  OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
  STATUS=$?
  expect_explained_stop "an unknown record format with a fresh pending reload file, $transcript_kind context" "$OUT" "$STATUS" SMITH_CTX_TRANSCRIPT_FORMAT_UNKNOWN "no stop hook record in a known format, and \.pending-reload-$CWD_KEY records a block of this session"
  touch -t "$NEWER" "$OWN_MARKER"
  OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
  STATUS=$?
  expect_no_dispatch "an unknown record format with a handled pending reload file, $transcript_kind context" "$OUT" "$STATUS"
done
pass "below the threshold, an unknown record format is reported while this session's block is unhandled"

reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_transcript_entry '{"type":"attachment","attachment":{"type":"hook_blocking_error","hookEvent":"Stop","toolUseID":"batch-no-error","blockingError":{"command":"x"}}}'
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "a blocking error attachment without its error" "$OUT" "$STATUS" SMITH_CTX_TRANSCRIPT_FORMAT_UNKNOWN "no stop hook record in a known format"
pass "a blocking error attachment without its error text is an unknown format, as a summary without errors is"

append_batch_record() {
  local id=$1 kind=$2 error=${3-} record
  case "$kind" in
    summary) record=$(jq -cn --arg error "$error" --arg id "$id" '{type:"system",subtype:"stop_hook_summary",hookErrors:[$error],toolUseID:$id}') ;;
    attachment) record=$(jq -cn --arg error "$error" --arg id "$id" '{type:"attachment",attachment:{type:"hook_blocking_error",hookEvent:"Stop",toolUseID:$id,blockingError:{blockingError:$error}}}') ;;
    attachment-without-error) record=$(jq -cn --arg id "$id" '{type:"attachment",attachment:{type:"hook_blocking_error",hookEvent:"Stop",toolUseID:$id,blockingError:{command:"x"}}}') ;;
    *) fail "append_batch_record: unknown record kind '$kind'" ;;
  esac || fail "append_batch_record: jq could not write a $kind record"
  printf '%s\n' "$record" >> "$TMP/transcript.jsonl"
}

reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_batch_record batch-shared attachment "$BLOCK_REASON"
append_batch_record batch-shared summary "another hook blocked this stop"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "a coded attachment before an uncoded summary of the same batch" "$OUT" "$STATUS" SMITH_CTX_PENDING_RELOAD_MISSING "\.pending-reload-$CWD_KEY is missing"
reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_batch_record batch-shared summary "$BLOCK_REASON"
append_batch_record batch-shared attachment-without-error
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "a coded summary and an attachment without its error in the same batch" "$OUT" "$STATUS" SMITH_CTX_TRANSCRIPT_FORMAT_UNKNOWN "no stop hook record in a known format"
pass "every record of the latest stop batch is read, as Claude Code writes a summary and an attachment with one id"

reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_stop_hook_summary "$BLOCK_REASON"
append_transcript_entry '{"type":"system","subtype":"stop_hook_summary","hookErrors":["another hook blocked this stop"]}'
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "a latest stop record without an id after this hook's block" "$OUT" "$STATUS"
reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_transcript_entry "$(jq -cn --arg error "$BLOCK_REASON" '{type:"system",subtype:"stop_hook_summary",hookErrors:[$error]}')"
append_transcript_entry '{"type":"system","subtype":"stop_hook_summary","hookErrors":["another hook blocked this stop"]}'
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "a latest stop record without an id after this hook's block without an id" "$OUT" "$STATUS"
pass "a latest stop record without an id is a batch of its own"

reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_stop_hook_summary "another hook blocked this stop"
append_transcript_entry "$(jq -cn --arg error "$BLOCK_REASON" '{type:"attachment",attachment:{type:"hook_blocking_error",hookEvent:"PreToolUse",toolUseID:"batch-pre-tool-use",blockingError:{blockingError:$error}}}')"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "a coded attachment of another hook event" "$OUT" "$STATUS"
reset_state
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
append_transcript_entry '{"type":"attachment","attachment":{"type":"hook_success","hookEvent":"Stop","toolUseID":"batch-success"}}'
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "a stop attachment that reports no error" "$OUT" "$STATUS"
pass "attachments of other hook events are ignored and stop attachments without an error are not a block"

reset_state
append_stop_hook_summary "$BLOCK_REASON"
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
printf '\ns2\n2026-01-01T00:00:00+0000\n%s\nno-plan\n' "$TMP" > "$TMP/plans/.pending-reload-$OTHER_KEY"
: > "$TMP/plans/.pending-reload-$CWD_KEY.exit-marker"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_explained_stop "a missing pending reload file beside one of another session and an exit marker" "$OUT" "$STATUS" SMITH_CTX_PENDING_RELOAD_MISSING "\.pending-reload-$CWD_KEY is missing"
case "$OUT" in *"filed under"*) fail "neither another session's pending reload file nor an exit marker is this session's: $OUT" ;; esac
pass "a pending reload file of another session or an exit marker is never named as this session's"

reset_state
make_transcript $((DEFAULT_CRITICAL_PCT - 1))
append_transcript_entry '{"type":"system","subtype":"stop_hook_summary","hook_errors":["renamed"],"toolUseID":"batch-renamed"}'
printf '\ns2\n2026-01-01T00:00:00+0000\n%s\nno-plan\n' "$TMP" > "$PENDING_RELOAD"
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
STATUS=$?
expect_no_dispatch "an unknown record format with the pending reload file of another session" "$OUT" "$STATUS"
pass "below the threshold, an unknown record format stays silent when the pending reload file names another session"

reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
chmod 000 "$TMP/transcript.jsonl"
if [ -r "$TMP/transcript.jsonl" ]; then
  chmod 600 "$TMP/transcript.jsonl"
  echo "SKIP: enforce-clear - a transcript without read permission: this user can still read a mode 000 file"
else
  OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
  STATUS=$?
  chmod 600 "$TMP/transcript.jsonl"
  expect_unreadable_transcript_notice "a transcript without read permission" "$OUT" "$STATUS" "$TMP/transcript.jsonl"
fi
OUT=$(printf '%s' "{\"stop_hook_active\":true,\"cwd\":\"$TMP\",\"transcript_path\":\"$TMP/missing.jsonl\"}" | PATH="$TMP/bin:$PATH" bash "$HOOK")
STATUS=$?
expect_no_dispatch "an unreadable transcript without a session id" "$OUT" "$STATUS"
pass "a transcript without read permission is reported as unreadable, and a stop without a session id stays silent"

reset_state
write_pending_reload
write_restore_flag "$LABEL" "$PHYSICAL_KEY"
FILES_BEFORE=$(cd "$TMP" && find . -type f ! -path './plans/*' ! -name 'claude-calls.log*' | LC_ALL=C sort)
OUT=$(PATH="$TMP/bin:$PATH" run_continuing_stop acceptEdits)
FILES_AFTER=$(cd "$TMP" && find . -type f ! -path './plans/*' ! -name 'claude-calls.log*' | LC_ALL=C sort)
[ "$FILES_BEFORE" = "$FILES_AFTER" ] || fail "the hook should write no file outside its flag folder: $(diff <(printf '%s\n' "$FILES_BEFORE") <(printf '%s\n' "$FILES_AFTER"))"
pass "the hook keeps no log file"
) || exit 1

(
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
HOOK="$HERE/../../../smith-ctx-claude/scripts/enforce-clear.sh"
STATE_SCRIPT="$HERE/../../../smith-ctx-claude/scripts/ctx-reset-state.sh"

readonly CRITICAL_PCT=60
readonly SONNET_4_CONTEXT_TOKENS=200000

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: enforce-clear-state - $1"; }

new_sandbox() {
  TMP=$(scratch_folder)
  mkdir -p "$TMP/plans"
  export CLAUDE_CONFIG_DIR="$TMP"
  export _SMITH_PPID=12345
  unset CTX_CONTEXT_CRITICAL_PCT CTX_AUTO_RESET_DISPATCH CLAUDE_JOB_DIR
}

make_transcript() {
  local tokens=$((SONNET_4_CONTEXT_TOKENS * $1 / 100))
  printf '%s\n' "{\"type\":\"assistant\",\"message\":{\"role\":\"assistant\",\"model\":\"claude-sonnet-4-20250514\",\"usage\":{\"input_tokens\":$tokens,\"output_tokens\":0}}}" > "$TMP/transcript.jsonl"
}

readonly BEFORE_ANY_WRITE=2000-01-01T00:00:00.000Z
readonly AFTER_ANY_WRITE=2099-01-01T00:00:00.000Z

prepend_to_transcript() {
  printf '%s\n' "$1" | cat - "$TMP/transcript.jsonl" > "$TMP/transcript.jsonl.new"
  mv "$TMP/transcript.jsonl.new" "$TMP/transcript.jsonl"
}

add_tool_call_at() {
  prepend_to_transcript "{\"type\":\"assistant\",\"timestamp\":\"$1\",\"message\":{\"role\":\"assistant\",\"content\":[{\"type\":\"tool_use\",\"name\":\"Bash\",\"input\":{}}]}}"
}

add_machine_message_at() {
  prepend_to_transcript "{\"type\":\"user\",\"timestamp\":\"$1\",\"message\":{\"role\":\"user\",\"content\":\"<task-notification>placeholder</task-notification>\"}}"
  prepend_to_transcript "{\"type\":\"assistant\",\"timestamp\":\"$1\",\"message\":{\"role\":\"assistant\",\"content\":[{\"type\":\"text\",\"text\":\"noted\"}]}}"
}

write_checkpoint_of() {
  "$STATE_SCRIPT" "$1" checkpoint-written label=zq_label "flag=${2-$TMP/plans/.pending-memory-restore-x}" > /dev/null
}

stop_of() {
  local session=$1 active=$2
  printf '%s' "{\"stop_hook_active\":$active,\"cwd\":\"$TMP\",\"session_id\":\"$session\",\"transcript_path\":\"$TMP/transcript.jsonl\"}" | bash "$HOOK"
}

state_of() {
  "$STATE_SCRIPT" "$1" show
}

new_sandbox
make_transcript $((CRITICAL_PCT - 1))
OUT=$(stop_of s1 false)
[ -z "$OUT" ] || fail "a stop below the threshold should print nothing: $OUT"
[ "$(state_of s1)" = "state=idle" ] || fail "a stop below the threshold should leave the session idle, got $(state_of s1)"
pass "a stop below the threshold is allowed as before and the session stays idle"

new_sandbox
make_transcript "$CRITICAL_PCT"
OUT=$(stop_of s1 false)
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "a stop at the threshold should block as before: $OUT"
[ "$(state_of s1)" = "state=idle" ] || fail "a blocked stop should leave the session idle, got $(state_of s1)"
[ "$("$STATE_SCRIPT" s1 known)" = no ] || fail "a blocked stop should write no state record"
OUT=$(stop_of s1 false)
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "a second stop at the threshold should block as before: $OUT"
pass "a stop at the threshold blocks every time and leaves the session idle with no record"

new_sandbox
make_transcript "$CRITICAL_PCT"
printf '%s' "{\"cwd\":\"$TMP\",\"transcript_path\":\"$TMP/transcript.jsonl\"}" | bash "$HOOK" > /dev/null
[ -z "$(find "$TMP/plans" -name '.ctx-reset-state-*')" ] || fail "a stop without a session id should record nothing"
pass "a stop without a session id records nothing"

write_fake_claude() {
  mkdir -p "$TMP/bin"
  printf '#!/bin/sh\necho call >> "%s"\nprintf "%%s\\n" "%s"\nexit %s\n' "$TMP/claude-calls.log" "$1" "$2" > "$TMP/bin/claude"
  chmod +x "$TMP/bin/claude"
}

claude_calls() {
  [ -f "$TMP/claude-calls.log" ] || { echo 0; return; }
  grep -c '^call$' "$TMP/claude-calls.log"
}

new_sandbox
make_transcript "$CRITICAL_PCT"
stop_of s1 true > /dev/null
[ "$(state_of s1)" = "state=idle" ] || fail "a continuation stop of a session never blocked should leave it idle, got $(state_of s1)"
pass "a continuation stop of a session never blocked leaves it idle"

new_sandbox
make_transcript "$CRITICAL_PCT"
"$STATE_SCRIPT" s1 checkpoint-started > /dev/null
stop_of s1 true > /dev/null
[ "$(state_of s1)" = "state=checkpointing" ] || fail "a continuation stop during the checkpoint should keep the session checkpointing, got $(state_of s1)"
pass "a continuation stop during the checkpoint keeps the session checkpointing"

expect_allowed_with_code() {
  local description=$1 code=$2 output=$3
  [ "$(printf '%s' "$output" | jq -r 'has("decision")' 2>/dev/null)" = false ] || fail "$description: the stop must be allowed: $output"
  case "$(printf '%s' "$output" | jq -r '.systemMessage // empty' 2>/dev/null)" in
    "[$code] "*) ;;
    *) fail "$description: the system message should start with [$code]: $output" ;;
  esac
}

for job_dir in set unset; do
  new_sandbox
  [ "$job_dir" = set ] && export CLAUDE_JOB_DIR="$TMP"
  write_fake_claude "backgrounded · abc12345" 0
  make_transcript "$CRITICAL_PCT"
  "$STATE_SCRIPT" s1 checkpoint-started > /dev/null
  for active in false true; do
    OUT=$(PATH="$TMP/bin:$PATH" stop_of s1 "$active")
    expect_allowed_with_code "job folder $job_dir, stop_hook_active $active, during the checkpoint" SMITH_CTX_CHECKPOINT_IN_PROGRESS "$OUT"
  done
  [ "$(state_of s1)" = "state=checkpointing" ] || fail "job folder $job_dir: a stop during the checkpoint should keep the session checkpointing, got $(state_of s1)"
  [ "$(claude_calls)" -eq 0 ] || fail "job folder $job_dir: a stop during the checkpoint should not call claude"
done
pass "a stop during the checkpoint is allowed with the in-progress notice"

new_sandbox
make_transcript "$CRITICAL_PCT"
write_checkpoint_of s1
OUT=$(stop_of s1 false)
expect_allowed_with_code "dispatch off, a stop after the checkpoint" SMITH_CTX_CHECKPOINT_WRITTEN "$OUT"
case "$(printf '%s' "$OUT" | jq -r .systemMessage)" in
  *zq_label*/clear*) ;;
  *) fail "dispatch off: the notice should name the label and /clear: $OUT" ;;
esac
[ "$(state_of s1)" = "state=checkpointed" ] || fail "dispatch off: the session should stay checkpointed, got $(state_of s1)"
pass "with dispatch off a stop after the checkpoint is allowed and names the label and /clear"

new_sandbox
make_transcript "$CRITICAL_PCT"
write_checkpoint_of s1
"$STATE_SCRIPT" s1 stop high=1 active=0 dispatch=on worked=0 > /dev/null
"$STATE_SCRIPT" s1 dispatched successor=abc12345 > /dev/null
export CLAUDE_JOB_DIR="$TMP"
write_fake_claude "backgrounded · abc99999" 0
for active in false true; do
  OUT=$(PATH="$TMP/bin:$PATH" stop_of s1 "$active")
  expect_allowed_with_code "continued, stop_hook_active $active" SMITH_CTX_ALREADY_CONTINUED "$OUT"
  case "$(printf '%s' "$OUT" | jq -r .systemMessage)" in
    *abc12345*) ;;
    *) fail "continued: the notice should name the successor: $OUT" ;;
  esac
done
[ -z "$(find "$TMP/plans" -name '.pending-reload-*')" ] || fail "continued: a stop should write no pending reload"
[ "$(claude_calls)" -eq 0 ] || fail "continued: a stop should not call claude"
[ "$(state_of s1)" = "state=continued" ] || fail "continued: the session should stay continued, got $(state_of s1)"
pass "a stop of a continued session is allowed, names the successor and neither blocks nor dispatches"

new_sandbox
"$STATE_SCRIPT" s1 checkpoint-started > /dev/null
make_transcript $((CRITICAL_PCT - 1))
for active in false true; do
  OUT=$(stop_of s1 "$active")
  expect_allowed_with_code "below the threshold, stop_hook_active $active, during the checkpoint" SMITH_CTX_CHECKPOINT_IN_PROGRESS "$OUT"
done
pass "a stop below the threshold during the checkpoint is allowed with the in-progress notice"

new_sandbox
make_transcript "$CRITICAL_PCT"
write_checkpoint_of s1
OUT=$(stop_of s1 true)
expect_allowed_with_code "dispatch off, a continuation stop after the checkpoint" SMITH_CTX_CHECKPOINT_WRITTEN "$OUT"
case "$(printf '%s' "$OUT" | jq -r .systemMessage)" in
  *zq_label*/clear*) ;;
  *) fail "dispatch off, continuation stop: the notice should name the label and /clear: $OUT" ;;
esac
pass "with dispatch off a continuation stop after the checkpoint is allowed and names the label and /clear"

new_sandbox
make_transcript "$CRITICAL_PCT"
write_checkpoint_of s1 ""
OUT=$(stop_of s1 false)
expect_allowed_with_code "dispatch off, a checkpoint without a restore flag" SMITH_CTX_CHECKPOINT_WRITTEN "$OUT"
MESSAGE=$(printf '%s' "$OUT" | jq -r .systemMessage)
case "$MESSAGE" in
  *zq_label*"no restore flag was written"*) ;;
  *) fail "no restore flag: the notice should name the label and say no restore flag was written: $OUT" ;;
esac
case "$MESSAGE" in
  *"/clear to continue"*|*"/clear still restores"*) fail "no restore flag: the notice must not say /clear restores the checkpoint: $OUT" ;;
esac
pass "with dispatch off a checkpoint without a restore flag is named and not said to be restored by /clear"

copy_hook_without_state_script() {
  TREE=$(scratch_folder)
  mkdir -p "$TREE/smith-ctx-claude/scripts"
  cp "$HOOK" "$HERE/../../../smith-ctx-claude/scripts/lib-context.sh" "$HERE/../../../smith-ctx-claude/scripts/lib-plan.sh" "$TREE/smith-ctx-claude/scripts/"
}

stop_of_copied_hook() {
  printf '%s' "{\"stop_hook_active\":false,\"cwd\":\"$TMP\",\"session_id\":\"s1\",\"transcript_path\":\"$TMP/transcript.jsonl\"}" | bash "$TREE/smith-ctx-claude/scripts/enforce-clear.sh"
}

new_sandbox
make_transcript "$CRITICAL_PCT"
copy_hook_without_state_script
OUT=$(stop_of_copied_hook)
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "missing state script: a stop at the threshold should block on the older path: $OUT"
[ -n "$(find "$TMP/plans" -name '.pending-reload-*')" ] || fail "missing state script: the older path should write the pending reload"
[ -z "$(find "$TMP/plans" -name '.ctx-reset-state-*')" ] || fail "missing state script: nothing should record a state"
pass "a missing state script falls back to the older path"

new_sandbox
make_transcript "$CRITICAL_PCT"
copy_hook_without_state_script
printf '#!/bin/bash\necho "allow - idle"\nexit 1\n' > "$TREE/smith-ctx-claude/scripts/ctx-reset-state.sh"
chmod +x "$TREE/smith-ctx-claude/scripts/ctx-reset-state.sh"
OUT=$(stop_of_copied_hook)
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "failing state script: a stop at the threshold should block on the older path, whatever the script printed: $OUT"
[ -n "$(find "$TMP/plans" -name '.pending-reload-*')" ] || fail "failing state script: the older path should write the pending reload"
pass "a state script that exits non-zero falls back to the older path"

new_sandbox
make_transcript "$CRITICAL_PCT"
OUT=$(stop_of s1 false)
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "dispatch off: a stop at the threshold should block: $OUT"
REASON=$(printf '%s' "$OUT" | jq -r .reason)
case "$REASON" in
  "["*) fail "dispatch off: the block reason should carry no code: $REASON" ;;
  *"Checkpoint this session, then /clear.") ;;
  *) fail "dispatch off: the block reason should end with the uncoded request: $REASON" ;;
esac
OUT=$(stop_of s1 false)
case "$(printf '%s' "$OUT" | jq -r .reason)" in
  "["*) fail "dispatch off: a repeated block reason should carry no code: $OUT" ;;
  *"Checkpoint this session, then /clear.") ;;
  *) fail "dispatch off: a repeated block reason should end with the uncoded request: $OUT" ;;
esac
pass "with dispatch off the block reason is uncoded"

dispatch_sandbox() {
  new_sandbox
  export CLAUDE_JOB_DIR="$TMP"
  write_fake_claude "backgrounded · abc12345" 0
  make_transcript "$CRITICAL_PCT"
}

for active in false true; do
  dispatch_sandbox
  add_tool_call_at "$BEFORE_ANY_WRITE"
  write_checkpoint_of s1
  PATH="$TMP/bin:$PATH" stop_of s1 "$active" > /dev/null
  [ "$(state_of s1)" = "state=continued" ] || fail "stop_hook_active $active, no tool call after the write: the session should be continued, got $(state_of s1)"
  [ "$(claude_calls)" -eq 1 ] || fail "stop_hook_active $active, no tool call after the write: claude should be called once, got $(claude_calls)"
done
pass "a checkpoint with no tool call after its write is handed on at the threshold"

dispatch_sandbox
write_checkpoint_of s1
add_tool_call_at "$AFTER_ANY_WRITE"
OUT=$(PATH="$TMP/bin:$PATH" stop_of s1 false)
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "a tool call after the write: the stop at the threshold should block and ask again: $OUT"
case "$(printf '%s' "$OUT" | jq -r .reason)" in
  "[SMITH_CTX_AUTO_RESET_BLOCKED] "*) ;;
  *) fail "a tool call after the write: the block should be the checkpoint request: $OUT" ;;
esac
case "$(printf '%s' "$OUT" | jq -r .reason)" in
  *"tool call followed the earlier checkpoint"*) ;;
  *) fail "a tool call after the write: the block should say why it asks again: $OUT" ;;
esac
[ "$(state_of s1)" = "state=idle" ] || fail "a tool call after the write: the session should be idle, got $(state_of s1)"
[ "$(claude_calls)" -eq 0 ] || fail "a tool call after the write: claude should not be called"
pass "a checkpoint followed by a tool call is not handed on: the stop at the threshold asks for a new one"

dispatch_sandbox
write_checkpoint_of s1
add_tool_call_at "$AFTER_ANY_WRITE"
OUT=$(PATH="$TMP/bin:$PATH" stop_of s1 true)
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "a tool call after the write, continuation stop: the stop should block and ask again: $OUT"
case "$(printf '%s' "$OUT" | jq -r .reason)" in
  "[SMITH_CTX_AUTO_RESET_BLOCKED] "*"tool call followed the earlier checkpoint"*) ;;
  *) fail "a tool call after the write, continuation stop: the block should be the checkpoint request and say why: $OUT" ;;
esac
[ "$(state_of s1)" = "state=idle" ] || fail "a tool call after the write, continuation stop: the session should be idle, got $(state_of s1)"
[ "$(claude_calls)" -eq 0 ] || fail "a tool call after the write, continuation stop: neither path should call claude"
OUT=$(PATH="$TMP/bin:$PATH" stop_of s1 true)
[ -z "$OUT" ] || fail "a continuation stop after that request, with no new checkpoint: nothing should be printed: $OUT"
pass "a checkpoint followed by a tool call is asked for again by a continuation stop too, once"

dispatch_sandbox
write_checkpoint_of s1
add_machine_message_at "$AFTER_ANY_WRITE"
PATH="$TMP/bin:$PATH" stop_of s1 false > /dev/null
[ "$(state_of s1)" = "state=continued" ] || fail "a machine message after the write: the session should be continued, got $(state_of s1)"
[ "$(claude_calls)" -eq 1 ] || fail "a machine message after the write: claude should be called once"
pass "a message after the write with no tool call leaves the checkpoint current"

dispatch_sandbox
printf 'state=checkpointed\nlabel=zq_label\nflag=\n' > "$TMP/plans/.ctx-reset-state-s1"
OUT=$(PATH="$TMP/bin:$PATH" stop_of s1 false)
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "no recorded write time: the stop at the threshold should block: $OUT"
[ "$(claude_calls)" -eq 0 ] || fail "no recorded write time: claude should not be called"
pass "a checkpoint with no recorded write time counts as worked on"

dispatch_sandbox
write_checkpoint_of s1
mv "$TMP/transcript.jsonl" "$TMP/transcript-elsewhere.jsonl"
for active in false true; do
  OUT=$(PATH="$TMP/bin:$PATH" stop_of s1 "$active")
  [ -z "$OUT" ] || fail "a transcript that cannot be read, stop_hook_active $active: the stop should be allowed with no output: $OUT"
done
[ "$(claude_calls)" -eq 0 ] || fail "a transcript that cannot be read: claude should not be called"
[ "$(state_of s1)" = "state=checkpointed" ] || fail "a transcript that cannot be read: the session should stay checkpointed, got $(state_of s1)"
pass "a checkpoint is not handed on while the transcript cannot be read"

new_sandbox
make_transcript $((CRITICAL_PCT - 1))
write_checkpoint_of s1
OUT=$(stop_of s1 false)
[ -z "$OUT" ] || fail "below the threshold, no tool call after the write: nothing should be printed: $OUT"
[ "$(state_of s1)" = "state=checkpointed" ] || fail "below the threshold, no tool call after the write: the session should stay checkpointed, got $(state_of s1)"
add_tool_call_at "$AFTER_ANY_WRITE"
OUT=$(stop_of s1 false)
[ -z "$OUT" ] || fail "below the threshold, a tool call after the write: nothing should be printed: $OUT"
[ "$(state_of s1)" = "state=idle" ] || fail "below the threshold, a tool call after the write: the session should be idle, got $(state_of s1)"
pass "below the threshold a checkpoint is kept until a tool call follows it"

record_checkpoint_written_at() {
  printf 'state=checkpointed\nlabel=zq_label\nflag=\nwritten_at=%s\n' "$1" > "$TMP/plans/.ctx-reset-state-s1"
}

add_line_to_transcript() {
  prepend_to_transcript "$1"
}

expect_handed_on() {
  PATH="$TMP/bin:$PATH" stop_of s1 false > /dev/null
  [ "$(state_of s1)" = "state=continued" ] || fail "$1: the checkpoint should be handed on, got $(state_of s1)"
}

expect_asked_again() {
  local out
  out=$(PATH="$TMP/bin:$PATH" stop_of s1 false)
  [ "$(printf '%s' "$out" | jq -r .decision)" = block ] || fail "$1: the stop should block and ask again: $out"
  [ "$(claude_calls)" -eq 0 ] || fail "$1: claude should not be called"
}

dispatch_sandbox
record_checkpoint_written_at 2026-11-22T08:00:00-05:00
add_tool_call_at 2026-11-22T12:59:59.000Z
expect_handed_on "a write time west of Greenwich, a tool call one second before it"
dispatch_sandbox
record_checkpoint_written_at 2026-11-22T08:00:00-05:00
add_tool_call_at 2026-11-22T13:00:01.000Z
expect_asked_again "a write time west of Greenwich, a tool call one second after it"
dispatch_sandbox
record_checkpoint_written_at 2026-11-22T18:30:00+05:30
add_tool_call_at 2026-11-22T12:59:59.000Z
expect_handed_on "a write time east of Greenwich with a half hour, a tool call one second before it"
dispatch_sandbox
record_checkpoint_written_at 2026-11-22T18:30:00+05:30
add_tool_call_at 2026-11-22T13:00:01.000Z
expect_asked_again "a write time east of Greenwich with a half hour, a tool call one second after it"
pass "the write time is compared as an instant, whatever its offset"

dispatch_sandbox
record_checkpoint_written_at 2026-11-22T08:00:00-05:00
add_tool_call_at 2026-11-22T13:00:00.900Z
expect_asked_again "a tool call in the same second as the write"
pass "a tool call in the same second as the write counts as work, since the write time holds no fraction"

dispatch_sandbox
record_checkpoint_written_at 2026-11-22T08:00:00-05:00
add_line_to_transcript '{"type":"assistant","timestamp":"2026-11-22T13:00:00.100Z","message":{"role":"assistant","content":[{"type":"tool_use","name":"Bash","input":{"command":"\"$HOME/.claude/skills/smith-checkpoint/scripts/write-checkpoint.sh\" zq_label"}}]}}'
expect_asked_again "a call of write-checkpoint.sh in the same second as the recorded write"
dispatch_sandbox
record_checkpoint_written_at 2026-11-22T08:00:00-05:00
add_line_to_transcript '{"type":"assistant","timestamp":"2026-11-22T13:00:01.000Z","message":{"role":"assistant","content":[{"type":"tool_use","name":"Bash","input":{"command":"\"$HOME/.claude/skills/smith-checkpoint/scripts/write-checkpoint.sh\" zq_label"}}]}}'
expect_asked_again "a call of write-checkpoint.sh dated after the recorded write"
pass "a call of write-checkpoint.sh counts as the write only when it is dated before the second of the recorded write"

add_write_call_at() {
  add_line_to_transcript "{\"type\":\"assistant\",\"timestamp\":\"$1\",\"message\":{\"role\":\"assistant\",\"content\":[{\"type\":\"tool_use\",\"name\":\"Bash\",\"input\":{\"command\":\"\\\"\$HOME/.claude/skills/smith-checkpoint/scripts/write-checkpoint.sh\\\" zq_label\"}}]}}"
}

dispatch_sandbox
record_checkpoint_written_at 2026-11-22T08:00:20-05:00
add_tool_call_at 2026-11-22T13:00:00.200Z
add_write_call_at 2026-11-22T13:00:00.100Z
expect_asked_again "a tool call sent with the write, after it, and dated before the write finished"
dispatch_sandbox
record_checkpoint_written_at 2026-11-22T08:00:20-05:00
add_write_call_at 2026-11-22T13:00:00.200Z
add_tool_call_at 2026-11-22T13:00:00.100Z
expect_handed_on "a tool call sent with the write, before it"
dispatch_sandbox
record_checkpoint_written_at 2026-11-22T08:00:20-05:00
add_line_to_transcript '{"type":"assistant","timestamp":"2026-11-22T13:00:00.100Z","message":{"role":"assistant","content":[{"type":"tool_use","name":"Bash","input":{"command":"sh write-checkpoint.sh zq_label"}},{"type":"tool_use","name":"Edit","input":{}}]}}'
expect_asked_again "a tool call in the same transcript line as the write, after it"
dispatch_sandbox
record_checkpoint_written_at 2026-11-22T08:00:20-05:00
add_write_call_at 2026-11-22T13:00:00.100Z
add_tool_call_at 2026-11-22T12:59:00.000Z
add_write_call_at 2026-11-22T12:58:00.000Z
expect_handed_on "an earlier checkpoint write, a tool call, then the write that was recorded"
pass "a tool call that comes after the call of write-checkpoint.sh in the transcript counts as work, whatever its timestamp"

dispatch_sandbox
write_checkpoint_of s1
add_line_to_transcript '{"type":"assistant","message":{"role":"assistant","content":[{"type":"tool_use","name":"Bash","input":{}}]}}'
expect_asked_again "a tool call with no timestamp"
pass "a tool call that carries no timestamp counts as work"

dispatch_sandbox
write_checkpoint_of s1
add_line_to_transcript 'not json {'
expect_handed_on "a line that is not JSON, no tool call after the write"
dispatch_sandbox
write_checkpoint_of s1
add_tool_call_at "$AFTER_ANY_WRITE"
add_line_to_transcript 'not json {'
expect_asked_again "a line that is not JSON, a tool call after the write"
pass "a transcript line that is not JSON is skipped and the other lines still decide"

new_sandbox
make_transcript $((CRITICAL_PCT - 1))
write_checkpoint_of s1
chmod 000 "$TMP/transcript.jsonl"
stop_of s1 false > /dev/null 2>&1
chmod 644 "$TMP/transcript.jsonl"
[ "$(state_of s1)" = "state=idle" ] || fail "a transcript that exists but cannot be opened: the checkpoint should count as worked on, got $(state_of s1)"
pass "a transcript that exists but cannot be opened counts as work"

dispatch_sandbox
record_checkpoint_written_at 2026-11-22T08:00:05-05:00
add_line_to_transcript '{"type":"assistant","timestamp":"2026-11-22T13:00:05.950Z","message":{"role":"assistant","content":[{"type":"tool_use","name":"Bash","input":{"command":"git add smith-checkpoint/scripts/write-checkpoint.sh"}}]}}'
add_tool_call_at 2026-11-22T13:00:05.900Z
add_write_call_at 2026-11-22T13:00:00.100Z
expect_asked_again "a command that names write-checkpoint.sh in the second of the write, after a tool call that followed the write"
dispatch_sandbox
record_checkpoint_written_at 2026-11-22T08:00:05-05:00
add_line_to_transcript '{"type":"assistant","timestamp":"2026-11-22T13:00:05.900Z","message":{"role":"assistant","content":[{"type":"tool_use","name":"Bash","input":{"command":"sed -i s/a/b/ src.py; git diff -- write-checkpoint.sh"}}]}}'
add_write_call_at 2026-11-22T13:00:00.100Z
expect_asked_again "a single command that works and names write-checkpoint.sh in the second of the write"
pass "a later command that only names write-checkpoint.sh does not hide a tool call that followed the write"

make_transcript_without_usage() {
  printf '%s\n' '{"type":"assistant","message":{"role":"assistant","model":"claude-sonnet-4-20250514"}}' > "$TMP/transcript.jsonl"
}

for active in false true; do
  dispatch_sandbox
  write_checkpoint_of s1
  make_transcript_without_usage
  OUT=$(PATH="$TMP/bin:$PATH" stop_of s1 "$active")
  expect_allowed_with_code "stop_hook_active $active, checkpointed, context not measurable" SMITH_CTX_CONTEXT_UNMEASURED "$OUT"
  case "$(printf '%s' "$OUT" | jq -r .systemMessage)" in
    *zq_label*"/clear"*) ;;
    *) fail "stop_hook_active $active, context not measurable: the notice should name the label and /clear: $OUT" ;;
  esac
  [ "$(claude_calls)" -eq 0 ] || fail "stop_hook_active $active, context not measurable: claude should not be called"
  [ "$(state_of s1)" = "state=checkpointed" ] || fail "stop_hook_active $active, context not measurable: the session should stay checkpointed, got $(state_of s1)"
done
pass "a checkpoint whose context level cannot be measured is not handed on, and the stop says so"

exit_marker_sandbox() {
  dispatch_sandbox
  write_checkpoint_of s1
  add_tool_call_at "$AFTER_ANY_WRITE"
  local key
  key=$(bash -c 'source "$1"; session_key "" "$2"' _ "$HERE/../../../smith-ctx-claude/scripts/lib-context.sh" "$TMP")
  printf '\ns1\n' > "$TMP/plans/.pending-reload-$key"
  : > "$TMP/plans/.pending-reload-$key.exit-marker"
  EXIT_MARKER_FILE="$TMP/plans/.pending-reload-$key.exit-marker"
}

exit_marker_sandbox
OUT=$(PATH="$TMP/bin:$PATH" stop_of s1 true)
[ -z "$OUT" ] || fail "a continuation stop with work done and this session's exit marker: nothing should be printed: $OUT"
[ "$(state_of s1)" = "state=idle" ] || fail "a continuation stop with work done and this session's exit marker: the record should be reset to idle, got $(state_of s1)"
[ "$(claude_calls)" -eq 0 ] || fail "a continuation stop with work done and this session's exit marker: claude should not be called"
[ ! -e "$EXIT_MARKER_FILE" ] || fail "a continuation stop with work done and this session's exit marker: the marker should be consumed"
pass "a continuation stop of a checkpoint a tool call followed, with this session's exit marker, resets the record and is allowed silently"

exit_marker_sandbox
OUT=$(PATH="$TMP/bin:$PATH" stop_of s1 false)
[ -z "$OUT" ] || fail "a stop with work done and this session's exit marker: nothing should be printed: $OUT"
[ "$(state_of s1)" = "state=checkpointed" ] || fail "a stop with work done and this session's exit marker: the record should stay checkpointed, got $(state_of s1)"
pass "a stop other than a continuation stop, with this session's exit marker, is allowed before the state is asked"

echo "PASS: enforce-clear-state"
) || exit 1

(
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
HOOK="$HERE/../../../smith-ctx-claude/scripts/enforce-clear.sh"
STATE_SCRIPT="$HERE/../../../smith-ctx-claude/scripts/ctx-reset-state.sh"
source "$HERE/../../../smith-ctx-claude/scripts/lib-context.sh"

readonly CRITICAL_PCT=60
readonly SONNET_4_CONTEXT_TOKENS=200000
readonly LABEL=zq_label
readonly SUCCESSOR=abc12345

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: enforce-clear-state-dispatch - $1"; }

new_sandbox() {
  TMP=$(scratch_folder)
  mkdir -p "$TMP/plans" "$TMP/bin"
  export CLAUDE_CONFIG_DIR="$TMP"
  export _SMITH_PPID=12345
  export CLAUDE_JOB_DIR="$TMP"
  unset CTX_CONTEXT_CRITICAL_PCT CTX_AUTO_RESET_DISPATCH
  CALLS_LOG="$TMP/claude-calls.log"
  RESTORE_FLAG="$TMP/plans/.pending-memory-restore-20260101T010000-1"
  PHYSICAL_KEY=$(session_key "" "$(cd "$TMP" && pwd -P)")
}

write_fake_claude() {
  local exit_status=$1 output=$2
  cat > "$TMP/bin/claude" <<FAKE
#!/bin/bash
{ echo call; printf '%s\n' "\$@"; } >> "$CALLS_LOG"
printf '%s\n' "$output"
exit $exit_status
FAKE
  chmod +x "$TMP/bin/claude"
}

call_count() {
  [ -f "$CALLS_LOG" ] || { echo 0; return; }
  grep -c '^call$' "$CALLS_LOG"
}

call_arguments() {
  sed -n '2,$p' "$CALLS_LOG"
}

make_transcript() {
  local tokens=$((SONNET_4_CONTEXT_TOKENS * $1 / 100))
  printf '%s\n' "{\"type\":\"assistant\",\"message\":{\"role\":\"assistant\",\"model\":\"claude-sonnet-4-20250514\",\"usage\":{\"input_tokens\":$tokens,\"output_tokens\":0}}}" > "$TMP/transcript.jsonl"
}

stop_of() {
  local session=$1 active=$2
  printf '%s' "{\"stop_hook_active\":$active,\"cwd\":\"$TMP\",\"session_id\":\"$session\",\"transcript_path\":\"$TMP/transcript.jsonl\"}" | PATH="$TMP/bin:$PATH" bash "$HOOK"
}

state_of() {
  "$STATE_SCRIPT" "$1" show
}

write_restore_flag() {
  local label=$1 key=$2
  printf 'smith-checkpoint\n2026-01-01T01:00:00+0000\n%s\n%s\n%s\n' "$(cd "$TMP" && pwd -P)" "$label" "$key" > "$RESTORE_FLAG"
}

reach_checkpointed_by_the_hook() {
  make_transcript "$CRITICAL_PCT"
  stop_of s1 false > /dev/null
  write_restore_flag "$LABEL" "$PHYSICAL_KEY"
  "$STATE_SCRIPT" s1 checkpoint-written "label=$LABEL" "flag=$RESTORE_FLAG" > /dev/null
}

message_of() {
  printf '%s' "$1" | jq -r '.systemMessage // empty' 2>/dev/null
}

for active in true false; do
  new_sandbox
  write_fake_claude 0 "backgrounded · $SUCCESSOR"
  reach_checkpointed_by_the_hook
  OUT=$(stop_of s1 "$active")
  [ "$(call_count)" -eq 1 ] || fail "stop_hook_active $active: a stop after the checkpoint should call claude once, got $(call_count): $OUT"
  args=()
  while IFS= read -r line; do args+=("$line"); done < <(call_arguments)
  [ "${args[0]}" = --bg ] || fail "stop_hook_active $active: claude should get --bg first: ${args[*]}"
  [ "${args[1]}" = "--name=2026-01-01T01:00 $LABEL" ] || fail "stop_hook_active $active: the name should be one --name= argument of the checkpoint time to the minute, then the label: ${args[1]}"
  [ "${args[2]}" = -- ] || fail "stop_hook_active $active: -- should follow the name: ${args[*]}"
  [ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "stop_hook_active $active: a recognized launch should block once: $OUT"
  case "$(printf '%s' "$OUT" | jq -r .reason)" in
    "[SMITH_CTX_CONTINUED] "*"$SUCCESSOR"*) ;;
    *) fail "stop_hook_active $active: the block reason should start with its code and name the successor: $OUT" ;;
  esac
  [ "$(state_of s1)" = "state=continued" ] || fail "stop_hook_active $active: the session should be continued, got $(state_of s1)"
  [ "$("$STATE_SCRIPT" s1 show-field successor)" = "$SUCCESSOR" ] || fail "stop_hook_active $active: the successor should be recorded"
  [ ! -e "$RESTORE_FLAG" ] || fail "stop_hook_active $active: the restore flag should no longer match the pending restore glob"
  [ -f "$TMP/plans/.consumed-memory-restore-20260101T010000-1" ] || fail "stop_hook_active $active: the restore flag should be renamed to its consumed name"
  OUT=$(stop_of s1 true)
  [ "$(call_count)" -eq 1 ] || fail "stop_hook_active $active: a later stop should not call claude again"
  [ "$(printf '%s' "$OUT" | jq -r 'has("decision")')" = false ] || fail "stop_hook_active $active: a later stop must not block: $OUT"
  case "$(message_of "$OUT")" in "[SMITH_CTX_ALREADY_CONTINUED] "*) ;; *) fail "stop_hook_active $active: a later stop should give the already-continued notice: $OUT" ;; esac
done
pass "a stop after the checkpoint dispatches once, blocks with the successor and consumes the restore flag"

new_sandbox
write_fake_claude 1 "error: background sessions are unavailable"
reach_checkpointed_by_the_hook
OUT=$(stop_of s1 true)
[ "$(call_count)" -eq 1 ] || fail "unrecognized launch: claude should be called once, got $(call_count)"
[ "$(printf '%s' "$OUT" | jq -r 'has("decision")')" = false ] || fail "unrecognized launch: the stop must be allowed: $OUT"
MESSAGE=$(message_of "$OUT")
case "$MESSAGE" in "[SMITH_CTX_DISPATCH_FAILED] "*) ;; *) fail "unrecognized launch: the notice should start with its code: $OUT" ;; esac
case "$MESSAGE" in *"$LABEL"*"error: background sessions are unavailable"*"/clear"*) ;; *) fail "unrecognized launch: the notice should name the label, the launch output and /clear: $OUT" ;; esac
[ "$(state_of s1)" = "state=continued" ] || fail "unrecognized launch: the session should be continued, got $(state_of s1)"
[ -f "$RESTORE_FLAG" ] || fail "unrecognized launch: the restore flag should stay for /clear"
OUT=$(stop_of s1 true)
[ "$(call_count)" -eq 1 ] || fail "unrecognized launch: a later stop should never retry"
MESSAGE=$(message_of "$OUT")
case "$MESSAGE" in "[SMITH_CTX_ALREADY_CONTINUED] "*"is not tried again"*) ;; *) fail "unrecognized launch: a later stop should say the launch is not tried again: $OUT" ;; esac
pass "an unrecognized launch is reported, keeps the restore flag and is never retried"

for active in true false; do
  new_sandbox
  write_fake_claude 0 "backgrounded · $SUCCESSOR"
  reach_checkpointed_by_the_hook
  "$STATE_SCRIPT" s1 stop high=1 active=0 dispatch=on worked=0 > /dev/null
  OUT=$(stop_of s1 "$active")
  [ "$(call_count)" -eq 0 ] || fail "launch never reported, stop_hook_active $active: claude should not be called"
  case "$(message_of "$OUT")" in "[SMITH_CTX_ALREADY_CONTINUED] "*"is not tried again"*) ;; *) fail "launch never reported, stop_hook_active $active: the stop should say the launch is not tried again: $OUT" ;; esac
  [ "$(state_of s1)" = "state=continued" ] || fail "launch never reported, stop_hook_active $active: the session should stay continued, got $(state_of s1)"
done
pass "a session recorded as continued whose launch was never reported is not launched again"

new_sandbox
write_fake_claude 0 "usage: claude [options]"
reach_checkpointed_by_the_hook
OUT=$(stop_of s1 true)
case "$(message_of "$OUT")" in "[SMITH_CTX_DISPATCH_FAILED] "*) ;; *) fail "exit 0 with an unrecognized output: the launch should be reported as failed: $OUT" ;; esac
new_sandbox
write_fake_claude 1 "backgrounded · $SUCCESSOR"
reach_checkpointed_by_the_hook
OUT=$(stop_of s1 true)
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "exit 1 with a recognized output: the launch should block as continued: $OUT"
case "$(printf '%s' "$OUT" | jq -r .reason)" in "[SMITH_CTX_CONTINUED] "*"$SUCCESSOR"*) ;; *) fail "exit 1 with a recognized output: the block reason should name the successor: $OUT" ;; esac
pass "a launch is recognized by its output, not by its exit status"

new_sandbox
write_fake_claude 0 "backgrounded · $SUCCESSOR"
make_transcript "$CRITICAL_PCT"
stop_of s1 false > /dev/null
"$STATE_SCRIPT" s1 checkpoint-written "label=$LABEL" flag= > /dev/null
OUT=$(stop_of s1 true)
[ "$(call_count)" -eq 1 ] || fail "no restore flag: claude should be called once, got $(call_count): $OUT"
args=()
while IFS= read -r line; do args+=("$line"); done < <(call_arguments)
[ "${args[1]}" = "--name=$LABEL" ] || fail "no restore flag: the name should be the label alone, got '${args[1]}'"
pass "without a restore flag the background session is named by the label alone"

new_sandbox
write_fake_claude 0 "backgrounded · $SUCCESSOR"
make_transcript "$CRITICAL_PCT"
stop_of s1 false > /dev/null
"$STATE_SCRIPT" s1 checkpoint-written "label=-zq_dashed" flag= > /dev/null
stop_of s1 true > /dev/null
args=()
while IFS= read -r line; do args+=("$line"); done < <(call_arguments)
[ "${args[1]}" = "--name=-zq_dashed" ] || fail "a label that starts with - should stay inside the --name= argument, got '${args[1]}'"
[ "${args[2]}" = -- ] || fail "-- should follow the name, got '${args[2]}'"
pass "a label that starts with - is passed as the value of --name=, never as an option"

new_sandbox
write_fake_claude 0 "backgrounded · $SUCCESSOR"
make_transcript "$CRITICAL_PCT"
stop_of s1 false > /dev/null
printf 'smith-checkpoint\n2030-05-05T05:05:00+0000\n%s\n%s\n%s\n' "$TMP" "$LABEL" "$PHYSICAL_KEY" > "$TMP/outside-flag"
"$STATE_SCRIPT" s1 checkpoint-written "label=$LABEL" "flag=$TMP/outside-flag" > /dev/null
stop_of s1 true > /dev/null
args=()
while IFS= read -r line; do args+=("$line"); done < <(call_arguments)
[ "${args[1]}" = "--name=$LABEL" ] || fail "a flag outside the flags folder should not be read, got '${args[1]}'"
[ -f "$TMP/outside-flag" ] || fail "a flag outside the flags folder should be left alone"
pass "a restore flag outside the flags folder is neither read nor moved"

new_sandbox
write_fake_claude 1 "error: background sessions are unavailable"
make_transcript "$CRITICAL_PCT"
stop_of s1 false > /dev/null
"$STATE_SCRIPT" s1 checkpoint-written "label=$LABEL" flag= > /dev/null
MESSAGE=$(message_of "$(stop_of s1 true)")
case "$MESSAGE" in "[SMITH_CTX_DISPATCH_FAILED] "*"$LABEL"*"restore it by its label in a new session"*) ;; *) fail "failed launch without a restore flag: the notice should say to restore by the label: $MESSAGE" ;; esac
case "$MESSAGE" in *"/clear"*) fail "failed launch without a restore flag: the notice must not say /clear restores the checkpoint: $MESSAGE" ;; esac
pass "a failed launch of a checkpoint without a restore flag says to restore it by its label"

new_sandbox
cat > "$TMP/bin/claude" <<FAKE
#!/bin/bash
echo call >> "$CALLS_LOG"
chmod 555 "$TMP/plans"
printf '%s\n' "backgrounded · $SUCCESSOR"
FAKE
chmod +x "$TMP/bin/claude"
reach_checkpointed_by_the_hook
OUT=$(stop_of s1 true 2>"$TMP/stderr")
chmod 755 "$TMP/plans"
[ "$(call_count)" -eq 1 ] || fail "state write failing after the launch: claude should be called once, got $(call_count)"
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "state write failing after the launch: the stop should still block once: $OUT"
case "$(printf '%s' "$OUT" | jq -r .reason)" in "[SMITH_CTX_CONTINUED] "*"$SUCCESSOR"*) ;; *) fail "state write failing after the launch: the block reason should name the successor: $OUT" ;; esac
grep -qF "$RESTORE_FLAG" "$TMP/stderr" || fail "state write failing after the launch: the failed set-aside of the restore flag should be reported on stderr: $(cat "$TMP/stderr")"
pass "a recognized launch is reported with the successor even when the state cannot record it, and a failed set-aside is reported"

new_sandbox
cat > "$TMP/bin/claude" <<FAKE
#!/bin/bash
echo call >> "$CALLS_LOG"
chmod 555 "$TMP/plans"
printf '%s\n' "error: background sessions are unavailable"
FAKE
chmod +x "$TMP/bin/claude"
reach_checkpointed_by_the_hook
OUT=$(stop_of s1 true 2>"$TMP/stderr")
chmod 755 "$TMP/plans"
[ "$(call_count)" -eq 1 ] || fail "state write failing after an unrecognized launch: claude should be called once, got $(call_count)"
[ "$(printf '%s' "$OUT" | jq -r 'has("decision")')" = false ] || fail "state write failing after an unrecognized launch: the stop must be allowed: $OUT"
MESSAGE=$(message_of "$OUT")
case "$MESSAGE" in "[SMITH_CTX_DISPATCH_FAILED] "*"$LABEL"*"error: background sessions are unavailable"*) ;; *) fail "state write failing after an unrecognized launch: the failure should still be reported: $OUT" ;; esac
pass "an unrecognized launch is reported even when the state cannot record it"

make_the_restore_flag_newest() {
  touch -t 203001010000.00 "$RESTORE_FLAG"
}

add_tool_call_after_the_write() {
  printf '%s\n' '{"type":"assistant","timestamp":"2099-01-01T00:00:00.000Z","message":{"role":"assistant","content":[{"type":"tool_use","name":"Bash","input":{}}]}}' | cat - "$TMP/transcript.jsonl" > "$TMP/transcript.jsonl.new"
  mv "$TMP/transcript.jsonl.new" "$TMP/transcript.jsonl"
}

for active in true false; do
  new_sandbox
  write_fake_claude 0 "backgrounded · $SUCCESSOR"
  reach_checkpointed_by_the_hook
  make_the_restore_flag_newest
  add_tool_call_after_the_write
  OUT=$(stop_of s1 "$active")
  [ "$(call_count)" -eq 0 ] || fail "a tool call after the write, stop_hook_active $active: neither the state nor the older path should call claude, got $(call_count): $OUT"
  [ "$(state_of s1)" = "state=idle" ] || fail "a tool call after the write, stop_hook_active $active: the session should be idle, got $(state_of s1)"
  [ -f "$RESTORE_FLAG" ] || fail "a tool call after the write, stop_hook_active $active: the restore flag should stay for /clear"
  stop_of s1 true > /dev/null
  [ "$(call_count)" -eq 0 ] || fail "a tool call after the write, stop_hook_active $active: a later continuation stop should not let the older path dispatch the restore flag, got $(call_count)"
done
pass "a checkpoint followed by a tool call is dispatched by neither the state nor the older path, and its restore flag stays"

echo "PASS: enforce-clear-state-dispatch"
) || exit 1

(
# The successor of a foreground session hosted in Orca: `orca agent launch`,
# behind a profile guard. `claude` and `orca` are stubs on PATH; no real
# session starts. See docs/smith-ctx-claude/scripts/enforce-clear.sh/spec.md
# EC-8 to EC-10.
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
HOOK="$HERE/../../../smith-ctx-claude/scripts/enforce-clear.sh"
STATE_SCRIPT="$HERE/../../../smith-ctx-claude/scripts/ctx-reset-state.sh"
source "$HERE/../../../smith-ctx-claude/scripts/lib-context.sh"

readonly CRITICAL_PCT=60
readonly SONNET_4_CONTEXT_TOKENS=200000
readonly LABEL=zq_orca_label
readonly NULL_ACCOUNT='{"ok":true,"result":{"accounts":[],"activeAccountId":null}}'

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: enforce-clear-orca-launch - $1"; }

new_sandbox() {
  TMP=$(scratch_folder)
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
) || exit 1

echo "PASS: enforce-clear"
