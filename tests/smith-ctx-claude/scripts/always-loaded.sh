#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
SCRIPT="$ROOT/smith-ctx-claude/scripts/always-loaded.mjs"
HOOKS="$ROOT/smith-ctx-claude/hooks.json"
. "$ROOT/tools/test/helpers/scratch.sh"
COMMAND_FILE="$(scratch_file)" || { echo "FAIL: setup: mktemp"; exit 1; }
CAP=10000
fail() { echo "FAIL: $1"; exit 1; }
[ -f "$SCRIPT" ] || fail "smith-ctx-claude/scripts/always-loaded.mjs does not exist"

matcher_of() { jq -r --arg event "$1" --arg file "$2" '.hooks[$event][] | select(any(.hooks[]; .command | endswith("always-loaded.mjs\" " + $file))) | .matcher' "$HOOKS"; }
run_registered() { jq -r --arg event "$1" --arg file "$2" '.hooks[$event][].hooks[].command | select(endswith("always-loaded.mjs\" " + $file))' "$HOOKS" > "$COMMAND_FILE" && printf '{"hook_event_name":"%s"}' "$1" | (cd / && CLAUDE_PLUGIN_ROOT="$ROOT" sh "$COMMAND_FILE"); }
deliver() { printf '{"hook_event_name":"%s"}' "$2" | node "$SCRIPT" "$1"; }

# §always-loaded-files: the handlers deliver AGENTS.md and each file its "Always loaded" line names
expected="$( { echo AGENTS.md; grep '^\*\*Always loaded:\*\*' "$ROOT/AGENTS.md" | grep -o 'smith-[a-z-]*/SKILL\.md'; } | sort)"
[ "$(printf '%s\n' "$expected" | wc -l | tr -d ' ')" -gt 1 ] || fail "the Always loaded line of AGENTS.md was not read"
for event in SessionStart SubagentStart; do
  registered="$(jq -r --arg event "$event" '.hooks[$event][].hooks[].command | select(contains("always-loaded.mjs"))' "$HOOKS" | sed 's/.* //' | sort)"
  [ "$registered" = "$expected" ] || fail "$event does not deliver exactly the always-loaded files, it delivers: $registered"
  case "$event" in
    SessionStart) wanted="startup|clear|compact" ;;
    SubagentStart) wanted="^(?!(Explore|Plan|web-fetch|fork)\$)" ;;
  esac
  for file in $expected; do
    matcher="$(matcher_of "$event" "$file")"
    [ "$matcher" = "$wanted" ] || fail "$file has the matcher $matcher on $event"
  done
done

# §whole-file: each file arrives whole, under the event that asked, below the cap of one hook output
for event in SessionStart SubagentStart; do
  for file in $expected; do
    out="$(run_registered "$event" "$file")" || fail "$file was not delivered on $event"
    [ "$(printf '%s' "$out" | jq -r '.hookSpecificOutput.hookEventName')" = "$event" ] || fail "$file names another event than $event"
    printf '%s' "$out" | jq -e --rawfile text "$ROOT/$file" '.hookSpecificOutput.additionalContext | endswith($text)' > /dev/null || fail "$file did not arrive whole"
    printf '%s' "$out" | jq -e --arg file "$ROOT/$file" '.hookSpecificOutput.additionalContext | split("\n")[0] | contains($file)' > /dev/null || fail "the first line does not name the full path of $file"
    length="$(printf '%s' "$out" | jq '.hookSpecificOutput.additionalContext | length')"
    [ "$length" -le "$CAP" ] || fail "$file has $length characters with its first line, over the $CAP that Claude Code passes on; shorten it"
  done
done

# §unlisted-file: a file outside the list is refused, naming it
if out="$(deliver README.md SessionStart 2>&1)"; then fail "README.md is not always loaded and was delivered"; fi
case "$out" in *README.md*) ;; *) fail "the refusal does not name README.md: $out" ;; esac

echo "PASS: always-loaded.mjs (Claude Code)"
