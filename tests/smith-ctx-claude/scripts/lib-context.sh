#!/bin/bash
# Each section runs in its own subshell: the state key of a process and a
# directory, the label of a plan and of a directory, the hash fallback, the
# move of a file to a temporary folder, and the sweeps of inject-plan.sh.
(
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
SCRIPTS="$HERE/../../../smith-ctx-claude/scripts"

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: lib-context - $1"; }

TMP=$(scratch_folder)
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
. "$HERE/../../../tools/test/helpers/scratch.sh"
source "$HERE/../../../smith-ctx-claude/scripts/lib-context.sh"

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: lib-context - $1"; }

TMP=$(scratch_folder)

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
. "$HERE/../../../tools/test/helpers/scratch.sh"
source "$HERE/../../../smith-ctx-claude/scripts/lib-context.sh"

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: lib-context - $1"; }

TMP=$(scratch_folder) && [ -d "$TMP" ] || fail "mktemp could not create a fixture folder"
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


(
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
LIB="$HERE/../../../smith-ctx-claude/scripts/lib-context.sh"
HOOKS=("$HERE/../../../smith-ctx-claude/scripts/inject-plan.sh" "$HERE/../../../smith-ctx-claude/scripts/enforce-clear.sh" "$HERE/../../../smith-ctx-claude/scripts/on-session-clear.sh")
TMPD="$(scratch_folder)"
fail() { printf 'FAIL: %s\n' "$1"; exit 1; }
[ -f "$LIB" ] || fail "the library under test does not exist: $LIB"
for hook in "${HOOKS[@]}"; do [ -f "$hook" ] || fail "a hook that calls the library does not exist: $hook"; done
export CLAUDE_CONFIG_DIR="$TMPD/config"
source "$LIB"

mkdir "$TMPD/fakebin" "$TMPD/brokenbin" "$TMPD/aside"
cat > "$TMPD/fakebin/mktemp" <<EOF
#!/bin/sh
expected_template="\${TMPDIR:-/tmp}"
[ "\$#" = 2 ] && [ "\$1" = "-d" ] && [ "\$2" = "\${expected_template%/}/tmp.XXXXXXXX" ] || { echo "unexpected mktemp arguments: \$*" >&2; exit 2; }
folder="$TMPD/aside/\$(ls "$TMPD/aside" | wc -l | tr -d ' ')"
mkdir "\$folder" && echo "\$folder"
EOF
printf '#!/bin/sh\nexit 1\n' > "$TMPD/brokenbin/mktemp"
chmod +x "$TMPD/fakebin/mktemp" "$TMPD/brokenbin/mktemp"
with_fake_mktemp() { PATH="$TMPD/fakebin:$PATH" "$@"; }
with_broken_mktemp() { PATH="$TMPD/brokenbin:$PATH" "$@"; }
aside_copies() { find "$TMPD/aside" -name "$1" | wc -l | tr -d ' '; }
expired() { touch -h -t 202601010000 "$@"; }

mkdir "$TMPD/plain"
printf 'kept\n' > "$TMPD/plain/flag"
with_fake_mktemp move_file_to_temp "$TMPD/plain/flag" || fail "a plain file: move_file_to_temp must succeed"
[ ! -e "$TMPD/plain/flag" ] || fail "a plain file: it must be gone from its place"
[ "$(cat "$(find "$TMPD/aside" -name flag)")" = kept ] || fail "a plain file: it must sit, unchanged, in a folder mktemp -d made"

out=$(with_fake_mktemp move_file_to_temp "$TMPD/plain/absent" 2>&1) || fail "an absent file: move_file_to_temp must succeed like rm -f, got: $out"
[ -z "$out" ] || fail "an absent file: move_file_to_temp must print nothing, got: $out"

ln -s "$TMPD/nowhere" "$TMPD/plain/dangling"
with_fake_mktemp move_file_to_temp "$TMPD/plain/dangling" || fail "a dangling link: move_file_to_temp must succeed"
[ ! -L "$TMPD/plain/dangling" ] && [ "$(aside_copies dangling)" = 1 ] || fail "a dangling link: the link itself must be moved"

mkdir "$TMPD/stuck"
printf 'still here\n' > "$TMPD/stuck/flag"
out=$(with_broken_mktemp move_file_to_temp "$TMPD/stuck/flag" 2>&1) || fail "mktemp -d fails: move_file_to_temp must still succeed, got: $out"
[ -z "$out" ] || fail "mktemp -d fails: move_file_to_temp must print nothing, got: $out"
[ ! -e "$TMPD/stuck/flag" ] || fail "mktemp -d fails: the file must no longer answer to its name, or a one-shot flag is consumed again"
[ "$(cat "$TMPD/stuck"/.set-aside.flag.*)" = "still here" ] || fail "mktemp -d fails: the file must be kept, unchanged, under a set-aside name beside its old place"

mkdir -p "$TMPD/sweep/inner" "$TMPD/sweep/.model-folder"
printf 'first\n' > "$TMPD/sweep/.model-same"
printf 'second\n' > "$TMPD/sweep/inner/.model-same"
: > "$TMPD/sweep/.model-fresh"
: > "$TMPD/sweep/unrelated"
: > "$TMPD/sweep/.model-folder/inside"
expired "$TMPD/sweep/.model-same" "$TMPD/sweep/inner/.model-same" "$TMPD/sweep/unrelated" "$TMPD/sweep/.model-folder"
with_fake_mktemp move_matching_to_temp "$TMPD/sweep" -name ".model-*" -mmin +1440 || fail "a sweep: move_matching_to_temp must succeed"
[ ! -e "$TMPD/sweep/.model-same" ] && [ ! -e "$TMPD/sweep/inner/.model-same" ] || fail "a sweep: every expired match must be gone from its place"
[ "$(aside_copies .model-same)" = 2 ] || fail "a sweep: two matches with one name must both be kept, got $(aside_copies .model-same)"
[ "$(find "$TMPD/aside" -name .model-same -exec cat {} + | sort | tr '\n' ' ')" = "first second " ] || fail "a sweep: neither same-named match may overwrite the other"
[ -e "$TMPD/sweep/.model-fresh" ] || fail "a sweep: a match younger than the limit must stay"
[ -e "$TMPD/sweep/unrelated" ] || fail "a sweep: an expired file with another name must stay"
[ -e "$TMPD/sweep/.model-folder/inside" ] || fail "a sweep: a matching folder must stay with its content"

out=$(with_fake_mktemp move_matching_to_temp "$TMPD/sweep" -name ".never-*" -mmin +1 2>&1) || fail "a sweep with no match: move_matching_to_temp must succeed, got: $out"
[ -z "$out" ] || fail "a sweep with no match: move_matching_to_temp must print nothing, got: $out"

mkdir "$TMPD/failmv"
printf '#!/bin/sh\nexit 1\n' > "$TMPD/failmv/mv"
chmod +x "$TMPD/failmv/mv"
mkdir "$TMPD/locked"
printf 'must stay\n' > "$TMPD/locked/flag"
SET_ASIDE_COUNT=0
out=$(PATH="$TMPD/failmv:$TMPD/brokenbin:$PATH" move_file_to_temp "$TMPD/locked/flag" 2>&1); status=$?
[ "$status" != 0 ] || fail "both moves fail: move_file_to_temp must return non-zero, or a caller reports a flag consumed that is still there"
[ "$(cat "$TMPD/locked/flag")" = "must stay" ] || fail "both moves fail: the file must stay in place, unchanged"

mkdir "$TMPD/names"
printf 'one\n' > "$TMPD/names/a file with spaces"
printf 'two\n' > "$TMPD/names/$(printf 'a\nb')"
printf 'three\n' > "$TMPD/names/-dash"
with_fake_mktemp move_file_to_temp "$TMPD/names/a file with spaces" || fail "a name with spaces: move_file_to_temp must succeed"
with_fake_mktemp move_file_to_temp "$TMPD/names/$(printf 'a\nb')" || fail "a name with a newline: move_file_to_temp must succeed"
[ -z "$(ls "$TMPD/names" | grep -v '^-dash$')" ] || fail "names with spaces and a newline: both must be gone from their place"
[ "$(find "$TMPD/aside" -type f -name 'a file with spaces' | wc -l | tr -d ' ')" = 1 ] || fail "a name with spaces: the file must sit in a folder mktemp -d made"
[ "$(find "$TMPD/aside" -type f -name 'a*b' -exec cat {} +)" = two ] || fail "a name with a newline: the file must sit, unchanged, in a folder mktemp -d made"
with_broken_mktemp move_file_to_temp "$TMPD/names/-dash" || fail "a name with a dash, set-aside route: move_file_to_temp must succeed"
[ "$(cat "$TMPD/names"/.set-aside.-dash.*)" = three ] || fail "a name with a dash, set-aside route: the file must be kept beside its old place"

mkdir "$TMPD/links"
printf 'target\n' > "$TMPD/links/target"
ln -s "$TMPD/links/target" "$TMPD/links/.model-link"
printf 'line1\n' > "$TMPD/links/.model-$(printf 'x\ny')"
expired "$TMPD/links/.model-link" "$TMPD/links/.model-$(printf 'x\ny')"
with_fake_mktemp move_matching_to_temp "$TMPD/links" -name ".model-*" -mmin +1440 || fail "an expired link and a newline name in a sweep: move_matching_to_temp must succeed"
[ ! -L "$TMPD/links/.model-link" ] && [ "$(aside_copies .model-link)" = 1 ] || fail "an expired link in a sweep: the link itself must be moved"
[ "$(cat "$TMPD/links/target")" = target ] || fail "an expired link in a sweep: what it points to must stay"
[ "$(find "$TMPD/links" -name '.model-*' | wc -l | tr -d ' ')" = 0 ] || fail "a newline name in a sweep: it must be moved"

mkdir "$TMPD/counted"
: > "$TMPD/counted/a"
: > "$TMPD/counted/b"
SET_ASIDE_COUNT=0
with_fake_mktemp move_file_to_temp "$TMPD/counted/a"
[ "$SET_ASIDE_COUNT" = 0 ] || fail "a move to a temp folder: SET_ASIDE_COUNT must stay 0, got $SET_ASIDE_COUNT"
with_broken_mktemp move_file_to_temp "$TMPD/counted/b"
[ "$SET_ASIDE_COUNT" = 1 ] || fail "a move to a set-aside name: SET_ASIDE_COUNT must become 1, got $SET_ASIDE_COUNT"

mkdir "$TMPD/inherited"
cp "$LIB" "$TMPD/inherited/lib-context.sh"
printf '\nmarker_from_inherited_library() { :; }\n' >> "$TMPD/inherited/lib-context.sh"
plan_lib="$HERE/../../../smith-ctx-claude/scripts/lib-plan.sh"
out=$(SMITH_CTX_LIB="$TMPD/inherited/lib-context.sh" bash -c 'source "$1" && type -t marker_from_inherited_library && type -t move_file_to_temp' _ "$plan_lib" 2>&1) || fail "an inherited library path: lib-plan.sh must load, got: $out"
[ "$out" = "$(printf 'function\nfunction')" ] || fail "an inherited library path: the functions must come from that file, got: $out"
out=$(SMITH_CTX_LIB="$TMPD/inherited/absent.sh" bash -c 'source "$1"' _ "$plan_lib" 2>&1); status=$?
[ "$status" = 1 ] && case "$out" in *"lib-context.sh not found at $TMPD/inherited/absent.sh"*) true ;; *) false ;; esac || fail "an inherited library path that does not exist: lib-plan.sh must stop with status 1 and name the path, got $status: $out"

ERASING='(^|[^a-zA-Z_])(rm|rmdir|unlink)([^a-zA-Z_]|$)|-delete([^a-zA-Z_-]|$)'
grep -nE -e "$ERASING" "$LIB" && fail "lib-context.sh must not erase anything"
for hook in "${HOOKS[@]}"; do grep -nE -e "$ERASING" "$hook" && fail "$hook must not erase anything"; done

echo "PASS: move-to-temp"
) || exit 1

(
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
HOOK="$HERE/../../../smith-ctx-claude/scripts/inject-plan.sh"
TMPD="$(scratch_folder)"
fail() { printf 'FAIL: %s\n' "$1"; exit 1; }
[ -f "$HOOK" ] || fail "the hook under test does not exist: $HOOK"
command -v jq >/dev/null || fail "jq is required"
export CLAUDE_CONFIG_DIR="$TMPD/config"
PLANS="$CLAUDE_CONFIG_DIR/plans"
unset CLAUDE_PID _SMITH_PPID
mkdir -p "$TMPD/work" "$TMPD/brokenbin" "$PLANS"
printf '#!/bin/sh\n[ "$1" = "-d" ] && exit 1\nexec %s "$@"\n' "$(command -v mktemp)" > "$TMPD/brokenbin/mktemp"
chmod +x "$TMPD/brokenbin/mktemp"

EXPIRED_NAMES=(
  ".pending-reload-sweep-old"
  ".plan-state-sweep-old"
  ".pending-reload-sweep-old.exit-marker"
  ".model-sweep-old"
  ".session-restart-sweep-old"
  ".sr-tmp.sweepold"
)
# Age of each expired file in minutes: older than its sweep's limit.
EXPIRED_AGES=(120 1500 10 1500 120 120)
FRESH_NAMES=(".plan-state-sweep-fresh" ".model-sweep-fresh" ".session-restart-sweep-fresh" ".sr-tmp.sweepfresh")

stamp() { touch -t "$(date -v-"$2"M +%Y%m%d%H%M 2>/dev/null || date -d "$2 minutes ago" +%Y%m%d%H%M)" "$1"; }
seed() {
  local i
  for i in "${!EXPIRED_NAMES[@]}"; do
    printf 'x\n' > "$PLANS/${EXPIRED_NAMES[$i]}"
    stamp "$PLANS/${EXPIRED_NAMES[$i]}" "${EXPIRED_AGES[$i]}"
  done
  for i in "${FRESH_NAMES[@]}"; do printf 'x\n' > "$PLANS/$i"; done
}
run_hook() { printf '{"prompt":"hello","cwd":"%s","session_id":"s1"}' "$TMPD/work" | env "$@" bash "$HOOK"; }
present() { [ -e "$PLANS/$1" ] || [ -L "$PLANS/$1" ]; }

seed
out=$(run_hook 2>&1) || fail "temp folder works: the hook must succeed, got: $out"
for name in "${EXPIRED_NAMES[@]}"; do
  present "$name" && fail "temp folder works: $name is past its limit and must be gone from the plans folder"
done
for name in "${FRESH_NAMES[@]}"; do
  present "$name" || fail "temp folder works: $name is within its limit and must stay"
done
[ -z "$(find "$PLANS" -name '.set-aside.*')" ] || fail "temp folder works: nothing may be renamed to a .set-aside.* name"

seed
out=$(run_hook PATH="$TMPD/brokenbin:$PATH" 2>&1) || fail "mktemp -d fails: the hook must still succeed, got: $out"
for name in "${EXPIRED_NAMES[@]}"; do
  present "$name" && fail "mktemp -d fails: $name must no longer answer to its name"
  [ "$(find "$PLANS" -name ".set-aside.${name}.*" | wc -l | tr -d ' ')" -ge 1 ] || fail "mktemp -d fails: $name must be kept under a .set-aside.* name"
done
for name in "${FRESH_NAMES[@]}"; do
  present "$name" || fail "mktemp -d fails: $name is within its limit and must stay"
done

echo "PASS: inject-plan-sweeps"
) || exit 1

echo "PASS: lib-context"
