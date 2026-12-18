#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
. "$ROOT/tools/test/helpers/scratch.sh"
EXTENSION="$ROOT/smith-ctx-pi/scripts/skill-lint.mjs"
CORE="$ROOT/smith-skills/scripts/lib/skill-lint.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/skill-lint.mjs does not exist"

SCRATCH="$(scratch_folder)" || fail "mktemp"
mkdir "$SCRATCH/smith-bad" "$SCRATCH/smith-ok"
printf -- '---\nname: smith-bad\ndescription: Does things\n---\n\n# Bad\n\nDone on 2026-01-02 in PR #12.\n' > "$SCRATCH/smith-bad/SKILL.md"
printf -- '---\nname: smith-ok\ndescription: Rules for ok things. Use when doing ok things.\n---\n\n# Ok\n\n- Be ok\n' > "$SCRATCH/smith-ok/SKILL.md"
FIELDS="{\"cwd\":\"$SCRATCH\"}"

# §append: a write or an edit of a skill file that breaks a rule
for tool in write edit; do
  input="{\"path\":\"$SCRATCH/smith-bad/SKILL.md\",\"content\":\"x\",\"edits\":[]}"
  out=$(pi_tool_result "$EXTENSION" "$tool" "$input" "$FIELDS") || fail "crashed on $tool"
  text=$(pi_field "$out" '.result.content[1].text')
  pi_expect "$tool: the reason of the hook" "skill-lint: a skill file opens with valid frontmatter whose description says when to use the skill" "$text"
  pi_expect "$tool: one line per finding" "smith-bad/SKILL.md:" "$text"
  [ "$(pi_field "$out" '.result.content[0].text')" = done ] || fail "the original text must stay first: $out"
done
out=$(pi_tool_result "$EXTENSION" write '{"path":"smith-bad/SKILL.md","content":"x"}' "$FIELDS") || fail "crashed on a relative path"
pi_expect "a relative path is read against ctx.cwd" "smith-bad/SKILL.md:" "$(pi_field "$out" '.result.content[1].text')"

# §spared: a clean skill, another file, a file that is not there, another tool, a failed write
for case in "write|{\"path\":\"$SCRATCH/smith-ok/SKILL.md\"}" "write|{\"path\":\"$SCRATCH/notes.txt\"}" "write|{\"path\":\"$SCRATCH/smith-gone/SKILL.md\"}" "read|{\"path\":\"$SCRATCH/smith-bad/SKILL.md\"}" "bash|{\"command\":\"cat $SCRATCH/smith-bad/SKILL.md\"}"; do
  tool=${case%%|*}; input=${case#*|}
  out=$(pi_tool_result "$EXTENSION" "$tool" "$input" "$FIELDS") || fail "crashed on $case"
  [ "$(pi_field "$out" .result)" = null ] || fail "no advisory for $case: $out"
done
out=$(pi_tool_result "$EXTENSION" write "{\"path\":\"$SCRATCH/smith-bad/SKILL.md\"}" "$FIELDS" error) || fail "crashed on a failed write"
[ "$(pi_field "$out" .result)" = null ] || fail "a write that failed gets no advisory: $out"

# §failure
pi_check_advisory_failure "$EXTENSION" skill-lint write

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION" tool_result; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi skill-lint$loaded"
