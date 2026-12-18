#!/bin/bash
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
HOOK="$HERE/../../../smith-ctx-claude/scripts/mark-session-restart.sh"
TMPD="$(scratch_folder)"
fail() { printf 'FAIL: %s\n' "$1"; exit 1; }
[ -f "$HOOK" ] || fail "the script under test does not exist: $HOOK"
command -v jq >/dev/null || fail "jq is required"
export CLAUDE_CONFIG_DIR="$TMPD/config"
PLANS="$CLAUDE_CONFIG_DIR/plans"
unset CLAUDE_PID _SMITH_PPID
mkdir "$TMPD/work" "$TMPD/markerbin" "$TMPD/sentinelbin" "$TMPD/tempbin"
REAL_MV=$(command -v mv)

# Stand-in mv that fails when the destination is the one named; every other move is real.
stand_in_mv() {
  cat > "$TMPD/$1/mv" <<EOF2
#!/bin/sh
for last; do :; done
case "\$last" in $2) exit 1 ;; esac
exec $REAL_MV "\$@"
EOF2
  chmod +x "$TMPD/$1/mv"
}
stand_in_mv markerbin '*/.session-restart-*'
stand_in_mv sentinelbin '*/.sr-hook-installed'
cat > "$TMPD/tempbin/mktemp" <<EOF2
#!/bin/sh
[ "\$1" = "-d" ] && exit 1
exec $(command -v mktemp) "\$@"
EOF2
chmod +x "$TMPD/tempbin/mktemp"
run_hook() { printf '{"source":"clear","cwd":"%s"}' "$TMPD/work" | env "$@" bash "$HOOK"; }
count() { find "$PLANS" -name "$1" 2>/dev/null | wc -l | tr -d ' '; }

out=$(run_hook 2>&1) || fail "control: the hook must succeed, got: $out"
[ "$(count '.session-restart-*')" = 1 ] && [ "$(count .sr-hook-installed)" = 1 ] || fail "control: one marker and the sentinel must exist"
[ "$(count '.sr-tmp.*')" = 0 ] || fail "control: no .sr-tmp.* may remain"

MOVED=0
move_out() { MOVED=$((MOVED + 1)); mkdir "$TMPD/aside.$MOVED" && mv -n "$@" "$TMPD/aside.$MOVED/"; }
move_out "$PLANS"/.session-restart-* "$PLANS"/.sr-hook-installed

out=$(run_hook PATH="$TMPD/markerbin:$PATH" 2>&1); status=$?
[ "$status" = 1 ] || fail "marker rename fails: exit status must be 1, got $status ($out)"
case "$out" in *"Error: cannot write session-restart marker: "*) ;; *) fail "marker rename fails: the error line must be printed, got: $out" ;; esac
[ "$(count '.session-restart-*')" = 0 ] || fail "marker rename fails: no marker may exist"
[ "$(count '.sr-tmp.*')" = 0 ] || fail "marker rename fails: the temp file must be moved out of the plans folder"

out=$(run_hook PATH="$TMPD/tempbin:$TMPD/markerbin:$PATH" 2>&1); status=$?
[ "$status" = 1 ] || fail "marker rename and mktemp -d fail: exit status must be 1, got $status ($out)"
[ "$(count '.sr-tmp.*')" = 1 ] || fail "marker rename and mktemp -d fail: the temp file stays, outside the marker names"
move_out "$PLANS"/.sr-tmp.*

out=$(run_hook PATH="$TMPD/sentinelbin:$PATH" 2>&1); status=$?
[ "$status" = 0 ] || fail "sentinel rename fails: the marker is written, so exit status must be 0, got $status ($out)"
[ "$(count '.session-restart-*')" = 1 ] || fail "sentinel rename fails: the marker must exist"
[ "$(count .sr-hook-installed)" = 0 ] || fail "sentinel rename fails: no sentinel may exist"
[ "$(count '.sr-tmp.*')" = 0 ] || fail "sentinel rename fails: the temp file must be moved out of the plans folder"

echo "PASS: mark-session-restart"
