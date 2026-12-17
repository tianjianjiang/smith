#!/bin/bash
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../../../tools/test/helpers/scratch.sh"
FIXTURE="$HERE/../../../../../evals/smith-ctx-claude/references/auto-context-reset/orca-stop-hook-clear.sh"
TMPD="$(scratch_folder)"
fail() { printf 'FAIL: %s\n' "$1"; exit 1; }
[ -f "$FIXTURE" ] || fail "the script under test does not exist: $FIXTURE"

# A stand-in for the orca command, handed to the fixture through its own variable:
# it records its arguments, one per line, and prints one line.
cat > "$TMPD/orca-stub" <<EOF2
#!/bin/sh
printf '%s\n' "\$@" >> "$TMPD/orca.args"
echo STUB-ORCA-OUTPUT
EOF2
chmod +x "$TMPD/orca-stub" || fail "cannot make the orca stand-in executable"
ARM="$TMPD/arm"
run_fixture() { env ORCA_CLI_COMMAND="$TMPD/orca-stub" SMITH_PROBE_ARM_FILE="$ARM" SMITH_PROBE_TERMINAL=term_probe sh "$FIXTURE"; }

# Not armed: no variable, or an arm file that does not exist, sends nothing.
env -u SMITH_PROBE_ARM_FILE ORCA_CLI_COMMAND="$TMPD/orca-stub" sh "$FIXTURE" || fail "no variable: exit status must be 0"
run_fixture || fail "arm file missing: exit status must be 0"
[ ! -e "$TMPD/orca.args" ] || fail "not armed: orca must not be called"

# Armed: one /clear typed into the terminal, the arm file consumed, the outcome recorded.
: > "$ARM"
run_fixture || fail "armed: exit status must be 0"
[ ! -e "$ARM" ] || fail "armed: the arm file must be moved away, or every later stop would send /clear again"
expected=$(printf '%s\n' terminal send --terminal term_probe --text /clear --enter --json)
[ "$(cat "$TMPD/orca.args")" = "$expected" ] || fail "armed: orca must be told to type /clear and press enter in the probe terminal, got: $(cat "$TMPD/orca.args")"
grep -qx 'STUB-ORCA-OUTPUT' "$ARM.sent" || fail "armed: the output of orca must be in the sent file"

# Fires once: the same stop hook running again finds no arm file.
before=$(wc -l < "$TMPD/orca.args")
run_fixture || fail "second stop: exit status must be 0"
[ "$(wc -l < "$TMPD/orca.args")" = "$before" ] || fail "second stop: orca must not be called again"

echo "PASS: orca-stop-hook-clear"
