#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/stack-merge-guard.mjs"
CORE="$ROOT/smith-gh-pr/scripts/lib/stack-merge.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/stack-merge-guard.mjs does not exist"

SCRATCH="$(scratch_folder)" || fail "mktemp"
mkdir "$SCRATCH/bin" "$SCRATCH/repo"
# a stand-in gh: the head branch is feat/parent; the children are chosen by GH_CHILDREN (some, none, broken)
printf '#!/bin/sh\ncase "$GH_CHILDREN" in broken) exit 1 ;; esac\ncase "$2" in view) echo "{\\"headRefName\\":\\"feat/parent\\"}" ;; list) case "$GH_CHILDREN" in some) echo "[{\\"number\\":9}]" ;; *) echo "[]" ;; esac ;; esac\n' > "$SCRATCH/bin/gh"
chmod +x "$SCRATCH/bin/gh"
PATH="$SCRATCH/bin:$PATH"
export PATH
UI="{\"hasUI\":true,\"cwd\":\"$SCRATCH/repo\"}"
NO_UI="{\"hasUI\":false,\"cwd\":\"$SCRATCH/repo\"}"
MERGE='gh pr merge 5 --squash --delete-branch'

# §ask: an open PR is based on the branch that would be deleted
out=$(GH_CHILDREN=some pi_run "$EXTENSION" "$(pi_bash_event "$MERGE")" "$UI" true) || fail "crashed on a stacked merge"
[ "$(pi_field "$out" '.confirms.length')" = 1 ] || fail "one dialog is expected: $out"
pi_expect "the dialog title" "stack-merge-guard: confirm" "$(pi_field "$out" '.confirms[0].title')"
pi_expect "the dialog names the branch and the PR" "will delete 'feat/parent', but open PR(s) #9 are based on it" "$(pi_field "$out" '.confirms[0].message')"
pi_expect "a yes lets the call run" '"result":null' "$out"
pi_expect "registers tool_call" '"registered":["tool_call"]' "$out"

# §declined and §no-ui
out=$(GH_CHILDREN=some pi_run "$EXTENSION" "$(pi_bash_event "$MERGE")" "$UI" false) || fail "crashed on a declined dialog"
[ "$(pi_field "$out" .result.reason)" = "stack-merge-guard: the command was not run: the user did not approve it." ] || fail "the declined reason is wrong: $out"
out=$(GH_CHILDREN=some pi_run "$EXTENSION" "$(pi_bash_event "$MERGE")" "$NO_UI") || fail "crashed without a UI"
[ "$(pi_field "$out" .result.block)" = true ] || fail "without a UI the merge must be blocked: $out"
[ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "no dialog may be tried: $out"
pi_expect "no dialog exists" "No dialog is available to ask the user, so the command was not run." "$(pi_field "$out" .result.reason)"

# an unverifiable state asks too
out=$(GH_CHILDREN=broken pi_run "$EXTENSION" "$(pi_bash_event "$MERGE")" "$UI" true) || fail "crashed on an unverifiable state"
pi_expect "the dialog says it could not verify" "Could not verify the head branch of 5" "$(pi_field "$out" '.confirms[0].message')"

# §fails-closed
out=$(GH_CHILDREN=some pi_run "$EXTENSION" "$(pi_bash_event "$MERGE")" "$UI" throw) || fail "crashed on a failing dialog"
pi_expect "a failing dialog blocks" '"block":true' "$out"
pi_expect "and names the guard" "stack-merge-guard: the guard failed" "$out"

# §spared
for command in 'gh pr merge 5 --squash' 'gh pr view 5' 'ls -la'; do
  out=$(GH_CHILDREN=some pi_run "$EXTENSION" "$(pi_bash_event "$command")" "$UI") || fail "crashed on $command"
  pi_expect "no dialog for $command" '"result":null' "$out"
  [ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "no dialog for $command: $out"
done
out=$(GH_CHILDREN=none pi_run "$EXTENSION" "$(pi_bash_event "$MERGE")" "$UI") || fail "crashed on a merge without children"
pi_expect "no children: runs" '"result":null' "$out"
out=$(GH_CHILDREN=some pi_run "$EXTENSION" '{"toolName":"read","input":{"path":"/x"}}' "$UI") || fail "crashed on read"
pi_expect "another tool runs" '"result":null' "$out"

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION"; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi stack-merge-guard$loaded"
