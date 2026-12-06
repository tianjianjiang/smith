#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
DOC="$HERE/../../../smith-mode-plan-claude/references/HOOKS.md"

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: hooks-registration - $1"; }

compact_block=$(awk '
  /"matcher": "compact"/ { on = 1 }
  on { print }
  on && /^      }/ { exit }
' "$DOC")

echo "$compact_block" | grep -q 'smith-ctx-claude/scripts/on-session-compact\.sh"' \
  || fail "block-registers-compact-reminder: no on-session-compact.sh under the compact matcher"
pass "block-registers-compact-reminder"

grep -q '^| `on-session-compact\.sh` | SessionStart (`compact`)' "$DOC" \
  || fail "table-lists-compact-reminder: no table row"
sed -n '/^## Installation/,/^### 2\./p' "$DOC" | grep -q 'on-session-compact\.sh' \
  || fail "table-lists-compact-reminder: install notes omit it"
pass "table-lists-compact-reminder"
