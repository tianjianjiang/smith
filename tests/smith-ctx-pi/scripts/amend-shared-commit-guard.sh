#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/amend-shared-commit-guard.mjs"
CORE="$ROOT/smith-git/scripts/lib/amend-shared.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/amend-shared-commit-guard.mjs does not exist"

SCRATCH="$(scratch_folder)" || fail "mktemp"
GIT="git -c user.email=a@b.c -c user.name=x"
mkdir "$SCRATCH/shared" "$SCRATCH/alone"
git init -q -b feat/child "$SCRATCH/shared" && $GIT -C "$SCRATCH/shared" commit -q --allow-empty -m init && git -C "$SCRATCH/shared" branch feat/parent
git init -q -b feat/work "$SCRATCH/alone" && $GIT -C "$SCRATCH/alone" commit -q --allow-empty -m init
UI() { printf '{"hasUI":true,"cwd":"%s"}' "$1"; }
NO_UI() { printf '{"hasUI":false,"cwd":"%s"}' "$1"; }
AMEND='git commit --amend --no-edit'

# §ask: the amended commit is also the tip of another branch
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$AMEND")" "$(UI "$SCRATCH/shared")" true) || fail "crashed on a shared amend"
[ "$(pi_field "$out" '.confirms.length')" = 1 ] || fail "one dialog is expected: $out"
pi_expect "the dialog title" "amend-shared-commit-guard: confirm" "$(pi_field "$out" '.confirms[0].title')"
pi_expect "the dialog names the other branch" "'feat/parent' also points at the same commit" "$(pi_field "$out" '.confirms[0].message')"
pi_expect "a yes lets the call run" '"result":null' "$out"
pi_expect "registers tool_call" '"registered":["tool_call"]' "$out"

# §declined
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$AMEND")" "$(UI "$SCRATCH/shared")" false) || fail "crashed on a declined dialog"
[ "$(pi_field "$out" .result.reason)" = "amend-shared-commit-guard: the command was not run: the user did not approve it." ] || fail "the declined reason is wrong: $out"
[ "$(pi_field "$out" .result.block)" = true ] || fail "a no must block: $out"

# §no-ui
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$AMEND")" "$(NO_UI "$SCRATCH/shared")") || fail "crashed without a UI"
[ "$(pi_field "$out" .result.block)" = true ] || fail "without a UI the amend must be blocked: $out"
[ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "no dialog may be tried: $out"
pi_expect "no dialog exists" "No dialog is available to ask the user, so the command was not run." "$(pi_field "$out" .result.reason)"

# §fails-closed: a failing dialog blocks
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$AMEND")" "$(UI "$SCRATCH/shared")" throw) || fail "crashed on a failing dialog"
pi_expect "a failing dialog blocks" '"block":true' "$out"
pi_expect "and names the guard" "amend-shared-commit-guard: the guard failed" "$out"

# §spared
for case in "alone|$AMEND" "shared|git commit -m x" "shared|git status" "shared|git commit --no-amend -m x"; do
  repo=${case%%|*}; command=${case#*|}
  out=$(pi_run "$EXTENSION" "$(pi_bash_event "$command")" "$(UI "$SCRATCH/$repo")") || fail "crashed on $case"
  pi_expect "no dialog for $case" '"result":null' "$out"
  [ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "no dialog for $case: $out"
done
out=$(pi_run "$EXTENSION" '{"toolName":"read","input":{"path":"/x"}}' "$(UI "$SCRATCH/shared")") || fail "crashed on read"
pi_expect "another tool runs" '"result":null' "$out"

# the working directory is pi's, not the process's
out=$(cd "$SCRATCH/alone" && pi_run "$EXTENSION" "$(pi_bash_event "$AMEND")" "$(UI "$SCRATCH/shared")" true) || fail "crashed with another process directory"
[ "$(pi_field "$out" '.confirms.length')" = 1 ] || fail "the check must use ctx.cwd, not the process directory: $out"

# §repository: the repository the command names is judged, not pi's folder
mkdir "$SCRATCH/plain"
asks() {
  out=$(pi_run "$EXTENSION" "$(pi_bash_event "$3")" "$(UI "$2")" true) || fail "$1: crashed"
  [ "$(pi_field "$out" '.confirms.length')" = 1 ] || fail "$1: one dialog is expected: $out"
}
spared() {
  out=$(pi_run "$EXTENSION" "$(pi_bash_event "$3")" "$(UI "$2")") || fail "$1: crashed"
  [ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "$1: no dialog is expected: $out"
}
asks "-C names a shared repository" "$SCRATCH/alone" "git -C $SCRATCH/shared commit --amend --no-edit"
spared "-C names an unshared repository" "$SCRATCH/shared" "git -C $SCRATCH/alone commit --amend --no-edit"
asks "the last of two -C options decides" "$SCRATCH" "git -C alone -C ../shared commit --amend --no-edit"
spared "the last of two -C options decides (unshared)" "$SCRATCH" "git -C shared -C ../alone commit --amend --no-edit"
asks "--git-dir and --work-tree name a shared repository" "$SCRATCH/alone" "git --git-dir=$SCRATCH/shared/.git --work-tree=$SCRATCH/shared commit --amend --no-edit"
asks "a -C path that does not exist cannot be verified" "$SCRATCH/alone" "git -C $SCRATCH/missing commit --amend --no-edit"
asks "a -C path that is not a repository cannot be verified" "$SCRATCH/alone" "git -C $SCRATCH/plain commit --amend --no-edit"
asks "timeout is looked through" "$SCRATCH/shared" "timeout 5 git commit --amend --no-edit"
asks "exec is looked through" "$SCRATCH/shared" "exec git commit --amend --no-edit"
asks "timeout with a signal option and -C is looked through" "$SCRATCH/alone" "timeout -s KILL 5 git -C $SCRATCH/shared commit --amend --no-edit"

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION"; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi amend-shared-commit-guard$loaded"
