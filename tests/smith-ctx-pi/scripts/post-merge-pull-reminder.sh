#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/post-merge-pull-reminder.mjs"
CORE="$ROOT/smith-git/scripts/lib/post-merge.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/post-merge-pull-reminder.mjs does not exist"

# §append: a merge that runs at once
out=$(pi_tool_result "$EXTENSION" bash '{"command":"gh pr merge 5 --squash"}') || fail "crashed on a merge"
text=$(pi_field "$out" '.result.content[1].text')
pi_expect "the reminder opens as the hook's does" 'post-merge-pull-reminder: a `gh pr merge` just ran. If it merged, fast-forward-only pull the repository'"'"'s default branch in the primary checkout' "$text"
pi_expect "it gives the command" '`git switch «default-branch» && git pull --ff-only`' "$text"
pi_expect "it keeps the note on gh versions" 'Note: run from a worktree, `--delete-branch` on gh older than 2.99.0' "$text"
if printf '%s' "$text" | grep -qE 'ExitWorktree|isolation guard|Claude'; then fail "the pi reminder names a Claude Code tool: $text"; fi
[ "$(pi_field "$out" '.result.content[0].text')" = done ] || fail "the original text must stay first: $out"
out=$(pi_tool_result "$EXTENSION" bash '{"command":"gh -R o/r pr merge 7"}') || fail "crashed on a merge with -R"
pi_expect "a merge with -R" "post-merge-pull-reminder:" "$(pi_field "$out" '.result.content[1].text')"

# §spared: a deferred merge, help, other commands, another tool, a merge that failed
for case in 'bash|{"command":"gh pr merge 5 --auto"}' 'bash|{"command":"gh pr merge --help"}' 'bash|{"command":"ls"}' 'bash|{"command":"gh pr view 5"}' 'read|{"path":"/x"}'; do
  tool=${case%%|*}; input=${case#*|}
  out=$(pi_tool_result "$EXTENSION" "$tool" "$input") || fail "crashed on $case"
  [ "$(pi_field "$out" .result)" = null ] || fail "no reminder for $case: $out"
done
out=$(pi_tool_result "$EXTENSION" bash '{"command":"gh pr merge 5 --squash"}' '{}' error) || fail "crashed on a failed merge"
[ "$(pi_field "$out" .result)" = null ] || fail "a merge that failed gets no reminder: $out"

# §failure
pi_check_advisory_failure "$EXTENSION" post-merge-pull-reminder bash

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION" tool_result; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi post-merge-pull-reminder$loaded"
