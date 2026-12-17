#!/bin/bash
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
HOOK="$HERE/../../../smith-ctx-claude/scripts/on-session-clear.sh"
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

# An interrupted flag write, empty and older than seven days: the hook sweeps it and reports it.
seed() { : > "$PLANS/.mr-tmp.$1"; touch -t 202601010000 "$PLANS/.mr-tmp.$1"; }
report() {
  printf '{"source":"clear","cwd":"%s","session_id":"s"}' "$TMPD/work" \
    | env "$@" bash "$HOOK" | jq -r '.hookSpecificOutput.additionalContext'
}

seed plain
out=$(report)
case "$out" in *"removed as older than 7 days"*) ;; *) fail "temp folder works: the sweep must be reported, got: $out" ;; esac
case "$out" in *".set-aside."*) fail "temp folder works: the report must not mention a set-aside name, got: $out" ;; esac
[ -z "$(ls -A "$PLANS")" ] || fail "temp folder works: the plans folder must hold nothing afterwards"

seed aside
out=$(report PATH="$TMPD/brokenbin:$PATH")
case "$out" in *".set-aside."*"could NOT be moved to a temporary folder"*|*"could NOT be moved to a temporary folder"*".set-aside."*) ;; *) fail "mktemp -d fails: the report must say the file was renamed to a .set-aside.* name, not moved, got: $out" ;; esac
[ "$(find "$PLANS" -name '.set-aside.*' | wc -l | tr -d ' ')" = 1 ] || fail "mktemp -d fails: the file must be on disk under a .set-aside.* name"

# A flag that matches this directory and is past the 24-hour window: consumed without restoring.
# That branch reports through the rows and the notes, not the fallback line.
seed_flag() {
  printf '%s\n%s\n%s\n%s\n%s\n' sess "$(date +%Y-%m-%dT%H:%M:%S%z)" "$TMPD/work" "label $1" "" > "$PLANS/.pending-memory-restore-$1"
  touch -t "$(date -v-3d +%Y%m%d%H%M 2>/dev/null || date -d '3 days ago' +%Y%m%d%H%M)" "$PLANS/.pending-memory-restore-$1"
}
seed_flag expiredplain
out=$(report)
case "$out" in *"consumed WITHOUT restoring"*) ;; *) fail "expired flag, temp folder works: the consumption must be reported, got: $out" ;; esac
case "$out" in *".set-aside."*) fail "expired flag, temp folder works: no set-aside name may be mentioned, got: $out" ;; esac

seed_flag expiredaside
out=$(report PATH="$TMPD/brokenbin:$PATH")
case "$out" in *"consumed WITHOUT restoring"*) ;; *) fail "expired flag, mktemp -d fails: the consumption must be reported, got: $out" ;; esac
case "$out" in *"could NOT be moved to a temporary folder"*) ;; *) fail "expired flag, mktemp -d fails: the report must say the flag was renamed, not moved, got: $out" ;; esac
[ "$(find "$PLANS" -name '.set-aside.*' | wc -l | tr -d ' ')" = 2 ] || fail "expired flag, mktemp -d fails: the flag must be on disk under a .set-aside.* name"

echo "PASS: on-session-clear-set-aside"
