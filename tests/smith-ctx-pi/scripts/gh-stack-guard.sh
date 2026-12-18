#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/gh-stack-guard.mjs"
CORE="$ROOT/smith-gh-pr/scripts/lib/gh-stack.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/gh-stack-guard.mjs does not exist"

SCRATCH="$(scratch_folder)" || fail "mktemp"
mkdir "$SCRATCH/bin" "$SCRATCH/installed" "$SCRATCH/absent"
git init -q -b main "$SCRATCH/repo"
# a stand-in gh whose extension list holds gh-stack, or does not
printf '#!/bin/sh\n[ "$1" = extension ] && echo "gh stack  github/gh-stack"\nexit 0\n' > "$SCRATCH/installed/gh"
printf '#!/bin/sh\n[ "$1" = extension ] && echo "gh other  someone/gh-other"\nexit 0\n' > "$SCRATCH/absent/gh"
chmod +x "$SCRATCH/installed/gh" "$SCRATCH/absent/gh"
UI="{\"hasUI\":true,\"cwd\":\"$SCRATCH/repo\"}"
NO_UI="{\"hasUI\":false,\"cwd\":\"$SCRATCH/repo\"}"
REBASE='git rebase --onto main feat/a feat/b'
PATH_BASE="$PATH"

# §ask: a hand-rolled stack rebase while the native extension is installed
PATH="$SCRATCH/installed:$PATH_BASE"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$REBASE")" "$UI" true) || fail "crashed on a hand-rolled rebase"
[ "$(pi_field "$out" '.confirms.length')" = 1 ] || fail "one dialog is expected: $out"
pi_expect "the dialog title" "gh-stack-guard: confirm" "$(pi_field "$out" '.confirms[0].title')"
pi_expect "the dialog says what is hand-rolled" "this command hand-rolls a stacked-PR rebase" "$(pi_field "$out" '.confirms[0].message')"
pi_expect "a yes lets the call run" '"result":null' "$out"
pi_expect "registers tool_call" '"registered":["tool_call","tool_result"]' "$out"
for command in 'git push --force-with-lease=feat/a:0123456789abcdef origin 0123456789abcdef:refs/heads/feat/a' 'echo x > .git/gh-stack'; do
  out=$(pi_run "$EXTENSION" "$(pi_bash_event "$command")" "$UI" true) || fail "crashed on $command"
  [ "$(pi_field "$out" '.confirms.length')" = 1 ] || fail "$command must be asked: $out"
done

# §wrappers: a hand-rolled rebase or push behind a wrapper is seen
for command in 'timeout 30 git rebase --onto main feat/a feat/b' 'timeout -s KILL 30 git rebase --onto main feat/a feat/b' 'exec git rebase --onto main feat/a feat/b' 'nice -n 5 env X=1 git rebase --onto main feat/a feat/b' 'timeout 30 git push --force-with-lease=feat/a:0123456789abcdef origin 0123456789abcdef:refs/heads/feat/a'; do
  out=$(pi_run "$EXTENSION" "$(pi_bash_event "$command")" "$UI" true) || fail "crashed on $command"
  [ "$(pi_field "$out" '.confirms.length')" = 1 ] || fail "$command must be asked: $out"
done
for command in 'timeout 30 git rebase main' 'timeout 30 git status'; do
  out=$(pi_run "$EXTENSION" "$(pi_bash_event "$command")" "$UI") || fail "crashed on $command"
  pi_expect "no dialog for $command" '"result":null' "$out"
  [ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "$command must not ask: $out"
done
for command in "sh -c 'cp notes \"\$1\"' _ /repo/.git/gh-stack" "sh -c 'printf x' > /repo/.git/gh-stack" 'eval eval eval eval eval eval eval eval eval cp x /repo/.git/gh-stack'; do
  out=$(pi_run "$EXTENSION" "$(pi_bash_event "$command")" "$UI" true) || fail "crashed on $command"
  [ "$(pi_field "$out" '.confirms.length')" = 1 ] || fail "$command must be asked: $out"
done

# §declined and §no-ui
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$REBASE")" "$UI" false) || fail "crashed on a declined dialog"
[ "$(pi_field "$out" .result.reason)" = "gh-stack-guard: the command was not run: the user did not approve it." ] || fail "the declined reason is wrong: $out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$REBASE")" "$NO_UI") || fail "crashed without a UI"
[ "$(pi_field "$out" .result.block)" = true ] || fail "without a UI the rebase must be blocked: $out"
[ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "no dialog may be tried: $out"
pi_expect "no dialog exists" "No dialog is available to ask the user, so the command was not run." "$(pi_field "$out" .result.reason)"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$REBASE")" "$UI" throw) || fail "crashed on a failing dialog"
pi_expect "a failing dialog blocks and names the guard" "gh-stack-guard: the guard failed" "$out"

# §spared: the suggestion for a non-default --base is not an ask; another command; another tool
for command in 'gh pr create --base feat/a' 'git status' 'ls'; do
  out=$(pi_run "$EXTENSION" "$(pi_bash_event "$command")" "$UI") || fail "crashed on $command"
  pi_expect "no dialog for $command" '"result":null' "$out"
  [ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "$command must not ask: $out"
done
out=$(pi_run "$EXTENSION" '{"toolName":"read","input":{"path":"/x"}}' "$UI") || fail "crashed on read"
pi_expect "another tool runs" '"result":null' "$out"

# §needs-the-extension: without gh stack the guard says nothing
PATH="$SCRATCH/absent:$PATH_BASE"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$REBASE")" "$UI") || fail "crashed without the extension"
pi_expect "without gh stack the rebase runs" '"result":null' "$out"
PATH="$PATH_BASE"

# §suggestion (tool_result): a stacked pull request made by hand, while the gh stack extension is installed
git -C "$SCRATCH/repo" symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
FIELDS="{\"cwd\":\"$SCRATCH/repo\"}"
PATH="$SCRATCH/installed:$PATH_BASE"
out=$(pi_tool_result "$EXTENSION" bash '{"command":"gh pr create --base feat/a"}' "$FIELDS") || fail "crashed on a stacked create"
text=$(pi_field "$out" '.result.content[1].text')
pi_expect "the suggestion of the hook" 'gh-stack-guard: this command hand-builds a stacked pull request (gh pr create with a non-default --base). Prefer `gh stack submit`' "$text"
[ "$(pi_field "$out" '.result.content[0].text')" = done ] || fail "the original text must stay first: $out"
for command in 'gh pr create' 'git status' 'git rebase --onto main a b'; do
  out=$(pi_tool_result "$EXTENSION" bash "$(node -e 'console.log(JSON.stringify({ command: process.argv[1] }))' "$command")" "$FIELDS") || fail "crashed on $command"
  [ "$(pi_field "$out" .result)" = null ] || fail "no suggestion for $command: $out"
done
PATH="$SCRATCH/absent:$PATH_BASE"
out=$(pi_tool_result "$EXTENSION" bash '{"command":"gh pr create --base feat/a"}' "$FIELDS") || fail "crashed without gh stack"
[ "$(pi_field "$out" .result)" = null ] || fail "without gh stack there is no suggestion: $out"
PATH="$PATH_BASE"
pi_check_advisory_failure "$EXTENSION" gh-stack-guard bash

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION"; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi gh-stack-guard$loaded"
