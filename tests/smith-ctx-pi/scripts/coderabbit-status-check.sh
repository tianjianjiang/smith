#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/coderabbit-status-check.mjs"
CORE="$ROOT/smith-gh-pr/scripts/lib/coderabbit-status.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/coderabbit-status-check.mjs does not exist"

# §append
for command in 'coderabbit review --agent' 'cr review --agent'; do
  out=$(pi_tool_result "$EXTENSION" bash "$(node -e 'console.log(JSON.stringify({ command: process.argv[1] }))' "$command")") || fail "crashed on $command"
  pi_expect "the advisory for $command" 'coderabbit-status-check: a `coderabbit review --agent` just ran. BEFORE treating the output as a valid review, verify both:' "$(pi_field "$out" '.result.content[1].text')"
  pi_expect "it names the rate limit trap" 'A rate-limit refusal (' "$(pi_field "$out" '.result.content[1].text')"
  pi_expect "it says that a refusal exits 0" 'exits 0 and prints' "$(pi_field "$out" '.result.content[1].text')"
done

# §spared
for case in 'bash|{"command":"coderabbit review"}' 'bash|{"command":"coderabbit review --agent --help"}' 'bash|{"command":"ls"}' 'write|{"path":"/x/a","content":"coderabbit review --agent"}'; do
  tool=${case%%|*}; input=${case#*|}
  out=$(pi_tool_result "$EXTENSION" "$tool" "$input") || fail "crashed on $case"
  [ "$(pi_field "$out" .result)" = null ] || fail "no advisory for $case: $out"
done
out=$(pi_tool_result "$EXTENSION" bash '{"command":"coderabbit review --agent"}' '{}' error) || fail "crashed on a failed run"
[ "$(pi_field "$out" .result)" = null ] || fail "a run that failed gets no advisory: $out"

# §failure
pi_check_advisory_failure "$EXTENSION" coderabbit-status-check bash

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION" tool_result; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi coderabbit-status-check$loaded"
