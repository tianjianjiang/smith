#!/bin/bash
# Two sections, each in its own subshell: the state key of a process and a
# directory, then the label of a plan and of a directory.
(
HERE="$(cd "$(dirname "$0")" && pwd)"
SCRIPTS="$HERE/../../../smith-ctx-claude/scripts"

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
) || exit 1

(
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/../../../smith-ctx-claude/scripts/lib-context.sh"

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: lib-context - $1"; }

TMP=$(mktemp -d)

printf '# Fix smith-checkpoint Basic-Memory NOTE_ALREADY_EXISTS — Plan\n\nbody\n' > "$TMP/groovy-greeting-pearl.md"
got=$(checkpoint_label_from_plan "$TMP/groovy-greeting-pearl.md")
[ "$got" = "fix_smith_checkpoint_basic_memory_note_already_exists" ] || fail "H1 title should drive the label, got: $got"
pass "label from H1 title"

printf 'no heading here\n- [ ] todo\n' > "$TMP/quiet-river-stone.md"
got=$(checkpoint_label_from_plan "$TMP/quiet-river-stone.md")
[ "$got" = "quiet_river_stone" ] || fail "missing H1 should fall back to filename, got: $got"
pass "fallback to filename"

printf '# Smith Skills Consolidated Plan\n' > "$TMP/smith-consolidated-plan.md"
got=$(checkpoint_label_from_plan "$TMP/smith-consolidated-plan.md")
[ "$got" = "smith_skills_consolidated_plan" ] || fail "trailing word Plan without dash must stay, got: $got"
pass "plain title kept"

printf '# %s\n' "$(printf 'word %.0s' $(seq 1 30))" > "$TMP/long.md"
got=$(checkpoint_label_from_plan "$TMP/long.md")
[ "${#got}" -le 60 ] || fail "label longer than 60 chars: $got"
case "$got" in *_) fail "label must not end with underscore: $got" ;; esac
pass "capped at 60 chars"

printf '# 修正檢查點標題 — Plan\n' > "$TMP/mandarin-title-plan.md"
got=$(checkpoint_label_from_plan "$TMP/mandarin-title-plan.md")
[ "$got" = "mandarin_title_plan" ] || fail "non-ASCII-only H1 must fall back to the filename, got: '$got'"
pass "non-ASCII title falls back to filename"

printf '# Fix labels - Plan\n' > "$TMP/ascii-dash.md"
got=$(checkpoint_label_from_plan "$TMP/ascii-dash.md")
[ "$got" = "fix_labels" ] || fail "ASCII dash Plan suffix must be stripped, got: $got"
pass "ascii dash suffix stripped"

printf '# 修正檢查點標題\n' > "$TMP/計畫.md"
got=$(checkpoint_label_from_plan "$TMP/計畫.md")
[ "$got" = "plan_checkpoint" ] || fail "non-ASCII H1 and filename must yield the literal fallback, got: '$got'"
pass "non-ASCII title and filename fall back to plan_checkpoint"

printf '# Fix labels – Plan\n' > "$TMP/en-dash.md"
got=$(checkpoint_label_from_plan "$TMP/en-dash.md")
[ "$got" = "fix_labels" ] || fail "en dash Plan suffix must be stripped, got: $got"
pass "en dash suffix stripped"

got=$(checkpoint_label_from_cwd "/Users/x/Projects/My Repo")
[ "$got" = "my_repo_checkpoint" ] || fail "cwd label regressed, got: $got"
pass "cwd label unchanged"

got=$(checkpoint_label_from_cwd "/Users/x/專案")
[ "$got" = "session_checkpoint" ] || fail "non-ASCII cwd must not yield a bare _checkpoint, got: '$got'"
pass "non-ASCII cwd falls back to session_checkpoint"
) || exit 1

(
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/../../../smith-ctx-claude/scripts/lib-context.sh"

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: lib-context - $1"; }

TMP=$(mktemp -d) && [ -d "$TMP" ] || fail "mktemp could not create a fixture folder"
mkdir "$TMP/bin"
printf '#!/bin/sh\nexit 1\n' > "$TMP/bin/md5"
chmod +x "$TMP/bin/md5"
LONG_DIR=$(head -c 1000000 /dev/zero | tr '\0' 'x')

key=$(trap '' PIPE; PATH="$TMP/bin:$PATH"; session_key 111 "/$LONG_DIR" 2> "$TMP/stderr")
[ -s "$TMP/stderr" ] && fail "a hash command that stops reading must leave no write error, got: $(head -c 200 "$TMP/stderr")"
[ -n "$key" ] || fail "the next hash command must still give a key when the first one fails"
fallback=$(PATH="$TMP/bin:$PATH"; session_key 111 "/$LONG_DIR" 2>/dev/null)
[ "$key" = "$fallback" ] || fail "the key must not depend on whether SIGPIPE is ignored"
pass "session-key-silent-when-hash-command-fails"
) || exit 1

echo "PASS: lib-context"
