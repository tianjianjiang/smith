#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/branch-name-guard.mjs"
CORE="$ROOT/smith-style/scripts/lib/branch-name.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/branch-name-guard.mjs does not exist"

UI='{"hasUI":true,"cwd":"/"}'
NO_UI='{"hasUI":false,"cwd":"/"}'

# §block: a name that breaks the pattern, however the branch is made or pushed
for command in 'git switch -c Bad_Name' 'git checkout -b Bad_Name' 'git branch my_branch' 'git push -u origin HEAD:Bad_Name' 'git worktree add -b NoGood ../w'; do
  out=$(pi_run "$EXTENSION" "$(pi_bash_event "$command")" "$UI") || fail "crashed on $command"
  [ "$(pi_field "$out" .result.block)" = true ] || fail "$command must be blocked: $out"
  pi_expect "the reason names the pattern for $command" "doesn't match the Conventional Branch pattern" "$(pi_field "$out" .result.reason)"
  [ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "a block opens no dialog: $out"
done
pi_expect "registers tool_call" '"registered":["tool_call"]' "$out"

# the reason offers a fix when one exists, and the notify line names the name
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git switch -c feat/Bad_Name')" "$UI") || fail "crashed on a fixable name"
pi_expect "the fix is offered" "Did you mean 'feat/bad-name'?" "$(pi_field "$out" .result.reason)"
[ "$(pi_field "$out" '.notices[0].message')" = "branch-name-guard blocked: branch name 'feat/Bad_Name'" ] || fail "the notify line is wrong: $out"
[ "$(pi_field "$out" '.notices[0].level')" = warning ] || fail "the notify level must be warning: $out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git switch -c post-review-fix')" "$UI") || fail "crashed on a forbidden word"
pi_expect "the origin of a change is not a name" "names the change's ORIGIN" "$(pi_field "$out" .result.reason)"

# §without-dialog: the block holds without a UI and notifies nothing
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git switch -c Bad_Name')" "$NO_UI") || fail "crashed without a UI"
[ "$(pi_field "$out" .result.block)" = true ] || fail "without a UI the call must be blocked: $out"
[ "$(pi_field "$out" '.notices.length')" = 0 ] || fail "without a UI nothing is notified: $out"

# §spared
for command in 'git switch -c feat/ok-name' 'git checkout -b fix/the-bug' 'git branch -a' 'git status' 'git push origin feat/fine' 'ls'; do
  out=$(pi_run "$EXTENSION" "$(pi_bash_event "$command")" "$UI") || fail "crashed on $command"
  pi_expect "no block for $command" '"result":null' "$out"
done
out=$(pi_run "$EXTENSION" '{"toolName":"read","input":{"path":"/x"}}' "$UI") || fail "crashed on read"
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
pi_expect "the failure names the guard" "branch-name-guard: the guard failed" "$out"

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION"; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi branch-name-guard$loaded"
