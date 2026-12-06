#!/bin/bash
HERE="$(cd "$(dirname "$0")" && pwd)"
HOOK="$HERE/../inject-plan.sh"
TMPD="$(mktemp -d)"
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
