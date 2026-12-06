#!/bin/bash
HERE="$(cd "$(dirname "$0")" && pwd)"
SCRIPTS="$HERE/.."

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: lib-context - $1"; }

TMP=$(mktemp -d)
mkdir -p "$TMP/plans" "$TMP/work"
export CLAUDE_CONFIG_DIR="$TMP"
export CLAUDE_JOB_DIR="$TMP"
export CTX_AUTO_RESET_DISPATCH=0
unset CTX_CONTEXT_CRITICAL_PCT
source "$SCRIPTS/lib-plan.sh"

CWD="$TMP/work"
PLAN="$TMP/plan.md"
printf '# Plan\n\n- [ ] first open\n- [ ] second open\n' > "$PLAN"
printf '# Done\n\n- [x] only done\n' > "$TMP/done.md"

state_file_for() { echo "$TMP/plans/.plan-state-$(plan_state_key "$CWD" "$1")"; }
record_plan() { save_state_file "$(state_file_for "$1")" "$2" "$TMP/transcript.jsonl" "$3" "$(scope_key "$CWD")"; }
tokens=$((200000 * 65 / 100))
printf '%s\n' "{\"type\":\"assistant\",\"message\":{\"role\":\"assistant\",\"model\":\"claude-sonnet-4-20250514\",\"usage\":{\"input_tokens\":$tokens,\"output_tokens\":0}}}" > "$TMP/transcript.jsonl"
hook_input() { printf '{"cwd":"%s","session_id":"%s","transcript_path":"%s"}' "$CWD" "$1" "$TMP/transcript.jsonl"; }
run_hook() { hook_input "$3" | _SMITH_PPID="$2" bash "$SCRIPTS/$1"; }

[ "$(plan_state_key "$CWD" 111)" != "$(plan_state_key "$CWD" 222)" ] || fail "two processes in one directory share a key"
[ "$(plan_state_key "$CWD" 111)" = "$(plan_state_key "$CWD" 111)" ] || fail "one process and one directory give two keys"
pass "state-key-per-session"

record_plan 111 s1 "$PLAN"
OUT=$(run_hook on-session-clear.sh 222 s9)
printf '%s' "$OUT" | grep -qF 'plan: `plan.md`' && fail "on-session-clear handed process 111's plan to process 222: $OUT"
[ ! -e "$(state_file_for 222)" ] || fail "a new process was given a state file it never wrote"
pass "new-process-finds-no-record"
OUT=$(run_hook enforce-clear.sh 222 s9)
printf '%s' "$OUT" | grep -q 'pending' && fail "enforce-clear counted process 111's items against process 222: $OUT"
pass "no-handover"

OUT=$(run_hook on-session-clear.sh 111 s2)
printf '%s' "$OUT" | grep -qF 'plan: `plan.md`' || fail "on-session-clear lost the plan of its own process across /clear: $OUT"
pass "survives-clear"

record_plan 111 s1 "$TMP/done.md"
record_plan 222 s2 "$PLAN"
OUT=$(run_hook enforce-clear.sh 111 s1)
[ "$(printf '%s' "$OUT" | jq -r .decision)" = block ] || fail "enforce-clear did not block process 111: $OUT"
[ "$(sed -n 5p "$(state_file_for 222)")" = "$PLAN" ] || fail "process 111 overwrote process 222's record: $(cat "$(state_file_for 222)")"
pass "own-record-only"
