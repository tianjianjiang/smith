#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../../tools/test/helpers/scratch.sh"
ROOT="$HERE/../../../.."
MODULE="$ROOT/smith-git/scripts/lib/shell-scan.mjs"
CLAUDE_HOOKS="$ROOT/smith-ctx-claude/scripts"

fail() { echo "FAIL: $1"; exit 1; }
TMPD="$(scratch_folder)" || fail "mktemp"

# the module sits beside the tokenizer it builds on and exports what the callers use
[ -f "$MODULE" ] || fail "smith-git/scripts/lib/shell-scan.mjs does not exist"
[ ! -e "$ROOT/smith-ctx-claude/scripts/lib/shell-scan.mjs" ] || fail "smith-ctx-claude/scripts/lib/shell-scan.mjs must be gone: one copy only"
exports=$(node --input-type=module -e "
  import * as scan from '$MODULE';
  console.log(['commandReadings', 'invocationsOf', 'scansUnderEitherShellReading', 'simpleCommands'].filter((name) => typeof scan[name] === 'function').join(','));
") || fail "the module does not load"
[ "$exports" = "commandReadings,invocationsOf,scansUnderEitherShellReading,simpleCommands" ] || fail "missing exports: $exports"

# each Claude Code hook that uses it still denies a must-deny call, from its registered path
printf '{"x":1}\n' > "$TMPD/transcript.jsonl"
bash_call() { node -e 'console.log(JSON.stringify({session_id:"s",cwd:"/",tool_name:"Bash",transcript_path:process.argv[2],tool_input:{command:process.argv[1]}}))' "$1" "$TMPD/transcript.jsonl"; }

ERASER=r; out=$(bash_call "${ERASER}m -rf x" | node "$CLAUDE_HOOKS/erase-guard.mjs" 2>&1) || fail "erase-guard crashed"
printf '%s' "$out" | grep -q '"permissionDecision":"deny"' || fail "erase-guard no longer denies an erasing command: $out"

out=$(bash_call 'git commit -m x' | bash "$CLAUDE_HOOKS/attribution-guard.sh" 2>&1); status=$?
[ "$status" = 2 ] || fail "attribution-guard no longer blocks an unsigned commit (exit $status): $out"
printf '%s' "$out" | grep -qF 'git commit blocked: it does not match a declared write signature' || fail "attribution-guard must refuse with its own text, not fail: $out"
if printf '%s' "$out" | grep -qF 'the guard failed'; then fail "attribution-guard failed instead of refusing: $out"; fi

out=$(bash_call 'git commit -m x' | node "$CLAUDE_HOOKS/skill-load-gate.mjs" 2>&1) || fail "skill-load-gate crashed"
printf '%s' "$out" | grep -q '"permissionDecision":"deny"' || fail "skill-load-gate no longer denies a governed commit: $out"

echo "PASS: shell-scan"
