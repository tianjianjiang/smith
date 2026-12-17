#!/bin/bash
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../../../tools/test/helpers/scratch.sh"
FIXTURE="$HERE/../../../../../evals/smith-ctx-claude/references/auto-context-reset/dispatch-background-session-on-stop.sh"
TMPD="$(scratch_folder)"
fail() { printf 'FAIL: %s\n' "$1"; exit 1; }
[ -f "$FIXTURE" ] || fail "the script under test does not exist: $FIXTURE"

# A stand-in claude that lives in this test's own folder and is put on PATH for the
# fixture's process only: it records its arguments, one per line, and prints one line.
mkdir "$TMPD/bin"
cat > "$TMPD/bin/claude" <<EOF2
#!/bin/sh
printf '%s\n' "\$@" >> "$TMPD/claude.args"
echo STUB-CLAUDE-OUTPUT
EOF2
chmod +x "$TMPD/bin/claude" || fail "cannot make the claude stand-in executable"
printf 'resume the checkpoint now' > "$TMPD/prompt.txt"
ARM="$TMPD/arm"
run_fixture() { env -u CLAUDE_JOB_DIR -u SMITH_PROBE_PASSED_VARIABLE "$@" PATH="$TMPD/bin:$PATH" sh "$FIXTURE" "$ARM" some-model "$TMPD/readable" "$TMPD/prompt.txt"; }

# Not armed: no argument, or an arm file that does not exist, starts nothing.
env PATH="$TMPD/bin:$PATH" sh "$FIXTURE" || fail "no arguments: exit status must be 0"
run_fixture || fail "arm file missing: exit status must be 0"
[ ! -e "$TMPD/claude.args" ] || fail "not armed: claude must not be called"

# Armed: one background session, the arm file consumed, the outcome recorded.
: > "$ARM"
run_fixture || fail "armed: exit status must be 0"
[ ! -e "$ARM" ] || fail "armed: the arm file must be moved away, or every later stop would start a session again"
expected=$(printf '%s\n' --bg --model some-model --add-dir "$TMPD/readable" -- "resume the checkpoint now")
[ "$(cat "$TMPD/claude.args")" = "$expected" ] || fail "armed: claude must get the background flag, model, folder and prompt, got: $(cat "$TMPD/claude.args")"
grep -qx 'probe_variable=absent' "$ARM.sent" || fail "armed: the sent file must record that the probe variable was absent"
grep -qx 'job=' "$ARM.sent" || fail "armed: the sent file must record that no job variable was set"
grep -qx 'STUB-CLAUDE-OUTPUT' "$ARM.sent" || fail "armed: the output of claude must be in the sent file"

# Fires once: the same stop hook running again finds no arm file.
before=$(wc -l < "$TMPD/claude.args")
run_fixture || fail "second stop: exit status must be 0"
[ "$(wc -l < "$TMPD/claude.args")" = "$before" ] || fail "second stop: claude must not be called again"

# The variables it reports are the ones it was started with.
: > "$ARM"
run_fixture SMITH_PROBE_PASSED_VARIABLE=given CLAUDE_JOB_DIR="$TMPD/job" || fail "variables: exit status must be 0"
grep -qx 'probe_variable=given' "$ARM.sent" || fail "variables: the probe variable value must be recorded"
grep -qx 'job=set' "$ARM.sent" || fail "variables: a set job variable must be recorded as set"

echo "PASS: dispatch-background-session-on-stop"
