#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
HOOK="$HERE/../../../smith-ctx-claude/scripts/skill-read-substitution-guard.mjs"

fail() { echo "FAIL: $1"; exit 1; }
# HI-5: input the shared reader rejects ends the hook with status 1 (a
# non-blocking error), with the reader's note as the only output.
unreadable() {
  got=$(printf '%s' "$2" | node "$HOOK" 2>&1)
  status=$?
  [ "$status" = 1 ] || fail "$1: expected exit status 1, got $status"
  [ "$got" = "hook input unreadable: $3" ] || fail "$1: expected only the unreadable-input note, got: $got"
}
run() { printf '%s' "$1" | node "$HOOK"; }
advises() { run "$2" | grep -q 'skill-read-substitution-guard' || fail "$1: expected advisory"; }
silent() {
  out=$(run "$2") || fail "$1: hook crashed"
  [ -z "$out" ] || fail "$1: expected silent, got: $out"
}

advises "reading a skills-root SKILL.md" \
  '{"tool_name":"Read","tool_input":{"file_path":"/Users/x/.claude/skills/smith-review/SKILL.md"}}'
advises "reading a .smith SKILL.md" \
  '{"tool_name":"Read","tool_input":{"file_path":"/Users/x/.smith/smith-ship/SKILL.md"}}'
advises "reading a SKILL.md of the GitHub install" \
  '{"tool_name":"Read","tool_input":{"file_path":"/Users/x/.claude/plugins/cache/smith/smith/abc/smith-ship/SKILL.md"}}'

silent "reading a non-skill markdown file" \
  '{"tool_name":"Read","tool_input":{"file_path":"/Users/x/project/README.md"}}'
silent "SKILL.md outside any skills root" \
  '{"tool_name":"Read","tool_input":{"file_path":"/Users/x/docs/SKILL.md"}}'
silent "editing a SKILL.md is allowed" \
  '{"tool_name":"Edit","tool_input":{"file_path":"/Users/x/.claude/skills/smith-review/SKILL.md"}}'
silent "missing file_path" \
  '{"tool_name":"Read","tool_input":{}}'
unreadable "json null" 'null' 'not a JSON object after reading 4 characters'
unreadable "malformed stdin" 'not json' 'SyntaxError after reading 8 characters'

echo "PASS: skill-read-substitution-guard"
