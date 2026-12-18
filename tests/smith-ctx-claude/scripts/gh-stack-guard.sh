#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
HOOK="$HERE/../../../smith-ctx-claude/scripts/gh-stack-guard.mjs"

SHIM="$(scratch_folder)"
fail() { echo "FAIL: $1"; exit 1; }

cat > "$SHIM/gh" <<'EOF'
#!/bin/sh
case "$*" in
  *"extension list"*)
    [ "${GH_STACK_INSTALLED:-0}" = "1" ] && printf 'gh stack\tgithub/gh-stack\tv0.1.0\n'
    ;;
  *) : ;;
esac
EOF
cat > "$SHIM/git" <<'EOF'
#!/bin/sh
[ "${GIT_NO_DEFAULT:-0}" = "1" ] && case "$*" in *symbolic-ref*|*"origin/HEAD"*) exit 1 ;; esac
case "$*" in
  *symbolic-ref*) echo "origin/${GIT_DEFAULT_BRANCH:-main}" ;;
  *"rev-parse --abbrev-ref origin/HEAD"*) echo "origin/${GIT_DEFAULT_BRANCH:-main}" ;;
  *) exit 0 ;;
esac
EOF
chmod +x "$SHIM/gh" "$SHIM/git"
export PATH="$SHIM:$PATH"

GIT_ONLY="$(scratch_folder)"
cp "$SHIM/git" "$GIT_ONLY/git"
chmod +x "$GIT_ONLY/git"
NODE="$(command -v node)"

run() { printf '%s' "$2" | node "$HOOK"; }
advises() {
  out=$(run "$1" "$2") || fail "$1: hook crashed"
  echo "$out" | grep -q 'gh-stack-guard' || fail "$1: expected advisory, got: $out"
  ! echo "$out" | grep -q 'permissionDecision' || fail "$1: an advisory must not be a permission request, got: $out"
}
silent() {
  out=$(run "$1" "$2") || fail "$1: hook crashed"
  [ -z "$out" ] || fail "$1: expected silent, got: $out"
}
asks() {
  out=$(run "$1" "$2") || fail "$1: hook crashed"
  echo "$out" | grep -q '"permissionDecision":"ask"' || fail "$1: expected ask, got: $out"
  echo "$out" | grep -q 'gh stack checkout' || fail "$1: ask reason lacks recovery, got: $out"
}

GH_STACK_INSTALLED=1 advises "gh pr create with non-default base advises" \
  '{"tool_name":"Bash","tool_input":{"command":"gh pr create --base feature-x --head child"}}'
GH_STACK_INSTALLED=1 advises "gh pr create --base=form advises" \
  '{"tool_name":"Bash","tool_input":{"command":"gh pr create --base=feature-x"}}'
GH_STACK_INSTALLED=1 asks "git rebase --onto asks" \
  '{"tool_name":"Bash","tool_input":{"command":"git rebase --onto origin/main feat/parent feat/child"}}'
GH_STACK_INSTALLED=1 asks "detached checkout chained to quiet rebase --onto asks" \
  '{"tool_name":"Bash","tool_input":{"command":"git checkout -q --detach 8c02f7a947 && git rebase -q --onto origin/develop 020c650a54 && git rev-parse HEAD"}}'
GH_STACK_INSTALLED=1 asks "raw-SHA force-with-lease refspec push asks" \
  '{"tool_name":"Bash","tool_input":{"command":"git push --force-with-lease=feat/child:7fd55948d4 origin 2e36e94c23:refs/heads/feat/child"}}'
GH_STACK_INSTALLED=1 asks "editing the repo-root tracking file asks" \
  '{"tool_name":"Bash","tool_input":{"command":"python3 /tmp/update.py /repo/.git/gh-stack"}}'
GH_STACK_INSTALLED=1 asks "editing a worktree tracking file asks" \
  '{"tool_name":"Bash","tool_input":{"command":"jq .stacks /repo/.git/worktrees/pr-1/gh-stack > /tmp/x && mv /tmp/x /repo/.git/worktrees/pr-1/gh-stack"}}'
GH_STACK_INSTALLED=1 advises "chained gh pr create advises" \
  '{"tool_name":"Bash","tool_input":{"command":"cd /repo && gh pr create --base feature-x"}}'
GH_STACK_INSTALLED=1 advises "gh pr create -B short base flag advises" \
  '{"tool_name":"Bash","tool_input":{"command":"gh pr create -B feature-x --head child"}}'
GH_STACK_INSTALLED=1 advises "env-prefixed gh pr create advises" \
  '{"tool_name":"Bash","tool_input":{"command":"GH_HOST=github.com gh pr create --base feature-x"}}'
GH_STACK_INSTALLED=1 asks "env-prefixed git rebase --onto asks" \
  '{"tool_name":"Bash","tool_input":{"command":"GIT_EDITOR=true git rebase --onto origin/main feat/parent feat/child"}}'
GH_STACK_INSTALLED=1 asks "git -C with quoted path containing spaces asks" \
  '{"tool_name":"Bash","tool_input":{"command":"git -C \"/repo with spaces\" rebase --onto origin/main feat/parent feat/child"}}'

GH_STACK_INSTALLED=1 asks "timeout before git rebase --onto asks" \
  '{"tool_name":"Bash","tool_input":{"command":"timeout 30 git rebase --onto origin/main feat/parent feat/child"}}'
GH_STACK_INSTALLED=1 asks "timeout with a signal option before git rebase --onto asks" \
  '{"tool_name":"Bash","tool_input":{"command":"timeout -s KILL 30 git rebase --onto origin/main feat/parent feat/child"}}'
GH_STACK_INSTALLED=1 asks "exec before git rebase --onto asks" \
  '{"tool_name":"Bash","tool_input":{"command":"exec git rebase --onto origin/main feat/parent feat/child"}}'
GH_STACK_INSTALLED=1 asks "nice and env before git rebase --onto ask" \
  '{"tool_name":"Bash","tool_input":{"command":"nice -n 5 env X=1 git rebase --onto origin/main feat/parent feat/child"}}'
GH_STACK_INSTALLED=1 asks "a qualified git path before rebase --onto asks" \
  '{"tool_name":"Bash","tool_input":{"command":"/usr/bin/git rebase --onto origin/main feat/parent feat/child"}}'
GH_STACK_INSTALLED=1 asks "timeout before a raw-SHA force-with-lease refspec push asks" \
  '{"tool_name":"Bash","tool_input":{"command":"timeout 30 git push --force-with-lease=feat/child:7fd55948d4 origin 2e36e94c23:refs/heads/feat/child"}}'
GH_STACK_INSTALLED=1 advises "timeout before gh pr create with a non-default base advises" \
  '{"tool_name":"Bash","tool_input":{"command":"timeout 30 gh pr create --base feature-x"}}'
GH_STACK_INSTALLED=1 silent "timeout before a rebase without --onto is silent" \
  '{"tool_name":"Bash","tool_input":{"command":"timeout 30 git rebase origin/main"}}'
GH_STACK_INSTALLED=1 silent "timeout before gh pr create with the default base is silent" \
  '{"tool_name":"Bash","tool_input":{"command":"timeout 30 gh pr create --base main"}}'

GH_STACK_INSTALLED=1 asks "a tracking-file path after the script of sh -c still asks" \
  '{"tool_name":"Bash","tool_input":{"command":"sh -c '"'"'cp notes \"$1\"'"'"' _ /repo/.git/gh-stack"}}'
GH_STACK_INSTALLED=1 asks "a redirect to the tracking file after sh -c still asks" \
  '{"tool_name":"Bash","tool_input":{"command":"sh -c '"'"'printf x'"'"' > /repo/.git/gh-stack"}}'
GH_STACK_INSTALLED=1 asks "a tracking-file write past the unwrap depth still asks" \
  '{"tool_name":"Bash","tool_input":{"command":"eval eval eval eval eval eval eval eval eval cp x /repo/.git/gh-stack"}}'

GH_STACK_INSTALLED=1 silent "base equal to default branch is not stacked" \
  '{"tool_name":"Bash","tool_input":{"command":"gh pr create --base main --head child"}}'
GH_STACK_INSTALLED=1 silent "gh pr create without base is silent" \
  '{"tool_name":"Bash","tool_input":{"command":"gh pr create --title x"}}'
GH_STACK_INSTALLED=1 silent "echoed gh pr create is not an invocation" \
  '{"tool_name":"Bash","tool_input":{"command":"echo gh pr create --base feature-x"}}'
GH_STACK_INSTALLED=1 silent "gh stack checkout then sync is silent" \
  '{"tool_name":"Bash","tool_input":{"command":"gh stack checkout 5031 && gh stack sync"}}'
GH_STACK_INSTALLED=1 silent "branch-name force-with-lease push is silent" \
  '{"tool_name":"Bash","tool_input":{"command":"git push --force-with-lease origin feat/child"}}'
GH_STACK_INSTALLED=0 silent "rebase --onto without the extension stays silent" \
  '{"tool_name":"Bash","tool_input":{"command":"git rebase --onto origin/main feat/parent feat/child"}}'
GH_STACK_INSTALLED=1 silent "unrelated command is silent" \
  '{"tool_name":"Bash","tool_input":{"command":"ls -la"}}'
GH_STACK_INSTALLED=1 silent "non-Bash tool is silent" \
  '{"tool_name":"Read","tool_input":{"file_path":"/x"}}'
GH_STACK_INSTALLED=1 GIT_NO_DEFAULT=1 silent "unresolvable default branch stays silent" \
  '{"tool_name":"Bash","tool_input":{"command":"gh pr create --base feature-x"}}'
unset GIT_NO_DEFAULT

GH_STACK_INSTALLED=0 silent "no native stack extension installed stays silent" \
  '{"tool_name":"Bash","tool_input":{"command":"gh pr create --base feature-x"}}'

out=$(printf '%s' '{"tool_name":"Bash","tool_input":{"command":"gh pr create --base feature-x"}}' \
  | PATH="$GIT_ONLY" "$NODE" "$HOOK") || fail "gh missing: hook crashed"
[ -z "$out" ] || fail "gh missing (ENOENT) should stay silent, got: $out"

# HI-5: input the shared reader rejects ends the hook with status 1 (a
# non-blocking error), with no decision on standard output.
unreadable() {
  out=$(run "$1" "$2" 2>"$SHIM/stderr"); status=$?
  [ "$status" = 1 ] || fail "$1: expected exit status 1, got $status"
  [ -z "$out" ] || fail "$1: expected no output, got: $out"
  [ "$(cat "$SHIM/stderr")" = "hook input unreadable: $3" ] ||
    fail "$1: standard error must name the reason, got: $(cat "$SHIM/stderr")"
}
unreadable "malformed input says why on standard error" 'not json' 'SyntaxError after reading 8 characters'
unreadable "empty input says why on standard error" '' 'SyntaxError after reading 0 characters'
unreadable "wrong-shape input says why on standard error" '[]' 'not a JSON object after reading 2 characters'

out=$(node "$HOOK" < "$SHIM" 2>"$SHIM/stderr"); status=$?
[ "$status" = 1 ] || fail "input that cannot be read: expected exit status 1, got $status"
[ -z "$out" ] || fail "input that cannot be read: expected no output, got: $out"
[ "$(cat "$SHIM/stderr")" = "hook input unreadable: EISDIR after reading 0 characters" ] ||
  fail "input that cannot be read must name the system error, got: $(cat "$SHIM/stderr")"

(printf 'not json' | node "$HOOK" 2>&1 >/dev/null; echo "$?" > "$SHIM/status") | true
[ "$(cat "$SHIM/status")" = 1 ] ||
  fail "unreadable input with nobody reading standard error must still exit 1, got: $(cat "$SHIM/status")"

echo "PASS: gh-stack-guard"
