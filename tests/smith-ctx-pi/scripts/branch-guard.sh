#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/branch-guard.mjs"
CORE="$ROOT/smith-git/scripts/lib/branch-edit.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/branch-guard.mjs does not exist"

SCRATCH="$(scratch_folder)" || fail "mktemp"
GIT="git -c user.email=a@b.c -c user.name=x"
mkdir "$SCRATCH/on-main" "$SCRATCH/on-feature"
git init -q -b main "$SCRATCH/on-main" && $GIT -C "$SCRATCH/on-main" commit -q --allow-empty -m init
git init -q -b feat/work "$SCRATCH/on-feature" && $GIT -C "$SCRATCH/on-feature" commit -q --allow-empty -m init
printf 'ignored.txt\n' > "$SCRATCH/on-main/.gitignore"

event() { node -e 'console.log(JSON.stringify({ toolName: process.argv[1], toolCallId: "t1", input: JSON.parse(process.argv[2]) }))' "$1" "$2"; }
UI() { printf '{"hasUI":true,"cwd":"%s"}' "$1"; }
NO_UI() { printf '{"hasUI":false,"cwd":"%s"}' "$1"; }

# §block: an edit or a write on the default branch
for tool in write edit; do
  out=$(pi_run "$EXTENSION" "$(event $tool "{\"path\":\"$SCRATCH/on-main/a.txt\"}")" "$(UI "$SCRATCH/on-main")") || fail "$tool: the extension crashed"
  [ "$(pi_field "$out" .result.block)" = true ] || fail "$tool on main must be blocked: $out"
  pi_expect "$tool: the reason names the branch" "Blocked: edit on protected branch 'main'" "$(pi_field "$out" .result.reason)"
  pi_expect "$tool: the reason says how to branch" 'git switch -c «type»/«description»' "$(pi_field "$out" .result.reason)"
  pi_expect "$tool: registers tool_call" '"registered":["tool_call"]' "$out"
done

# a relative path is read against the working directory of pi
out=$(pi_run "$EXTENSION" "$(event write '{"path":"sub/a.txt"}')" "$(UI "$SCRATCH/on-main")") || fail "relative: crashed"
[ "$(pi_field "$out" .result.block)" = true ] || fail "a relative path on main must be blocked: $out"

# §without-dialog and §notify
[ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "no dialog may open: $out"
[ "$(pi_field "$out" '.notices[0].message')" = "branch-guard blocked: edit on protected branch 'main'" ] || fail "the notify line is wrong: $out"
[ "$(pi_field "$out" '.notices[0].level')" = warning ] || fail "the notify level must be warning: $out"
out=$(pi_run "$EXTENSION" "$(event write "{\"path\":\"$SCRATCH/on-main/a.txt\"}")" "$(NO_UI "$SCRATCH/on-main")") || fail "no UI: crashed"
[ "$(pi_field "$out" .result.block)" = true ] || fail "without a UI the edit must be blocked: $out"
[ "$(pi_field "$out" '.notices.length')" = 0 ] || fail "without a UI nothing is notified: $out"

# §no-harness-words: the pi reason names neither EnterWorktree nor an opt-out file
if printf '%s' "$out" | grep -qE 'EnterWorktree|opt-out'; then fail "the pi reason must not name a Claude Code tool or file: $out"; fi

# §spared
for case in \
  "write|{\"path\":\"$SCRATCH/on-feature/a.txt\"}|$SCRATCH/on-feature" \
  "write|{\"path\":\"$SCRATCH/on-main/ignored.txt\"}|$SCRATCH/on-main" \
  "write|{\"path\":\"/nonexistent-folder/a.txt\"}|$SCRATCH/on-main" \
  "write|{}|$SCRATCH/on-main" \
  "read|{\"path\":\"$SCRATCH/on-main/a.txt\"}|$SCRATCH/on-main" \
  "bash|{\"command\":\"echo hi > $SCRATCH/on-main/a.txt\"}|$SCRATCH/on-main"; do
  tool=${case%%|*}; rest=${case#*|}; input=${rest%|*}; cwd=${rest##*|}
  out=$(pi_run "$EXTENSION" "$(event "$tool" "$input")" "$(UI "$cwd")") || fail "crashed on $case"
  pi_expect "no block for $case" '"result":null' "$out"
  [ "$(pi_field "$out" '.notices.length')" = 0 ] || fail "no notify for $case: $out"
done

# §fails-closed
out=$(node --input-type=module -e "
  import register from '$EXTENSION';
  const handlers = {};
  register({ on: (name, handler) => { handlers[name] = handler; } });
  const event = { toolName: 'write', get input() { throw new Error('boom\nsecond line'); } };
  console.log(JSON.stringify(await handlers.tool_call(event, { cwd: '/', hasUI: false })));
") || fail "the extension crashed on a failing event"
pi_expect "a failure blocks" '"block":true' "$out"
pi_expect "the failure names the guard" "branch-guard: the guard failed" "$out"
pi_expect "the failure names the first line of the error" "boom" "$out"
if printf '%s' "$out" | grep -q 'second line'; then fail "only the first line of the error may be shown: $out"; fi

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION"; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi branch-guard$loaded"
