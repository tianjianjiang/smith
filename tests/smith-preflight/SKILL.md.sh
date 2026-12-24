#!/bin/sh
# The live-state lines of smith-preflight stay one call each: the script by the
# folder of the skill, stderr joined, and nothing else (the worktree-isolation
# guard cannot verify a compound line or a default expansion).
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
PREFLIGHT="$ROOT/smith-preflight/SKILL.md"
fail() { echo "FAIL: smith-preflight/SKILL.md: $1"; exit 1; }

lines="$(grep -F -- '!`sh ' "$PREFLIGHT")"
[ -n "$lines" ] || fail "no !\`sh …\` line"
bad="$(printf '%s\n' "$lines" | grep -v -E -- '^  !`sh "\$\{CLAUDE_SKILL_DIR\}/scripts/[a-z-]+\.sh" 2>&1 \|\| true`$')"
[ -z "$bad" ] || fail "not one plain call of a script of this skill: $bad"

# The plugin lists the skill through the link skills/preflight, and Claude Code
# expands ${CLAUDE_SKILL_DIR} to that path, not to smith-preflight: each script
# of a live-state line needs a grant for both paths.
grants="$(grep -m 1 '^allowed-tools:' "$PREFLIGHT")"
for script in $(printf '%s\n' "$lines" | sed -n 's|.*/scripts/\([a-z-]*\.sh\)".*|\1|p'); do
  for folder in smith-preflight skills/preflight; do
    printf '%s\n' "$grants" | grep -q -F -- "Bash(sh *$folder/scripts/$script*)" \
      || fail "allowed-tools has no grant Bash(sh *$folder/scripts/$script*)"
  done
done

echo "PASS: smith-preflight/SKILL.md"
