#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/heredoc-guard.mjs"
CORE="$ROOT/smith-git/scripts/lib/incomplete-heredocs.mjs"
CASES="$ROOT/tools/test/fixtures/smith-git/scripts/lib/incomplete-heredocs/commands.tsv"
TAB="$(printf '\t')"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"
. "$ROOT/tools/test/helpers/heredoc-cases.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/heredoc-guard.mjs does not exist"

UI='{"hasUI":true,"cwd":"/"}'
NO_UI='{"hasUI":false,"cwd":"/"}'

# §cases: every case of the table, in both modes
denied=0
allowed=0
while IFS="$TAB" read -r expectation name command; do
  case "$expectation" in '' | '#'*) continue ;; esac
  command=$(heredoc_command "$command")
  for fields in "$UI" "$NO_UI"; do
    out=$(pi_run "$EXTENSION" "$(pi_bash_event "$command")" "$fields") || fail "$name: the extension crashed"
    case "$expectation" in
      allow) pi_expect "$name: no block" '"result":null' "$out" ;;
      deny-empty)
        [ "$(pi_field "$out" .result.block)" = true ] || fail "$name: expected a block: $out"
        pi_expect "$name: the reason names the empty heredoc" "has an empty heredoc" "$(pi_field "$out" .result.reason)" ;;
      deny-unterminated)
        [ "$(pi_field "$out" .result.block)" = true ] || fail "$name: expected a block: $out"
        pi_expect "$name: the reason names the missing terminator" "never appears" "$(pi_field "$out" .result.reason)" ;;
    esac
    [ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "$name: no dialog may open: $out"
  done
  case "$expectation" in allow) allowed=$((allowed + 1)) ;; *) denied=$((denied + 1)) ;; esac
done < "$CASES"
[ "$denied" -gt 0 ] && [ "$allowed" -gt 0 ] || fail "no case was read from $CASES"

# §reason: the core's, word for word
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$(heredoc_command 'cat > f.md <<EOF<NL>EOF')")" "$UI") || fail "crashed"
CORE_REASON=$(node --input-type=module -e "import { judgeHeredocs } from '$CORE'; console.log(judgeHeredocs(process.argv[1]).reason)" "$(heredoc_command 'cat > f.md <<EOF<NL>EOF')")
[ "$(pi_field "$out" .result.reason)" = "$CORE_REASON" ] || fail "the reason must be the core's, word for word"
pi_expect "registers tool_call" '"registered":["tool_call"]' "$out"

# §notify: one line with a UI, none without
[ "$(pi_field "$out" '.notices[0].message')" = "heredoc-guard blocked: empty heredoc (EOF)" ] || fail "the notify line is wrong: $out"
[ "$(pi_field "$out" '.notices[0].level')" = warning ] || fail "the notify level must be warning: $out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$(heredoc_command 'cat <<EOF<NL>body')")" "$UI") || fail "crashed"
[ "$(pi_field "$out" '.notices[0].message')" = "heredoc-guard blocked: unterminated heredoc (EOF)" ] || fail "the notify line is wrong: $out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$(heredoc_command 'cat <<EOF<NL>EOF')")" "$NO_UI") || fail "crashed"
[ "$(pi_field "$out" '.notices.length')" = 0 ] || fail "without a UI nothing is notified: $out"

# §spared: other tools and inputs that are not a command
for event in \
  '{"toolName":"read","input":{"path":"/x"}}' \
  '{"toolName":"write","input":{"path":"/x","content":"cat <<EOF"}}' \
  '{"toolName":"bash","input":{}}' \
  '{"toolName":"bash","input":{"command":42}}'; do
  out=$(pi_run "$EXTENSION" "$event" "$UI") || fail "crashed on $event"
  pi_expect "no block for $event" '"result":null' "$out"
done

# §fails-closed: an event that cannot be read blocks and names the guard
out=$(node --input-type=module -e "
  import register from '$EXTENSION';
  const handlers = {};
  register({ on: (name, handler) => { handlers[name] = handler; } });
  const event = { toolName: 'bash', get input() { throw new Error('boom\nsecond line'); } };
  console.log(JSON.stringify(await handlers.tool_call(event, { cwd: '/', hasUI: false })));
") || fail "the extension crashed on a failing event"
pi_expect "a failure blocks" '"block":true' "$out"
pi_expect "the failure names the guard" "heredoc-guard: the guard failed" "$out"
pi_expect "the failure names the first line" "boom" "$out"
if printf '%s' "$out" | grep -q 'second line'; then fail "only the first line of the error may be shown: $out"; fi

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION"; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi heredoc-guard$loaded"
