#!/bin/bash
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
HOOK="$HERE/../../../smith-ctx-claude/scripts/write-reload-flag.sh"
TMPD="$(scratch_folder)"
fail() { printf 'FAIL: %s\n' "$1"; exit 1; }
[ -f "$HOOK" ] || fail "the script under test does not exist: $HOOK"
export CLAUDE_CONFIG_DIR="$TMPD/config"
PLANS="$CLAUDE_CONFIG_DIR/plans"
unset CLAUDE_PID _SMITH_PPID
mkdir "$TMPD/work" "$TMPD/failbin" "$TMPD/tempbin"
REAL_MV=$(command -v mv)

# A stand-in mv that fails when the destination is a flag; every other move is real.
cat > "$TMPD/failbin/mv" <<EOF2
#!/bin/sh
for last; do :; done
case "\$last" in */.pending-memory-restore-*) exit 1 ;; esac
exec $REAL_MV "\$@"
EOF2
# A stand-in mktemp that fails for -d only.
cat > "$TMPD/tempbin/mktemp" <<EOF2
#!/bin/sh
[ "\$1" = "-d" ] && exit 1
exec $(command -v mktemp) "\$@"
EOF2
chmod +x "$TMPD/failbin/mv" "$TMPD/tempbin/mktemp"
run_script() { (cd "$TMPD/work" && "$@" bash "$HOOK" "a label" "sess-1"); }

out=$(run_script env 2>&1) || fail "control: the script must succeed, got: $out"
flag=$(find "$PLANS" -name '.pending-memory-restore-*')
[ -n "$flag" ] && [ "$(sed -n 4p "$flag")" = "a label" ] || fail "control: one flag with the label on line 4 must exist"
case "$out" in "Wrote reload flag: "*) ;; *) fail "control: success must be printed, got: $out" ;; esac
leftovers=$(find "$PLANS" -name '.mr-tmp.*' | wc -l | tr -d ' ')
[ "$leftovers" = 0 ] || fail "control: no .mr-tmp.* may remain"

out=$(run_script env PATH="$TMPD/failbin:$PATH" 2>&1); status=$?
[ "$status" = 1 ] || fail "rename fails: exit status must be 1, got $status ($out)"
case "$out" in *"Error: cannot write reload flag: "*) ;; *) fail "rename fails: the error line must be printed, got: $out" ;; esac
case "$out" in *"Wrote reload flag"*) fail "rename fails: success must not be printed, got: $out" ;; esac
[ "$(find "$PLANS" -name '.pending-memory-restore-*' | wc -l | tr -d ' ')" = 1 ] || fail "rename fails: no second flag may exist (only the control's)"
[ "$(find "$PLANS" -name '.mr-tmp.*' | wc -l | tr -d ' ')" = 0 ] || fail "rename fails: the temp file must be moved out of the plans folder"

out=$(run_script env PATH="$TMPD/tempbin:$TMPD/failbin:$PATH" 2>&1); status=$?
[ "$status" = 1 ] || fail "rename and mktemp -d fail: exit status must be 1, got $status ($out)"
case "$out" in *"Error: cannot write reload flag: "*) ;; *) fail "rename and mktemp -d fail: the error line must be printed, got: $out" ;; esac
[ "$(find "$PLANS" -name '.mr-tmp.*' | wc -l | tr -d ' ')" = 1 ] || fail "rename and mktemp -d fail: the temp file stays, in a name the flag scan does not match"
[ "$(find "$PLANS" -name '.pending-memory-restore-*' | wc -l | tr -d ' ')" = 1 ] || fail "rename and mktemp -d fail: no new flag may exist"

echo "PASS: write-reload-flag"
