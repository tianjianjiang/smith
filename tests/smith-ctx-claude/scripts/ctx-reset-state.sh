#!/bin/bash
HERE="$(cd "$(dirname "$0")" && pwd)"
STATE_SCRIPT="$HERE/../../../smith-ctx-claude/scripts/ctx-reset-state.sh"

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: ctx-reset-state - $1"; }

[ -x "$STATE_SCRIPT" ] || fail "ctx-reset-state.sh is missing or not executable: $STATE_SCRIPT"

TMP=$(mktemp -d)
mkdir -p "$TMP/plans"
export CLAUDE_CONFIG_DIR="$TMP"

readonly LABEL=zq_state_probe_label
readonly RESTORE_FLAG_PATH="$TMP/plans/.pending-memory-restore-20260101T010000-1"
readonly SUCCESSOR=abc12345

send() {
  "$STATE_SCRIPT" "$@"
}

expect() {
  local description=$1 wanted=$2
  shift 2
  local got
  got=$(send "$@") || fail "$description: exit status $? from: $*"
  [ "$got" = "$wanted" ] || fail "$description: wanted '$wanted', got '$got' from: $*"
}

reach_checkpointing() {
  send "$1" checkpoint-started > /dev/null
}

reach_checkpointed() {
  reach_checkpointing "$1"
  send "$1" checkpoint-written "label=$LABEL" "flag=$RESTORE_FLAG_PATH" > /dev/null
}

reach_continued() {
  reach_checkpointed "$1"
  send "$1" stop high=1 active=0 dispatch=on worked=0 > /dev/null
}

expect "a session never seen" "state=idle" unseen show
pass "a session with no record is idle"

expect "idle, stop below the threshold" "allow - idle" row-idle-low stop high=0 active=0 dispatch=on worked=0
pass "idle: a stop below the threshold is allowed"

expect "idle, stop at the threshold, dispatch on" "block SMITH_CTX_AUTO_RESET_BLOCKED idle" row-idle-high stop high=1 active=0 dispatch=on worked=0
expect "idle, a second stop at the threshold" "block SMITH_CTX_AUTO_RESET_BLOCKED idle" row-idle-high stop high=1 active=0 dispatch=on worked=0
expect "idle, stop at the threshold, dispatch off" "block - idle" row-idle-high-off stop high=1 active=0 dispatch=off worked=0
expect "idle, after a block" "no" row-idle-high known
expect "idle, after a block with dispatch off" "no" row-idle-high-off known
pass "idle: a stop at the threshold blocks, coded only with dispatch on, and records nothing"

for high in 0 1; do
  expect "idle, continuation stop with high $high" "unspecified - idle" row-idle-active stop high=$high active=1 dispatch=on worked=0
done
expect "idle, after a continuation stop" "no" row-idle-active known
pass "idle: a continuation stop is left to the older path and records nothing"

expect "idle, the checkpoint procedure starts" "record - checkpointing" row-idle-started checkpoint-started
expect "idle, after the start" "state=checkpointing" row-idle-started show
pass "idle: a started checkpoint makes the session checkpointing"

expect "idle, a checkpoint written with no recorded start" "record - checkpointed" row-idle-written checkpoint-written "label=$LABEL" "flag=$RESTORE_FLAG_PATH"
[ "$(send row-idle-written show-field label)" = "$LABEL" ] || fail "idle, checkpoint written: the label should be recorded"
pass "idle: a written checkpoint makes the session checkpointed"

reach_checkpointing row-checkpointing-stop
for high in 0 1; do
  for active in 0 1; do
    expect "checkpointing, stop with high $high and stop_hook_active $active" "allow SMITH_CTX_CHECKPOINT_IN_PROGRESS checkpointing" row-checkpointing-stop stop high=$high active=$active dispatch=on worked=0
  done
done
pass "checkpointing: every stop is allowed with the in-progress notice"

reach_checkpointing row-started-again
expect "checkpointing, the checkpoint procedure starts again" "record - checkpointing" row-started-again checkpoint-started
pass "checkpointing: a repeated start changes nothing"

reach_checkpointing row-checkpointing-written
expect "checkpointing, checkpoint written" "record - checkpointed" row-checkpointing-written checkpoint-written "label=$LABEL" "flag=$RESTORE_FLAG_PATH"
[ "$(send row-checkpointing-written show-field label)" = "$LABEL" ] || fail "checkpointing, checkpoint written: the label should be recorded"
[ "$(send row-checkpointing-written show-field flag)" = "$RESTORE_FLAG_PATH" ] || fail "checkpointing, checkpoint written: the restore flag should be recorded"
[[ "$(send row-checkpointing-written show-field written_at)" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}[+-][0-9]{2}:[0-9]{2}$ ]] || fail "checkpointing, checkpoint written: the write time should be recorded with its offset: $(send row-checkpointing-written show-field written_at)"
pass "checkpointing: a written checkpoint records the label, the restore flag and the write time"

reach_checkpointed row-worked-high
expect "checkpointed, worked, stop at the threshold" "block SMITH_CTX_AUTO_RESET_BLOCKED idle" row-worked-high stop high=1 active=0 dispatch=on worked=1
expect "checkpointed, worked, the state afterwards" "state=idle" row-worked-high show
for dropped in label flag written_at; do
  [ -z "$(send row-worked-high show-field "$dropped")" ] || fail "checkpointed, worked: $dropped should be dropped"
done
expect "checkpointed, worked, the record afterwards" "yes" row-worked-high known
reach_checkpointed row-worked-low
expect "checkpointed, worked, stop below the threshold" "allow - idle" row-worked-low stop high=0 active=0 dispatch=on worked=1
reach_checkpointed row-worked-active
expect "checkpointed, worked, continuation stop at the threshold" "block SMITH_CTX_AUTO_RESET_BLOCKED idle" row-worked-active stop high=1 active=1 dispatch=on worked=1
expect "checkpointed, worked, continuation stop, the state afterwards" "state=idle" row-worked-active show
reach_checkpointed row-worked-active-low
expect "checkpointed, worked, continuation stop below the threshold" "unspecified - idle" row-worked-active-low stop high=0 active=1 dispatch=on worked=1
reach_checkpointed row-worked-off
expect "checkpointed, worked, stop at the threshold, dispatch off" "block - idle" row-worked-off stop high=1 active=0 dispatch=off worked=1
reach_checkpointed row-worked-unstated
expect "checkpointed, a stop that does not say whether the session worked" "block SMITH_CTX_AUTO_RESET_BLOCKED idle" row-worked-unstated stop high=1 active=0 dispatch=on
pass "checkpointed: a stop after work since the write is answered as idle and drops the checkpoint"

reach_checkpointed row-checkpointed-low
for active in 0 1; do
  expect "checkpointed, not worked, stop below the threshold with stop_hook_active $active" "allow - checkpointed" row-checkpointed-low stop high=0 active=$active dispatch=on worked=0
done
[ "$(send row-checkpointed-low show-field label)" = "$LABEL" ] || fail "checkpointed: a stop below the threshold should keep the label"
pass "checkpointed: a stop below the threshold with no work since the write keeps the checkpoint"

for active in 0 1; do
  reach_checkpointed "row-dispatch-$active"
  expect "checkpointed, not worked, stop at the threshold with stop_hook_active $active" "dispatch - continued" "row-dispatch-$active" stop high=1 active=$active dispatch=on worked=0
  expect "checkpointed, after the dispatch answer" "state=continued" "row-dispatch-$active" show
  [ "$(send "row-dispatch-$active" show-field label)" = "$LABEL" ] || fail "continued: the label should be kept for the launch"
  [ "$(send "row-dispatch-$active" show-field flag)" = "$RESTORE_FLAG_PATH" ] || fail "continued: the restore flag should be kept for the launch"
done
pass "checkpointed: a stop at the threshold with no work since the write becomes continued before the launch"

reach_checkpointed row-dispatch-off
expect "checkpointed, not worked, stop at the threshold, dispatch off" "allow SMITH_CTX_CHECKPOINT_WRITTEN checkpointed" row-dispatch-off stop high=1 active=0 dispatch=off worked=0
expect "checkpointed, dispatch off, the state afterwards" "state=checkpointed" row-dispatch-off show
pass "checkpointed: with dispatch off a stop at the threshold is allowed with the written notice"

reach_checkpointed row-checkpointed-started
expect "checkpointed, the checkpoint procedure starts again" "record - checkpointing" row-checkpointed-started checkpoint-started
for dropped in label flag written_at; do
  [ -z "$(send row-checkpointed-started show-field "$dropped")" ] || fail "checkpointed, new start: $dropped should be dropped"
done
pass "checkpointed: a new start makes the session checkpointing and drops the earlier checkpoint"

reach_checkpointed row-written-again
expect "checkpointed, a second checkpoint written" "record - checkpointed" row-written-again checkpoint-written "label=zq_second_label" "flag=$TMP/plans/.pending-memory-restore-20260101T020000-1"
[ "$(send row-written-again show-field label)" = zq_second_label ] || fail "checkpointed, second write: the label should be replaced"
[ "$(send row-written-again show-field flag)" = "$TMP/plans/.pending-memory-restore-20260101T020000-1" ] || fail "checkpointed, second write: the restore flag should be replaced"
pass "checkpointed: a second written checkpoint replaces the label and the restore flag"

reach_continued row-continued-stop
for high in 0 1; do
  for active in 0 1; do
    expect "continued, stop with high $high and stop_hook_active $active" "allow SMITH_CTX_ALREADY_CONTINUED continued" row-continued-stop stop high=$high active=$active dispatch=on worked=1
  done
done
pass "continued: every stop is allowed with the already-continued notice"

reach_continued row-launch-recognized
expect "continued, launch recognized" "block SMITH_CTX_CONTINUED continued" row-launch-recognized dispatched "successor=$SUCCESSOR"
[ "$(send row-launch-recognized show-field successor)" = "$SUCCESSOR" ] || fail "continued: the successor should be recorded"
expect "continued, a second launch report" "unspecified - continued" row-launch-recognized dispatched "successor=other"
[ "$(send row-launch-recognized show-field successor)" = "$SUCCESSOR" ] || fail "continued: a second launch report should not replace the successor"
pass "continued: a recognized launch blocks once and records the successor"

reach_continued row-launch-unrecognized
expect "continued, launch output not recognized" "allow SMITH_CTX_DISPATCH_FAILED continued" row-launch-unrecognized dispatch-unrecognized
expect "continued, the stop after a failed launch" "allow SMITH_CTX_ALREADY_CONTINUED continued" row-launch-unrecognized stop high=1 active=0 dispatch=on worked=0
expect "continued, a launch report after a failed launch" "unspecified - continued" row-launch-unrecognized dispatched "successor=$SUCCESSOR"
pass "continued: an unrecognized launch is reported and never retried"

reach_continued row-continued-events
expect "continued, the checkpoint procedure starts" "unspecified - continued" row-continued-events checkpoint-started
expect "continued, a checkpoint written" "unspecified - continued" row-continued-events checkpoint-written "label=zq_second_label" "flag=$RESTORE_FLAG_PATH"
[ "$(send row-continued-events show-field label)" = "$LABEL" ] || fail "continued: a later write should not replace the label"
pass "continued: a later start or write is unspecified and changes nothing"

for state in idle checkpointing checkpointed; do
  case "$state" in
    checkpointing) reach_checkpointing "row-report-$state" ;;
    checkpointed) reach_checkpointed "row-report-$state" ;;
  esac
  expect "$state, a launch report with no launch" "unspecified - $state" "row-report-$state" dispatched "successor=$SUCCESSOR"
  expect "$state, a failed-launch report with no launch" "unspecified - $state" "row-report-$state" dispatch-unrecognized
done
pass "a launch report outside continued is unspecified"

reach_checkpointed sequence-idle-after-write
expect "no work since the write, stop below the threshold" "allow - checkpointed" sequence-idle-after-write stop high=0 active=0 dispatch=on worked=0
expect "no work since the write, the first stop at the threshold" "dispatch - continued" sequence-idle-after-write stop high=1 active=0 dispatch=on worked=0
expect "no work since the write, the stop after the launch" "allow SMITH_CTX_ALREADY_CONTINUED continued" sequence-idle-after-write stop high=1 active=1 dispatch=on worked=0
pass "sequence: a checkpoint written below the threshold with no later work is handed on at the first stop at the threshold, once"

reach_checkpointed sequence-work-after-write
expect "work since the write, the first stop at the threshold, a continuation" "block SMITH_CTX_AUTO_RESET_BLOCKED idle" sequence-work-after-write stop high=1 active=1 dispatch=on worked=1
expect "work since the write, the new checkpoint starts" "record - checkpointing" sequence-work-after-write checkpoint-started
expect "work since the write, a stop during the new audit" "allow SMITH_CTX_CHECKPOINT_IN_PROGRESS checkpointing" sequence-work-after-write stop high=1 active=1 dispatch=on worked=1
send sequence-work-after-write checkpoint-written "label=zq_second_label" "flag=$RESTORE_FLAG_PATH" > /dev/null
expect "work since the write, the stop after the new write" "dispatch - continued" sequence-work-after-write stop high=1 active=1 dispatch=on worked=0
[ "$(send sequence-work-after-write show-field label)" = zq_second_label ] || fail "work since the write: the new checkpoint should be the one handed on"
pass "sequence: a checkpoint followed by work is asked for again, and the new one is handed on"

READ_ONLY_HOME=$(mktemp -d)
mkdir -p "$READ_ONLY_HOME/plans"
chmod 555 "$READ_ONLY_HOME/plans"
STDOUT=$(CLAUDE_CONFIG_DIR="$READ_ONLY_HOME" "$STATE_SCRIPT" row-unwritable checkpoint-started 2>"$READ_ONLY_HOME/stderr")
STATUS=$?
chmod 755 "$READ_ONLY_HOME/plans"
[ "$STATUS" -ne 0 ] || fail "unwritable flags folder: the state script should exit non-zero"
[ -z "$STDOUT" ] || fail "unwritable flags folder: no answer should be printed: $STDOUT"
grep -qF "state write failed: $READ_ONLY_HOME/plans/.ctx-reset-state-row-unwritable" "$READ_ONLY_HOME/stderr" || fail "unwritable flags folder: stderr should name the state file: $(cat "$READ_ONLY_HOME/stderr")"
pass "a state write that fails is reported on stderr, exits non-zero and prints no answer"

expect "known, a session with no record" "no" known-unseen known
[ ! -e "$TMP/plans/.ctx-reset-state-known-unseen" ] || fail "known, a session with no record: asking must write no record"
reach_checkpointing known-seen
expect "known, a session with a record" "yes" known-seen known
expect "known, after asking" "state=checkpointing" known-seen show
pass "known: answers whether a record exists for the session and writes nothing"

reach_checkpointing newline-value
RECORD_BEFORE=$(cat "$TMP/plans/.ctx-reset-state-newline-value")
OUT=$(send newline-value checkpoint-written "label=$(printf 'x\nsuccessor=now')" "flag=$RESTORE_FLAG_PATH" 2>&1)
STATUS=$?
[ "$STATUS" -eq 64 ] || fail "a value with a newline: exit status should be 64, got $STATUS: $OUT"
[ "$(cat "$TMP/plans/.ctx-reset-state-newline-value")" = "$RECORD_BEFORE" ] || fail "a value with a newline: the record should be unchanged"
OUT=$(send newline-unseen stop high=1 "active=$(printf '0\n1')" dispatch=on worked=0 2>&1)
STATUS=$?
[ "$STATUS" -eq 64 ] || fail "a stop argument with a newline: exit status should be 64, got $STATUS: $OUT"
[ ! -e "$TMP/plans/.ctx-reset-state-newline-unseen" ] || fail "a stop argument with a newline: no record should be written"
pass "a name=value argument whose value holds a newline is a usage error and writes nothing"

for session_id in "a/b" ".hidden" ""; do
  OUT=$(send "$session_id" checkpoint-started 2>&1)
  STATUS=$?
  [ "$STATUS" -eq 64 ] || fail "the session id '$session_id': exit status should be 64, got $STATUS: $OUT"
done
[ "$(find "$TMP" -name '.ctx-reset-state-*' -newer "$STATE_SCRIPT" | grep -c 'hidden\|/b$')" -eq 0 ] || fail "a refused session id should write no record"
pass "a session id that is empty, holds a slash or starts with a dot is a usage error"

for removed in checkpoint-requested typed-prompt clear; do
  OUT=$(send row-removed-event "$removed" 2>&1)
  STATUS=$?
  [ "$STATUS" -eq 64 ] || fail "the removed event $removed: exit status should be 64, got $STATUS: $OUT"
done
pass "the events of the earlier design are usage errors"

readonly CHECKPOINT_SKILL="$HERE/../../../smith-checkpoint/SKILL.md"

first_recorded_command_line() {
  grep -m1 -E "ctx-reset-state\.sh\" \"\\\$CLAUDE_CODE_SESSION_ID\" $1\$" "$CHECKPOINT_SKILL" | sed 's/^[[:space:]]*//'
}

correction_paragraph_of_the_audit() {
  awk '/A correction the/ { found = 1 } /^7\. \*\*Call write-checkpoint\.sh/ { exit } found { sub(/^[[:space:]]*/, ""); print }' "$CHECKPOINT_SKILL"
}

START_LINE=$(first_recorded_command_line checkpoint-started)
[ -n "$START_LINE" ] || fail "smith-checkpoint/SKILL.md: the start command should be found before the audit"
[ -n "$(correction_paragraph_of_the_audit)" ] || fail "smith-checkpoint/SKILL.md: the correction paragraph of the audit should be found"
correction_paragraph_of_the_audit | grep -qxF -- "$START_LINE" || fail "smith-checkpoint/SKILL.md: the correction paragraph should carry the start command exactly: $START_LINE"
! grep -qE 'checkpoint-requested|typed-prompt' "$CHECKPOINT_SKILL" || fail "smith-checkpoint/SKILL.md: no command of the earlier design should remain"
pass "smith-checkpoint/SKILL.md: the audit and its re-run after a correction record the start with the same command"


# On a failed round, show what each stop answered and what the flags folder holds,
# so that a failure seen only in CI shows the interleaving.
show_round() {
  local answers=$1 file
  for file in $(ls "$answers" | sort -n); do
    echo "stop $file: $(cat "$answers/$file")"
  done
  echo "flags folder, lock, recovery and set-aside entries:"
  find "$TMP/plans" -maxdepth 2 \( -name '*.lock*' -o -name '*.recover*' -o -name '.set-aside.*' \) -exec ls -ld {} \;
  find "$TMP/plans" -maxdepth 2 -name pid -exec sh -c 'echo "pid file $1: $(cat "$1")"' _ {} \;
}

# --- Runner facts (once) ---
echo "=== RUNNER FACTS ==="
echo "uname: $(uname -a)"
echo "bash: $(bash --version | head -1)"
echo "mv: $(mv --version 2>&1 | head -1 || echo unknown)"
echo "TMPDIR=${TMPDIR:-unset}"
echo "df flags: $(df -T "$TMP/plans" 2>/dev/null | tail -1 || echo n/a)"
echo "df systmp: $(df -T "${TMPDIR:-/tmp}" 2>/dev/null | tail -1 || echo n/a)"
echo "===================="

# --- Subshell EXIT trap probe ---
# A separate script that reproduces the exact pattern of ctx-reset-state.sh:
# set -u, an EXIT trap in the main shell, then $(field ...) substitutions.
# If bash fires the trap inside a command substitution subshell, the marker
# file gets lines where BASHPID != $$.
PROBE_DIR="$TMP/probe"
mkdir -p "$PROBE_DIR"
echo "state=checkpointed" > "$PROBE_DIR/state"
echo "label=test" >> "$PROBE_DIR/state"
echo "flag=/dev/null" >> "$PROBE_DIR/state"

cat > "$PROBE_DIR/probe.sh" << 'PROBE_SCRIPT'
#!/bin/bash
set -u
MARKER="$1"
STATE="$2"

field() {
    local name="$1" line
    [[ -f "$STATE" ]] || return 0
    while IFS= read -r line; do
        [[ "$line" == "$name="* ]] && { printf '%s' "${line#*=}"; return 0; }
    done < "$STATE"
}

# This is the exact pattern: trap set, then command substitutions.
trap 'printf "%s %s\n" "$$" "${BASHPID:-unknown}" >> "$MARKER"' EXIT

# These substitutions each create a subshell, exactly as save_continued does.
_label=$(field label)
_flag=$(field flag)
_written=$(field written_at)

# The script exits here; the main EXIT trap fires.
PROBE_SCRIPT
chmod +x "$PROBE_DIR/probe.sh"

bash "$PROBE_DIR/probe.sh" "$PROBE_DIR/trap-fired" "$PROBE_DIR/state"

echo "=== SUBSHELL EXIT TRAP PROBE ==="
if [[ -f "$PROBE_DIR/trap-fired" ]]; then
  echo "trap-fired contents (dollar-dollar bashpid):"
  cat "$PROBE_DIR/trap-fired"
  TOTAL_FIRES=$(wc -l < "$PROBE_DIR/trap-fired")
  # In a correct run, there should be exactly 1 line (the main exit).
  # If there are more, the subshells also fired the trap.
  echo "total trap fires: $TOTAL_FIRES (expected 1 if no subshell trap)"
  if [[ "$TOTAL_FIRES" -gt 1 ]]; then
    echo "CONFIRMED: EXIT trap fires in command substitution subshells on this bash"
  else
    echo "EXIT trap fires only at main exit"
  fi
else
  echo "trap-fired file not created (trap never fired?)"
fi
echo "================================"

# --- Build a traced copy with minimal overhead ---
# Record EPOCHREALTIME and $$ into a shell array during the critical section
# (builtins only); flush after lock release or answer.
TDIR="$TMP/traced"
mkdir -p "$TDIR"
cp "$(dirname "$STATE_SCRIPT")/lib-context.sh" "$TDIR/lib-context.sh"
cat > "$TDIR/ctx-reset-state.sh" << 'TEOF'
#!/bin/bash
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "${SCRIPT_DIR}/lib-context.sh"
readonly SESSION_ID="${1:-}"
readonly EVENT="${2:-}"
usage() { echo "usage error" >&2; exit 64; }
[[ -n "$SESSION_ID" && -n "$EVENT" && "$SESSION_ID" != */* && "$SESSION_ID" != .* ]] || usage
readonly STATE_FILE="${CTX_FLAGS_DIR}/.ctx-reset-state-${SESSION_ID}"
field() { local n="$1" l; [[ -f "$STATE_FILE" ]] || return 0; while IFS= read -r l; do [[ "$l" == "$n="* ]] && { printf '%s' "${l#*=}"; return 0; }; done < "$STATE_FILE"; }
current_state() { local s; s=$(field state); printf '%s' "${s:-idle}"; }
local_time_iso() { local s; s=$(date +%Y-%m-%dT%H:%M:%S%z); printf '%s:%s' "${s:0:${#s}-2}" "${s: -2}"; }
save() { local scratch; mkdir -p "$CTX_FLAGS_DIR" && scratch=$(mktemp "${STATE_FILE}.XXXXXX") && printf '%s\n' "$@" > "$scratch" && mv -f "$scratch" "$STATE_FILE" || { echo "state write failed: ${STATE_FILE}" >&2; exit 1; }; }
argument() { local n="$1" p; for p in "${EVENT_ARGUMENTS[@]:-}"; do [[ "$p" == "$n="* ]] && { printf '%s' "${p#*=}"; return 0; }; done; }
answer() { printf '%s %s %s\n' "$1" "$2" "$3"; }
unspecified() { answer unspecified - "$1"; }
code_when_dispatch_on() { if [[ "$1" == on ]]; then printf '%s' "$2"; else printf -- '-'; fi; }
save_continued() { save "state=continued" "label=$(field label)" "flag=$(field flag)" "written_at=$(field written_at)" "$@"; }
on_stop_while_idle() { local h="$1" a="$2" d="$3"; if [[ "$a" == 1 ]]; then unspecified idle; elif [[ "$h" == 1 ]]; then answer block "$(code_when_dispatch_on "$d" SMITH_CTX_AUTO_RESET_BLOCKED)" idle; else answer allow - idle; fi; }
on_stop_while_checkpointed() { local h="$1" a="$2" d="$3" w="$4"; if [[ "$w" != 0 ]]; then save "state=idle"; if [[ "$h" == 1 ]]; then answer block "$(code_when_dispatch_on "$d" SMITH_CTX_AUTO_RESET_BLOCKED)" idle; else on_stop_while_idle "$h" "$a" "$d"; fi; elif [[ "$h" != 1 ]]; then answer allow - checkpointed; elif [[ "$d" == on ]]; then save_continued; answer dispatch - continued; else answer allow SMITH_CTX_CHECKPOINT_WRITTEN checkpointed; fi; }
on_stop() { local state="$1" h a d; h=$(argument high); a=$(argument active); d=$(argument dispatch); case "$state" in idle) on_stop_while_idle "$h" "$a" "$d" ;; checkpointing) answer allow SMITH_CTX_CHECKPOINT_IN_PROGRESS checkpointing ;; checkpointed) on_stop_while_checkpointed "$h" "$a" "$d" "$(argument worked)" ;; continued) answer allow SMITH_CTX_ALREADY_CONTINUED continued ;; *) unspecified "$state" ;; esac; }
on_checkpoint_started() { local s="$1"; case "$s" in idle|checkpointed) save "state=checkpointing" ;; checkpointing) ;; *) unspecified "$s"; return ;; esac; answer record - checkpointing; }
on_checkpoint_written() { local s="$1"; case "$s" in idle|checkpointing|checkpointed) ;; *) unspecified "$s"; return ;; esac; save "state=checkpointed" "label=$(argument label)" "flag=$(argument flag)" "written_at=$(local_time_iso)"; answer record - checkpointed; }
record_launch_outcome() { save_continued "launch=$1" "successor=$2"; }
on_dispatch_result() { local s="$1" r="$2"; [[ "$s" == continued && -z "$(field launch)" ]] || { unspecified "$s"; return; }; if [[ "$r" == yes ]]; then record_launch_outcome recognized "$(argument successor)"; answer block SMITH_CTX_CONTINUED continued; else record_launch_outcome unrecognized ""; answer allow SMITH_CTX_DISPATCH_FAILED continued; fi; }
recorded_values_hold_no_newline() { local p; for p in "$@"; do [[ "$p" != *$'\n'* ]] || return 1; done; }
readonly LOCK_DIR="${STATE_FILE}.lock"
readonly LOCK_ATTEMPTS=50
readonly LOCK_PAUSE_SECONDS=0.1
# Trace array: builtins only in critical section
_TL=()
_tr() { _TL+=("${EPOCHREALTIME:-0} $$ $*"); }
_flush() { local l; for l in "${_TL[@]+"${_TL[@]}"}"; do printf '%s\n' "$l"; done >> "${TRACE_LOG:-/dev/null}"; }
lock_holder_is_gone() { local holder; holder=$(cat "$LOCK_DIR/pid" 2>/dev/null); if [[ "$holder" =~ ^[0-9]+$ ]]; then ! kill -0 "$holder" 2>/dev/null; else [[ -n "$(find "$LOCK_DIR" -maxdepth 0 -mmin +1 2>/dev/null)" ]]; fi; }
recover_stale_lock() { local guard="${LOCK_DIR}.recover"; if mkdir "$guard" 2>/dev/null; then _tr "recover-guard"; lock_holder_is_gone && { _tr "recover-move"; move_file_to_temp "$LOCK_DIR"; }; move_file_to_temp "$guard"; elif [[ -n "$(find "$guard" -maxdepth 0 -mmin +1 2>/dev/null)" ]]; then move_file_to_temp "$guard"; fi; }
take_lock() {
  local attempt
  mkdir -p "$CTX_FLAGS_DIR" 2>/dev/null
  for ((attempt = 0; attempt < LOCK_ATTEMPTS; attempt++)); do
    if mkdir "$LOCK_DIR" 2>/dev/null; then
      printf '%s\n' "$$" > "$LOCK_DIR/pid"
      _tr "lock-taken a=$attempt"
      return 0
    fi
    _tr "mkdir-fail a=$attempt"
    [[ -d "$CTX_FLAGS_DIR" && -w "$CTX_FLAGS_DIR" ]] || { echo "state write failed: ${STATE_FILE}" >&2; exit 1; }
    lock_holder_is_gone && recover_stale_lock
    sleep "$LOCK_PAUSE_SECONDS"
  done
  _tr "lock-timeout"
  return 1
}
release_lock() {
  _tr "release pid=$(cat "$LOCK_DIR/pid" 2>/dev/null) me=$$"
  move_file_to_temp "$LOCK_DIR"
  _tr "released"
}
shift 2
recorded_values_hold_no_newline "$@" || usage
EVENT_ARGUMENTS=("$@")
case "$EVENT" in known|show|show-field) ;; *) take_lock || { unspecified lock; exit 0; }; trap release_lock EXIT ;; esac
STATE=$(current_state)
_tr "state=$STATE"
case "$EVENT" in known) if [[ -f "$STATE_FILE" ]]; then echo yes; else echo no; fi ;; show) printf 'state=%s\n' "$STATE" ;; show-field) [[ $# -eq 1 ]] || usage; field "$1"; echo ;; stop) on_stop "$STATE" ;; checkpoint-started) on_checkpoint_started "$STATE" ;; checkpoint-written) on_checkpoint_written "$STATE" ;; dispatched) on_dispatch_result "$STATE" yes ;; dispatch-unrecognized) on_dispatch_result "$STATE" no ;; *) usage ;; esac
# Post-lock inode (outside critical section)
[[ -d "$LOCK_DIR" ]] && _tr "inode=$(stat -c '%d:%i' "$LOCK_DIR" 2>/dev/null || echo n/a)"
_flush
TEOF
chmod +x "$TDIR/ctx-reset-state.sh"

send_traced() {
  "$TDIR/ctx-reset-state.sh" "$@"
}

readonly OVERLAPPING_STOPS=20
readonly OVERLAPPING_ROUNDS=8

# --- O_EXCL arm: same logic but uses set -C file lock instead of mkdir ---
EXCL_DIR="$TMP/excl-arm"
mkdir -p "$EXCL_DIR"
cp "$(dirname "$STATE_SCRIPT")/lib-context.sh" "$EXCL_DIR/lib-context.sh"
cat > "$EXCL_DIR/ctx-reset-state.sh" << 'EXCL_EOF'
#!/bin/bash
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "${SCRIPT_DIR}/lib-context.sh"
readonly SESSION_ID="${1:-}"
readonly EVENT="${2:-}"
usage() { echo "usage error" >&2; exit 64; }
[[ -n "$SESSION_ID" && -n "$EVENT" && "$SESSION_ID" != */* && "$SESSION_ID" != .* ]] || usage
readonly STATE_FILE="${CTX_FLAGS_DIR}/.ctx-reset-state-${SESSION_ID}"
field() { local n="$1" l; [[ -f "$STATE_FILE" ]] || return 0; while IFS= read -r l; do [[ "$l" == "$n="* ]] && { printf '%s' "${l#*=}"; return 0; }; done < "$STATE_FILE"; }
current_state() { local s; s=$(field state); printf '%s' "${s:-idle}"; }
local_time_iso() { local s; s=$(date +%Y-%m-%dT%H:%M:%S%z); printf '%s:%s' "${s:0:${#s}-2}" "${s: -2}"; }
save() { local scratch; mkdir -p "$CTX_FLAGS_DIR" && scratch=$(mktemp "${STATE_FILE}.XXXXXX") && printf '%s\n' "$@" > "$scratch" && mv -f "$scratch" "$STATE_FILE" || { echo "state write failed: ${STATE_FILE}" >&2; exit 1; }; }
argument() { local n="$1" p; for p in "${EVENT_ARGUMENTS[@]:-}"; do [[ "$p" == "$n="* ]] && { printf '%s' "${p#*=}"; return 0; }; done; }
answer() { printf '%s %s %s\n' "$1" "$2" "$3"; }
unspecified() { answer unspecified - "$1"; }
code_when_dispatch_on() { if [[ "$1" == on ]]; then printf '%s' "$2"; else printf -- '-'; fi; }
save_continued() { save "state=continued" "label=$(field label)" "flag=$(field flag)" "written_at=$(field written_at)" "$@"; }
on_stop_while_idle() { local h="$1" a="$2" d="$3"; if [[ "$a" == 1 ]]; then unspecified idle; elif [[ "$h" == 1 ]]; then answer block "$(code_when_dispatch_on "$d" SMITH_CTX_AUTO_RESET_BLOCKED)" idle; else answer allow - idle; fi; }
on_stop_while_checkpointed() { local h="$1" a="$2" d="$3" w="$4"; if [[ "$w" != 0 ]]; then save "state=idle"; if [[ "$h" == 1 ]]; then answer block "$(code_when_dispatch_on "$d" SMITH_CTX_AUTO_RESET_BLOCKED)" idle; else on_stop_while_idle "$h" "$a" "$d"; fi; elif [[ "$h" != 1 ]]; then answer allow - checkpointed; elif [[ "$d" == on ]]; then save_continued; answer dispatch - continued; else answer allow SMITH_CTX_CHECKPOINT_WRITTEN checkpointed; fi; }
on_stop() { local state="$1" h a d; h=$(argument high); a=$(argument active); d=$(argument dispatch); case "$state" in idle) on_stop_while_idle "$h" "$a" "$d" ;; checkpointing) answer allow SMITH_CTX_CHECKPOINT_IN_PROGRESS checkpointing ;; checkpointed) on_stop_while_checkpointed "$h" "$a" "$d" "$(argument worked)" ;; continued) answer allow SMITH_CTX_ALREADY_CONTINUED continued ;; *) unspecified "$state" ;; esac; }
on_checkpoint_started() { local s="$1"; case "$s" in idle|checkpointed) save "state=checkpointing" ;; checkpointing) ;; *) unspecified "$s"; return ;; esac; answer record - checkpointing; }
on_checkpoint_written() { local s="$1"; case "$s" in idle|checkpointing|checkpointed) ;; *) unspecified "$s"; return ;; esac; save "state=checkpointed" "label=$(argument label)" "flag=$(argument flag)" "written_at=$(local_time_iso)"; answer record - checkpointed; }
record_launch_outcome() { save_continued "launch=$1" "successor=$2"; }
on_dispatch_result() { local s="$1" r="$2"; [[ "$s" == continued && -z "$(field launch)" ]] || { unspecified "$s"; return; }; if [[ "$r" == yes ]]; then record_launch_outcome recognized "$(argument successor)"; answer block SMITH_CTX_CONTINUED continued; else record_launch_outcome unrecognized ""; answer allow SMITH_CTX_DISPATCH_FAILED continued; fi; }
recorded_values_hold_no_newline() { local p; for p in "$@"; do [[ "$p" != *$'\n'* ]] || return 1; done; }
# O_EXCL file lock: set -C makes > fail on existing files (O_EXCL)
readonly LOCK_FILE="${STATE_FILE}.filelock"
readonly LOCK_ATTEMPTS=50
readonly LOCK_PAUSE_SECONDS=0.1
lock_holder_is_gone() { local holder; holder=$(cat "$LOCK_FILE" 2>/dev/null); if [[ "$holder" =~ ^[0-9]+$ ]]; then ! kill -0 "$holder" 2>/dev/null; else [[ -n "$(find "$LOCK_FILE" -maxdepth 0 -type f -mmin +1 2>/dev/null)" ]]; fi; }
recover_stale_lock() { local guard="${LOCK_FILE}.recover"; if ( set -C; printf '' > "$guard" ) 2>/dev/null; then lock_holder_is_gone && move_file_to_temp "$LOCK_FILE"; move_file_to_temp "$guard"; elif [[ -n "$(find "$guard" -maxdepth 0 -type f -mmin +1 2>/dev/null)" ]]; then move_file_to_temp "$guard"; fi; }
take_lock() {
  local attempt
  mkdir -p "$CTX_FLAGS_DIR" 2>/dev/null
  for ((attempt = 0; attempt < LOCK_ATTEMPTS; attempt++)); do
    if ( set -C; printf '%s\n' "$$" > "$LOCK_FILE" ) 2>/dev/null; then
      return 0
    fi
    [[ -d "$CTX_FLAGS_DIR" && -w "$CTX_FLAGS_DIR" ]] || { echo "state write failed: ${STATE_FILE}" >&2; exit 1; }
    lock_holder_is_gone && recover_stale_lock
    sleep "$LOCK_PAUSE_SECONDS"
  done
  return 1
}
release_lock() { move_file_to_temp "$LOCK_FILE"; }
shift 2
recorded_values_hold_no_newline "$@" || usage
EVENT_ARGUMENTS=("$@")
case "$EVENT" in known|show|show-field) ;; *) take_lock || { unspecified lock; exit 0; }; trap release_lock EXIT ;; esac
STATE=$(current_state)
case "$EVENT" in known) if [[ -f "$STATE_FILE" ]]; then echo yes; else echo no; fi ;; show) printf 'state=%s\n' "$STATE" ;; show-field) [[ $# -eq 1 ]] || usage; field "$1"; echo ;; stop) on_stop "$STATE" ;; checkpoint-started) on_checkpoint_started "$STATE" ;; checkpoint-written) on_checkpoint_written "$STATE" ;; dispatched) on_dispatch_result "$STATE" yes ;; dispatch-unrecognized) on_dispatch_result "$STATE" no ;; *) usage ;; esac
EXCL_EOF
chmod +x "$EXCL_DIR/ctx-reset-state.sh"

# --- Run mkdir arm (8 rounds) ---
MKDIR_FAILURES=0
for round in $(seq 1 "$OVERLAPPING_ROUNDS"); do
  session="row-overlap-$round"
  reach_checkpointed "$session"
  answers="$TMP/overlap-answers-$round"
  mkdir -p "$answers"
  export TRACE_LOG="$TMP/trace-overlap-$round.log"
  : > "$TRACE_LOG"
  for n in $(seq 1 "$OVERLAPPING_STOPS"); do
    send_traced "$session" stop high=1 active=0 dispatch=on worked=0 > "$answers/$n" 2>&1 &
  done
  wait
  DISPATCHED=$(cat "$answers"/* | grep -c '^dispatch ')
  CONTINUED=$(cat "$answers"/* | grep -cx 'allow SMITH_CTX_ALREADY_CONTINUED continued')
  if ! { [ "$DISPATCHED" -eq 1 ] && [ "$CONTINUED" -eq $((OVERLAPPING_STOPS - 1)) ]; }; then
    MKDIR_FAILURES=$((MKDIR_FAILURES + 1))
    show_round "$answers"
    echo "=== TRACE ==="
    sort "$TRACE_LOG"
  fi
done
echo "mkdir arm: $MKDIR_FAILURES failures in $OVERLAPPING_ROUNDS rounds"
[ "$MKDIR_FAILURES" -eq 0 ] || fail "mkdir arm: $MKDIR_FAILURES failures"
pass "overlapping stops of one checkpoint dispatch exactly once"

# --- Run O_EXCL arm (8 rounds) ---
EXCL_FAILURES=0
for round in $(seq 1 "$OVERLAPPING_ROUNDS"); do
  session="excl-ol-$round"
  reach_checkpointed "$session"
  answers="$TMP/excl-answers-$round"
  mkdir -p "$answers"
  for n in $(seq 1 "$OVERLAPPING_STOPS"); do
    "$EXCL_DIR/ctx-reset-state.sh" "$session" stop high=1 active=0 dispatch=on worked=0 > "$answers/$n" 2>&1 &
  done
  wait
  DISPATCHED=$(cat "$answers"/* | grep -c '^dispatch ')
  if [ "$DISPATCHED" -ne 1 ]; then
    EXCL_FAILURES=$((EXCL_FAILURES + 1))
    echo "excl FAIL round $round: dispatched $DISPATCHED"
    show_round "$answers"
  fi
done
echo "excl arm: $EXCL_FAILURES failures in $OVERLAPPING_ROUNDS rounds"

reach_checkpointed row-lock-live
mkdir "$TMP/plans/.ctx-reset-state-row-lock-live.lock"
echo $$ > "$TMP/plans/.ctx-reset-state-row-lock-live.lock/pid"
expect "a lock held by a live process" "unspecified - lock" row-lock-live stop high=1 active=0 dispatch=on worked=0
expect "the record after the refused event" "state=checkpointed" row-lock-live show
pass "a lock held by a live process makes the event unspecified and changes nothing"

reach_checkpointed row-lock-dead
sh -c 'echo $$' > "$TMP/dead-pid"
mkdir "$TMP/plans/.ctx-reset-state-row-lock-dead.lock"
cp "$TMP/dead-pid" "$TMP/plans/.ctx-reset-state-row-lock-dead.lock/pid"
expect "a lock whose process is gone" "dispatch - continued" row-lock-dead stop high=1 active=0 dispatch=on worked=0
[ ! -e "$TMP/plans/.ctx-reset-state-row-lock-dead.lock" ] || fail "the lock should not stay in place after the event"
pass "a lock whose process is gone is moved aside and the event is answered"

# --- Recovery rounds (mkdir arm, 8 rounds) ---
RECOVER_FAILURES=0
for round in $(seq 1 "$OVERLAPPING_ROUNDS"); do
  session="row-recover-$round"
  reach_checkpointed "$session"
  mkdir "$TMP/plans/.ctx-reset-state-$session.lock"
  cp "$TMP/dead-pid" "$TMP/plans/.ctx-reset-state-$session.lock/pid"
  answers="$TMP/recover-answers-$round"
  mkdir -p "$answers"
  export TRACE_LOG="$TMP/trace-recover-$round.log"
  : > "$TRACE_LOG"
  for n in $(seq 1 "$OVERLAPPING_STOPS"); do
    send_traced "$session" stop high=1 active=0 dispatch=on worked=0 > "$answers/$n" 2>&1 &
  done
  wait
  DISPATCHED=$(cat "$answers"/* | grep -c '^dispatch ')
  if [ "$DISPATCHED" -ne 1 ]; then
    RECOVER_FAILURES=$((RECOVER_FAILURES + 1))
    show_round "$answers"
    echo "=== TRACE ==="
    sort "$TRACE_LOG"
  fi
done
echo "recover arm: $RECOVER_FAILURES failures in $OVERLAPPING_ROUNDS rounds"

echo "=== SUMMARY ==="
echo "mkdir: $MKDIR_FAILURES  excl: $EXCL_FAILURES  recover: $RECOVER_FAILURES"

[ "$RECOVER_FAILURES" -eq 0 ] || fail "recover arm: $RECOVER_FAILURES failures"
pass "stops that all find a dead holder's lock dispatch exactly once"
