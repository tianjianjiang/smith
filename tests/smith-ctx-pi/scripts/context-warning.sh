#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/context-warning.mjs"
CORE="$ROOT/smith-ctx/scripts/lib/context-warning.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/context-warning.mjs does not exist"

# step PERCENT [MESSAGE_TYPE]: a before_agent_start step with that context usage
step() {
  node -e 'console.log(JSON.stringify({ event: "before_agent_start", payload: { messageType: process.argv[2] || "user", prompt: "go", systemPrompt: "" }, fields: { hasUI: true, usage: process.argv[1] === "null" ? { tokens: null, contextWindow: 200000, percent: null } : { tokens: 1, contextWindow: 200000, percent: Number(process.argv[1]) } } }))' "$1" "${2:-}"
}
run() { pi_steps "$EXTENSION" "[$(printf '%s' "$1" | paste -sd, -)]"; }

# §band: below the warning nothing; the three bands with their words
out=$(run "$(step 40)") || fail "crashed at 40"
[ "$(pi_field "$out" '.[0].result')" = null ] || fail "40 percent says nothing: $out"
out=$(run "$(step 50)") || fail "crashed at 50"
[ "$(pi_field "$out" '.[0].result.message.content')" = "Context at 50% (warning). Recommend: /compact to summarize context." ] || fail "the 50 percent text is wrong: $out"
[ "$(pi_field "$out" '.[0].result.message.customType')" = context-warning ] || fail "the custom type is wrong: $out"
[ "$(pi_field "$out" '.[0].result.message.display')" = true ] || fail "the user sees the message: $out"
out=$(run "$(step 57)") || fail "crashed at 57"
[ "$(pi_field "$out" '.[0].result.message.content')" = "Context at 57% (warning). Recommend: /compact (summarize) or /new (fresh session)." ] || fail "the 57 percent text is wrong: $out"
out=$(run "$(step 60)") || fail "crashed at 60"
[ "$(pi_field "$out" '.[0].result.message.content')" = "Context at 60% (critical). Checkpoint work, then start a new session with /new." ] || fail "the 60 percent text is wrong: $out"
if printf '%s' "$out" | grep -q '/clear'; then fail "pi has no /clear: $out"; fi
out=$(run "$(step 83.4)") || fail "crashed at 83.4"
pi_expect "the percentage is rounded down" "Context at 83% (critical)" "$(pi_field "$out" '.[0].result.message.content')"

# §unknown: an unknown usage, and a run that a custom message starts, say nothing
out=$(run "$(step null)") || fail "crashed with an unknown usage"
[ "$(pi_field "$out" '.[0].result')" = null ] || fail "an unknown usage says nothing: $out"
out=$(run "$(step 70 custom)") || fail "crashed on a custom run"
[ "$(pi_field "$out" '.[0].result')" = null ] || fail "a run that a custom message starts says nothing: $out"

# §once: the same band is said once; a higher band is said when it is reached
out=$(run "$(step 52; step 53; step 58; step 59; step 65; step 66)") || fail "crashed on a sequence"
[ "$(pi_field "$out" '.[0].result.message.content' | cut -c1-17)" = "Context at 52% (w" ] || fail "the first call in a band speaks: $out"
[ "$(pi_field "$out" '.[1].result')" = null ] || fail "the same band does not speak twice: $out"
pi_expect "the next band speaks" "Context at 58% (warning). Recommend: /compact (summarize) or /new" "$(pi_field "$out" '.[2].result.message.content')"
[ "$(pi_field "$out" '.[3].result')" = null ] || fail "the second call of that band is silent: $out"
pi_expect "the critical band speaks" "Context at 65% (critical)" "$(pi_field "$out" '.[4].result.message.content')"
[ "$(pi_field "$out" '.[5].result')" = null ] || fail "the critical band speaks once: $out"
# after a compaction the usage falls and the bands are heard again
out=$(run "$(step 52; step 30; step 52)") || fail "crashed on a fall"
[ "$(pi_field "$out" '.[2].result.message.content' | cut -c1-17)" = "Context at 52% (w" ] || fail "a band is heard again after the usage fell below the warning: $out"

# §thresholds: the Claude Code hook and the core use the same numbers
node --input-type=module -e "
  import { WARNING_PERCENT, MIDDLE_PERCENT, CRITICAL_PERCENT } from '$CORE';
  const hook = (await import('node:fs')).readFileSync('$ROOT/smith-ctx-claude/scripts/context-warning.sh', 'utf8');
  const lines = [\`\${'$'}{CTX_CONTEXT_WARNING_PCT:-\${WARNING_PERCENT}}\`, \`\${'$'}{CTX_CONTEXT_CRITICAL_PCT:-\${CRITICAL_PERCENT}}\`, \`-ge \${MIDDLE_PERCENT} \`];
  for (const line of lines) if (!hook.includes(line)) { console.error('the Claude Code hook does not hold ' + line); process.exit(1); }
" || fail "the thresholds of the Claude Code hook and of the core differ"

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)|/clear' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code or one of its commands"; fi

pi_loads "$EXTENSION" before_agent_start; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi context-warning$loaded"
