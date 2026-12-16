#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/erase-guard.mjs"
CORE="$ROOT/smith-removal/scripts/lib/erasing-commands.mjs"
CASES="$ROOT/tools/test/fixtures/smith-ctx-claude/scripts/erase-guard/commands.tsv"
TAB="$(printf '\t')"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/erase-guard.mjs does not exist"

# Runs the extension against a fake pi. $1: JSON of the tool_call event,
# $2: JSON of the context fields, $3: how notify behaves (ok, throw),
# $4: set to "core-throws" to make the core fail.
run() {
  node --input-type=module -e "
    import register from '$EXTENSION';
    const handlers = {};
    register({ on: (name, handler) => { handlers[name] = handler; } });
    const [event, fields, notifyMode] = process.argv.slice(1);
    const calls = { notify: [], confirm: 0 };
    const ctx = {
      cwd: '/',
      ...JSON.parse(fields),
      ui: {
        confirm: async () => { calls.confirm += 1; return true; },
        notify: (message, level) => {
          calls.notify.push({ message, level });
          if (notifyMode === 'throw') throw new Error('notify failed');
        },
      },
    };
    const result = await handlers.tool_call(JSON.parse(event), ctx);
    console.log(JSON.stringify({ result: result ?? null, calls, registered: Object.keys(handlers) }));
  " "$1" "$2" "${3:-ok}"
}
field() { # json field-path
  node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{const v=eval("("+s+")"+process.argv[1]);console.log(typeof v==="string"?v:JSON.stringify(v))})' "$2" <<EOF
$1
EOF
}
expect() { # name expected-substring actual
  printf '%s' "$3" | grep -q -F -e "$2" || fail "$1: expected '$2' in: $3"
}
bash_event() { node -e 'console.log(JSON.stringify({ toolName: "bash", toolCallId: "t1", input: { command: process.argv[1] } }))' "$1"; }
case_command() { # label of the case's deny reason
  awk -F "$TAB" -v label="$1" '$1 == "deny" && $4 == label { print $3; exit }' "$CASES"
}

UI='{"hasUI":true}'
NO_UI='{"hasUI":false}'
PROGRAM=r; PROGRAM="${PROGRAM}m"

# §block
out=$(run "$(bash_event "$PROGRAM -rf build")" "$UI") || fail "the extension crashed on a plain erase"
[ "$(field "$out" .result.block)" = true ] || fail "an erasing command must be blocked: $out"
expect "the reason is the core's" "erase-guard: $PROGRAM erases files" "$(field "$out" .result.reason)"
expect "the reason names the Trash" "/usr/bin/trash" "$(field "$out" .result.reason)"
expect "the extension registers tool_call" '"registered":["tool_call"]' "$out"

# the extension gives the reason the core gives
CORE_REASON=$(node --input-type=module -e "import { judgeErasure } from '$CORE'; console.log(judgeErasure(process.argv[1]).reason)" "$PROGRAM -rf build")
[ "$(field "$out" .result.reason)" = "$CORE_REASON" ] || fail "the reason must be the core's, word for word"

# §without-dialog
out=$(run "$(bash_event "$PROGRAM -rf build")" "$NO_UI") || fail "the extension crashed without a UI"
[ "$(field "$out" .result.block)" = true ] || fail "without a UI the erase must be blocked: $out"
[ "$(field "$out" .calls.confirm)" = 0 ] || fail "no dialog may be opened: $out"
out=$(run "$(bash_event "$PROGRAM -rf build")" "$UI") || fail "the extension crashed with a UI"
[ "$(field "$out" .calls.confirm)" = 0 ] || fail "no dialog may be opened with a UI either: $out"

# §notify
HARD_RESET=$(case_command "git reset --hard" | head -1)
[ -n "$HARD_RESET" ] || fail "no case labelled with the git hard reset in $CASES"
out=$(run "$(bash_event "$HARD_RESET")" "$UI") || fail "the extension crashed on a hard reset"
[ "$(field "$out" '.calls.notify[0].message')" = "erase-guard blocked: git reset --hard" ] || fail "the notify line is wrong: $out"
[ "$(field "$out" '.calls.notify[0].level')" = warning ] || fail "the notify level must be warning: $out"
[ "$(field "$out" .result.block)" = true ] || fail "a hard reset must be blocked: $out"
out=$(run "$(bash_event "$HARD_RESET")" "$NO_UI") || fail "the extension crashed on a hard reset without a UI"
[ "$(field "$out" '.calls.notify.length')" = 0 ] || fail "without a UI nothing is notified: $out"

# §spared
for event in \
  "$(bash_event 'ls -la')" \
  "$(bash_event 'git status')" \
  "$(bash_event 'rmdir empty-folder')" \
  '{"toolName":"read","input":{"path":"/x"}}' \
  '{"toolName":"bash","input":{}}' \
  '{"toolName":"bash","input":{"command":42}}'; do
  out=$(run "$event" "$UI") || fail "the extension crashed on $event"
  expect "no block for $event" '"result":null' "$out"
  [ "$(field "$out" '.calls.notify.length')" = 0 ] || fail "no notify for $event: $out"
done

# the same cases as the Claude Code hook: every case of the fixtures
denied=0
allowed=0
while IFS="$TAB" read -r expectation name command label; do
  case "$expectation" in '' | '#'*) continue ;; esac
  command=$(printf '%s' "$command" | awk '{ gsub(/<NL>/, "\n"); printf "%s", $0 }')
  out=$(run "$(bash_event "$command")" "$UI") || fail "$name: the extension crashed"
  case "$expectation" in
    deny) denied=$((denied + 1)); [ "$(field "$out" .result.block)" = true ] || fail "$name: expected a block for: $command" ;;
    allow) allowed=$((allowed + 1)); expect "$name: expected no block" '"result":null' "$out" ;;
  esac
done < "$CASES"
[ "$denied" -gt 0 ] && [ "$allowed" -gt 0 ] || fail "no case was read from $CASES"

# §fails-closed: a failing notify still blocks
out=$(run "$(bash_event "$PROGRAM -rf build")" "$UI" throw) || fail "the extension crashed when notify failed"
[ "$(field "$out" .result.block)" = true ] || fail "a failing notify must not let the call run: $out"
# a core that cannot judge: input whose command getter throws
out=$(node --input-type=module -e "
  import register from '$EXTENSION';
  const handlers = {};
  register({ on: (name, handler) => { handlers[name] = handler; } });
  const event = { toolName: 'bash', get input() { throw new Error('boom\nsecond line'); } };
  const result = await handlers.tool_call(event, { cwd: '/', hasUI: false });
  console.log(JSON.stringify(result));
") || fail "the extension crashed on a failing event"
expect "a failure blocks" '"block":true' "$out"
expect "the failure names the guard" "erase-guard: the guard failed" "$out"
expect "the failure names the error's first line" "boom" "$out"
if printf '%s' "$out" | grep -q 'second line'; then fail "only the first line of the error may be shown: $out"; fi

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

# pi loads the extension with its own loader (skipped when pi is not installed)
. "$HERE/../../../tools/test/helpers/pi-loader.sh"
pi_loads "$EXTENSION"; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac

echo "PASS: pi erase-guard$loaded"
