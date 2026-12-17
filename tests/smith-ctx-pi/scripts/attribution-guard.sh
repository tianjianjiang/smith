#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
. "$ROOT/tools/test/helpers/scratch.sh"
EXTENSION="$ROOT/smith-ctx-pi/scripts/attribution-guard.mjs"
CORE="$ROOT/smith-style/scripts/lib/attribution-check.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/attribution-guard.mjs does not exist"

# the guard takes the model from ctx.model, not from the environment of its own process
unset PI_MODEL PI_PROVIDER CLAUDE_CODE_SESSION_ID
SCRATCH="$(scratch_folder)" || fail "mktemp"
LINE="Assisted-by: Pi:model-x"
printf 'fix: x\n\n%s\n' "$LINE" > "$SCRATCH/good.txt"
printf 'fix: x\n' > "$SCRATCH/missing.txt"
printf 'fix: x\n\nAssisted-by: Claude:model-x\n' > "$SCRATCH/wrong-agent.txt"
UI='{"hasUI":true,"cwd":"/","model":{"id":"model-x","provider":"p"}}'
NO_UI='{"hasUI":false,"cwd":"/","model":{"id":"model-x","provider":"p"}}'
draft_event() { node -e 'console.log(JSON.stringify({ toolName: "mcp__slack__slack_send_message_draft", toolCallId: "t1", input: { channel_id: "C1", message: process.argv[1] } }))' "$1"; }
event() { node -e 'console.log(JSON.stringify({ toolName: process.argv[1], toolCallId: "t1", input: JSON.parse(process.argv[2]) }))' "$1" "$2"; }

# §pass: the draft carries the line of the session
out=$(pi_run "$EXTENSION" "$(pi_bash_event "git commit -F $SCRATCH/good.txt")" "$UI") || fail "crashed on a good draft"
pi_expect "a commit with the line runs" '"result":null' "$out"
pi_expect "registers tool_call" '"registered":["tool_call"]' "$out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "gh pr comment 5 --body-file $SCRATCH/good.txt")" "$UI") || fail "crashed on a good PR comment"
pi_expect "a PR comment with the line runs" '"result":null' "$out"

# the pi side reads nothing of Claude Code: a Claude Code session id and config folder that leak into
# the pi process, with a stamped model file, change nothing
mkdir -p "$SCRATCH/claude-config/plans"
printf 'claude-opus-4-8\n' > "$SCRATCH/claude-config/plans/.assisted-model-leaked"
out=$(CLAUDE_CODE_SESSION_ID=leaked CLAUDE_CONFIG_DIR="$SCRATCH/claude-config" pi_run "$EXTENSION" "$(pi_bash_event "git commit -F $SCRATCH/good.txt")" "$UI") || fail "crashed with leaked Claude Code variables"
pi_expect "a leaked Claude Code session id changes nothing: the Pi line still passes" '"result":null' "$out"
out=$(CLAUDE_CODE_SESSION_ID=leaked CLAUDE_CONFIG_DIR="$SCRATCH/claude-config" pi_run "$EXTENSION" "$(pi_bash_event "git commit -F $SCRATCH/missing.txt")" "$UI") || fail "crashed with leaked Claude Code variables on a missing line"
pi_expect "the reason names the Pi line, not the Claude line" "$LINE" "$(pi_field "$out" .result.reason)"
if printf '%s' "$out" | grep -q 'Claude:claude-opus-4-8'; then fail "the pi guard read the Claude Code model file: $out"; fi

# without ctx.model the guard knows no model: an inherited PI_MODEL stands for nothing
NO_MODEL='{"hasUI":true,"cwd":"/"}'
printf 'fix: x\n\nAssisted-by: Pi:stale-model\n' > "$SCRATCH/stale.txt"
out=$(PI_MODEL=stale-model PI_PROVIDER=stale pi_run "$EXTENSION" "$(pi_bash_event "git commit -F $SCRATCH/stale.txt")" "$NO_MODEL") || fail "crashed without ctx.model"
[ "$(pi_field "$out" .result.block)" = true ] || fail "without ctx.model an inherited PI_MODEL must not satisfy the guard: $out"
pi_expect "the reason says no model source knows the model" "no model source knows this session's model yet" "$(pi_field "$out" .result.reason)"

# §block: the line is missing, or names another agent, or the write is not in a recipe form
out=$(pi_run "$EXTENSION" "$(pi_bash_event "git commit -F $SCRATCH/missing.txt")" "$UI") || fail "crashed on a draft without the line"
[ "$(pi_field "$out" .result.block)" = true ] || fail "a draft without the line must be blocked: $out"
pi_expect "the reason names the line the pi session needs" "$LINE" "$(pi_field "$out" .result.reason)"
[ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "a block opens no dialog: $out"
[ "$(pi_field "$out" '.notices[0].message')" = "attribution-guard blocked: a write whose text lacks its attribution line" ] || fail "the notify line is wrong: $out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "git commit -F $SCRATCH/wrong-agent.txt")" "$UI") || fail "crashed on a draft of another agent"
[ "$(pi_field "$out" .result.block)" = true ] || fail "a draft that names another agent must be blocked: $out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m "fix: x"')" "$UI") || fail "crashed on a typed message"
[ "$(pi_field "$out" .result.block)" = true ] || fail "a typed message must be blocked: $out"
pi_expect "the reason says why" "it does not match a declared write signature" "$(pi_field "$out" .result.reason)"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "git commit -F $SCRATCH/missing.txt")" "$NO_UI") || fail "crashed without a UI"
[ "$(pi_field "$out" .result.block)" = true ] || fail "without a UI the block holds: $out"
[ "$(pi_field "$out" '.notices.length')" = 0 ] || fail "without a UI nothing is notified: $out"

# a tool that posts text: the Slack draft tool under a pi-style server name
out=$(pi_run "$EXTENSION" "$(draft_event hello)" "$UI") || fail "crashed on a Slack draft"
[ "$(pi_field "$out" .result.block)" = true ] || fail "a Slack draft without the line must be blocked: $out"
out=$(pi_run "$EXTENSION" "$(draft_event "hello

$LINE")" "$UI") || fail "crashed on a Slack draft with the line"
pi_expect "a Slack draft with the line runs" '"result":null' "$out"

# §spared
for command in 'ls -la' 'git status' 'gh pr view 5'; do
  out=$(pi_run "$EXTENSION" "$(pi_bash_event "$command")" "$UI") || fail "crashed on $command"
  pi_expect "no block for $command" '"result":null' "$out"
done
out=$(pi_run "$EXTENSION" "$(event read '{"path":"/x"}')" "$UI") || fail "crashed on read"
pi_expect "another tool runs" '"result":null' "$out"
out=$(pi_run "$EXTENSION" '{"toolName":"bash","input":{}}' "$UI") || fail "crashed on a missing command"
pi_expect "a missing command runs" '"result":null' "$out"

# §fails-closed
out=$(node --input-type=module -e "
  import register from '$EXTENSION';
  const handlers = {};
  register({ on: (name, handler) => { handlers[name] = handler; } });
  const event = { toolName: 'bash', get input() { throw new Error('boom\nsecond line'); } };
  console.log(JSON.stringify(await handlers.tool_call(event, { cwd: '/', hasUI: false })));
") || fail "the extension crashed on a failing event"
pi_expect "a failure blocks" '"block":true' "$out"
pi_expect "the failure names the guard" "attribution-guard: the guard failed" "$out"

# §independent: what the pi side names and what it runs
PI_SOURCE=$(sed -n 's/^const PI_MODEL_SOURCE = "\(.*\)";$/\1/p' "$EXTENSION")
case "$PI_SOURCE" in smith-ctx-pi/scripts/*) ;; *) fail "the pi guard must ask a source of smith-ctx-pi only, got: '$PI_SOURCE'" ;; esac
[ -x "$ROOT/$PI_SOURCE" ] || fail "the source the pi guard asks does not exist or is not executable: $PI_SOURCE"
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE' "$EXTENSION" "$CORE" "$ROOT/$PI_SOURCE" > /dev/null; then fail "the extension, the core or the source it runs names Claude Code"; fi

pi_loads "$EXTENSION"; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi attribution-guard$loaded"
