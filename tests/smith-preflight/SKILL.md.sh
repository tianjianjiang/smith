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

echo "PASS: smith-preflight/SKILL.md"
