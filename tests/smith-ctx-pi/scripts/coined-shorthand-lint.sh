#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/coined-shorthand-lint.mjs"
CORE="$ROOT/smith-standards/scripts/lib/coined-shorthand.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/coined-shorthand-lint.mjs does not exist"

# §append
out=$(pi_tool_result "$EXTENSION" write '{"path":"/x/a.js","content":"use T1 and T2 here"}') || fail "crashed on a write"
[ "$(pi_field "$out" '.result.content[0].text')" = done ] || fail "the original text must stay first: $out"
pi_expect "the advisory names the labels" "coined-shorthand-lint: this edit introduces meaningless coined label(s) T1, T2. @smith-standards:" "$(pi_field "$out" '.result.content[1].text')"
pi_expect "it names the allowlist file as the hook does" "Add genuinely-standard tokens to the allowlist in coined-shorthand-config.json." "$(pi_field "$out" '.result.content[1].text')"
out=$(pi_tool_result "$EXTENSION" edit '{"path":"/x/a.js","edits":[{"oldText":"a","newText":"A1 B2"},{"oldText":"b","newText":"C3"}]}') || fail "crashed on an edit"
pi_expect "the labels of all edits count" "A1, B2, C3" "$(pi_field "$out" '.result.content[1].text')"

# §spared: one label is below the threshold; no label; another tool
for case in 'write|{"path":"/x/a.js","content":"use T1 here"}' 'write|{"path":"/x/a.js","content":"nothing"}' 'write|{"path":"/x/a.js"}' 'bash|{"command":"T1 T2"}' 'read|{"path":"/x"}'; do
  tool=${case%%|*}; input=${case#*|}
  out=$(pi_tool_result "$EXTENSION" "$tool" "$input") || fail "crashed on $case"
  [ "$(pi_field "$out" .result)" = null ] || fail "no advisory for $case: $out"
done

# §failure
pi_check_advisory_failure "$EXTENSION" coined-shorthand-lint write

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION" tool_result; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi coined-shorthand-lint$loaded"
