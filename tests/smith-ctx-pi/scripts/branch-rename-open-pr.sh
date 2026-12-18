#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/branch-rename-open-pr.mjs"
CORE="$ROOT/smith-git/scripts/lib/branch-rename.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/branch-rename-open-pr.mjs does not exist"

SCRATCH="$(scratch_folder)" || fail "mktemp"
git init -q -b feat/work "$SCRATCH/repo" && git -C "$SCRATCH/repo" -c user.email=a@b.c -c user.name=x commit -q --allow-empty -m init
# a stand-in gh whose answer the test chooses: open (one PR), none, or broken
mkdir "$SCRATCH/bin"
printf '#!/bin/sh\ncase "$GH_ANSWER" in open) echo "[{\\"number\\":7}]" ;; none) echo "[]" ;; *) exit 1 ;; esac\n' > "$SCRATCH/bin/gh"
chmod +x "$SCRATCH/bin/gh"
PATH="$SCRATCH/bin:$PATH"
export PATH

UI="{\"hasUI\":true,\"cwd\":\"$SCRATCH/repo\"}"
NO_UI="{\"hasUI\":false,\"cwd\":\"$SCRATCH/repo\"}"
RENAME='git branch -m feat/new-name'

# §block: a branch with an open pull request
out=$(GH_ANSWER=open pi_run "$EXTENSION" "$(pi_bash_event "$RENAME")" "$UI") || fail "crashed on an open PR"
[ "$(pi_field "$out" .result.block)" = true ] || fail "a rename with an open PR must be blocked: $out"
pi_expect "the reason names the PR" "would CLOSE its open PR (#7)" "$(pi_field "$out" .result.reason)"
[ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "a block opens no dialog: $out"
[ "$(pi_field "$out" '.notices[0].message')" = "branch-rename-open-pr blocked: rename of 'feat/work', which has an open PR" ] || fail "the notify line is wrong: $out"

# §spared: no open PR, another git command, another tool
out=$(GH_ANSWER=none pi_run "$EXTENSION" "$(pi_bash_event "$RENAME")" "$UI") || fail "crashed on no PR"
pi_expect "no PR: runs" '"result":null' "$out"
out=$(GH_ANSWER=open pi_run "$EXTENSION" "$(pi_bash_event 'git branch -a')" "$UI") || fail "crashed on a listing"
pi_expect "a listing runs" '"result":null' "$out"
out=$(GH_ANSWER=open pi_run "$EXTENSION" '{"toolName":"read","input":{"path":"/x"}}' "$UI") || fail "crashed on read"
pi_expect "another tool runs" '"result":null' "$out"

# §ask: the state cannot be verified
out=$(GH_ANSWER=broken pi_run "$EXTENSION" "$(pi_bash_event "$RENAME")" "$UI" true) || fail "crashed on an unverifiable state"
[ "$(pi_field "$out" '.confirms.length')" = 1 ] || fail "one dialog is expected: $out"
pi_expect "the dialog title" "branch-rename-open-pr: confirm" "$(pi_field "$out" '.confirms[0].title')"
pi_expect "the dialog says what could not be verified" "Could not verify open-PR state for branch 'feat/work'" "$(pi_field "$out" '.confirms[0].message')"
pi_expect "a yes lets the call run" '"result":null' "$out"
out=$(GH_ANSWER=broken pi_run "$EXTENSION" "$(pi_bash_event "$RENAME")" "$UI" false) || fail "crashed on a declined dialog"
[ "$(pi_field "$out" .result.block)" = true ] || fail "a no must block: $out"
[ "$(pi_field "$out" .result.reason)" = "branch-rename-open-pr: the command was not run: the user did not approve it." ] || fail "the declined reason is wrong: $out"
out=$(GH_ANSWER=broken pi_run "$EXTENSION" "$(pi_bash_event "$RENAME")" "$UI" throw) || fail "crashed on a failing dialog"
pi_expect "a failing dialog blocks" '"block":true' "$out"
pi_expect "and names the guard" "branch-rename-open-pr: the guard failed" "$out"

# §no-ui: nothing can ask, so the call does not run
out=$(GH_ANSWER=broken pi_run "$EXTENSION" "$(pi_bash_event "$RENAME")" "$NO_UI") || fail "crashed without a UI"
[ "$(pi_field "$out" .result.block)" = true ] || fail "without a UI an unverifiable rename must be blocked: $out"
[ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "no dialog may be tried: $out"
pi_expect "the reason says no dialog exists" "No dialog is available to ask the user, so the command was not run." "$(pi_field "$out" .result.reason)"

# §wrappers: a rename behind a wrapper is seen
for command in 'env X=1 git branch -m feat/new-name' 'timeout 5 git branch -m feat/new-name' 'timeout -s KILL 5 git branch -m feat/new-name' 'exec git branch -m feat/new-name'; do
  out=$(GH_ANSWER=open pi_run "$EXTENSION" "$(pi_bash_event "$command")" "$UI") || fail "crashed on $command"
  [ "$(pi_field "$out" .result.block)" = true ] || fail "$command must be blocked: $out"
done

# §repository: the repository the command names is judged, and gh runs in its top level
mkdir "$SCRATCH/pr-bin" "$SCRATCH/plain"
printf '#!/bin/sh\ncase "$(pwd -P)" in */prs|*/prs/.git) echo "[{\\"number\\":9}]" ;; *) echo "[]" ;; esac\n' > "$SCRATCH/pr-bin/gh"
chmod +x "$SCRATCH/pr-bin/gh"
git init -q -b topic "$SCRATCH/prs" && git -C "$SCRATCH/prs" -c user.email=a@b.c -c user.name=x commit -q --allow-empty -m init
git init -q -b topic "$SCRATCH/clean" && git -C "$SCRATCH/clean" -c user.email=a@b.c -c user.name=x commit -q --allow-empty -m init
in_folder() { printf '{"hasUI":true,"cwd":"%s"}' "$1"; }
PATH="$SCRATCH/pr-bin:$PATH"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "git -C $SCRATCH/prs branch -m feat/new-name")" "$(in_folder "$SCRATCH/clean")") || fail "crashed on -C"
[ "$(pi_field "$out" .result.block)" = true ] || fail "-C naming the repository with an open PR must be blocked: $out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "git -C $SCRATCH/clean branch -m feat/new-name")" "$(in_folder "$SCRATCH/prs")") || fail "crashed on -C to a clean repository"
pi_expect "-C naming a repository without a PR runs" '"result":null' "$out"
[ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "-C naming a repository without a PR must not ask: $out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "git --work-tree=$SCRATCH/clean branch -m feat/new-name")" "$(in_folder "$SCRATCH/prs")") || fail "crashed on --work-tree"
[ "$(pi_field "$out" .result.block)" = true ] || fail "--work-tree must not move the PR lookup: $out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "git --work-tree=$SCRATCH/prs branch -m feat/new-name")" "$(in_folder "$SCRATCH/clean")") || fail "crashed on --work-tree to a folder with a PR"
pi_expect "--work-tree naming a folder with a PR does not move the lookup to it" '"result":null' "$out"
[ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "--work-tree must not make it ask: $out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "git --git-dir=$SCRATCH/prs/.git branch -m feat/new-name")" "$(in_folder "$SCRATCH/clean")") || fail "crashed on --git-dir"
[ "$(pi_field "$out" .result.block)" = true ] || fail "--git-dir alone names the repository whose PR is looked up: $out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "git -C clean -C ../prs branch -m feat/new-name")" "$(in_folder "$SCRATCH")") || fail "crashed on two -C"
[ "$(pi_field "$out" .result.block)" = true ] || fail "two -C options must apply in order: $out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "git -C $SCRATCH/missing branch -m feat/new-name")" "$(in_folder "$SCRATCH/clean")" true) || fail "crashed on a missing -C folder"
[ "$(pi_field "$out" '.confirms.length')" = 1 ] || fail "a -C folder that does not exist cannot be verified, so it asks: $out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "git -C $SCRATCH/plain branch -m feat/new-name")" "$(in_folder "$SCRATCH/clean")" true) || fail "crashed on a -C folder that is no repository"
[ "$(pi_field "$out" '.confirms.length')" = 1 ] || fail "a -C folder that is no repository cannot be verified, so it asks: $out"

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION"; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi branch-rename-open-pr$loaded"
