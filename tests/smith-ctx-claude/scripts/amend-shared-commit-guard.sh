#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
HOOK="$HERE/../../../smith-ctx-claude/scripts/amend-shared-commit-guard.mjs"

ORIG_PATH="$PATH"
SHIM="$(scratch_folder)"
fail() { echo "FAIL: $1"; exit 1; }
# HI-5: input the shared reader rejects ends the hook with status 1 (a
# non-blocking error), with the reader's note as the only output.
unreadable() {
  got=$(printf '%s' "$2" | node "$HOOK" 2>&1)
  status=$?
  [ "$status" = 1 ] || fail "$1: expected exit status 1, got $status"
  [ "$got" = "hook input unreadable: $3" ] || fail "$1: expected only the unreadable-input note, got: $got"
}

cat > "$SHIM/git" <<'EOF'
#!/bin/sh
case "$*" in
  *"rev-parse --abbrev-ref HEAD"*)
    [ "${GIT_REVPARSE_FAIL:-0}" = "1" ] && exit 1
    echo "${GIT_STUB_BRANCH:-feat/child}" ;;
  *"branch --points-at HEAD"*)
    [ "${GIT_POINTSAT_FAIL:-0}" = "1" ] && exit 1
    printf '%s\n' ${GIT_STUB_POINTS_AT:-${GIT_STUB_BRANCH:-feat/child}} ;;
  *) exit 0 ;;
esac
EOF
chmod +x "$SHIM/git"
export PATH="$SHIM:$PATH"

reset_stubs() {
  unset GIT_STUB_BRANCH GIT_STUB_POINTS_AT GIT_REVPARSE_FAIL GIT_POINTSAT_FAIL
}
assert_silent() {
  out=$(printf '%s' "$2" | node "$HOOK") || { reset_stubs; fail "$1: hook crashed"; }
  reset_stubs
  [ -z "$out" ] || fail "$1: expected silent allow, got: $out"
}
assert_asks() {
  out=$(printf '%s' "$2" | node "$HOOK") || { reset_stubs; fail "$1: hook crashed"; }
  reset_stubs
  echo "$out" | grep -q '"permissionDecision":"ask"' || fail "$1: expected ask, got: $out"
}
assert_reason_includes() {
  out=$(printf '%s' "$2" | node "$HOOK") || { reset_stubs; fail "$1: hook crashed"; }
  reset_stubs
  echo "$out" | grep -q "$3" || fail "$1: expected reason to include '$3', got: $out"
}

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_asks \
  "amend on branch with no own commits (shared HEAD) asks" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --amend"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_reason_includes \
  "reason names the other branch" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --amend"}}' \
  "feat/parent"

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_reason_includes \
  "single shared branch uses singular verb agreement" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --amend"}}' \
  "'feat/parent' also points at"

out=$(printf '%s' '{"tool_name":"Bash","tool_input":{"command":"git commit --amend"}}' | GIT_STUB_POINTS_AT="feat/child feat/parent" node "$HOOK") || fail "shared reason: hook crashed"
echo "$out" | grep -q 'git log --oneline -2' || fail "shared reason: expected the git log advice, got: $out"
if echo "$out" | grep -q '[a-z]_[a-z]*_[a-z]'; then fail "shared reason names a memory: $out"; fi

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child" assert_silent \
  "amend on branch with its own commit (HEAD unique) allowed" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --amend"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child" assert_silent \
  "commit without --amend allowed" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit -m wip"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_silent \
  "unrelated command allowed even with shared HEAD" \
  '{"tool_name":"Bash","tool_input":{"command":"git status"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_asks \
  "git -C prefix before commit --amend does not defeat detection" \
  '{"tool_name":"Bash","tool_input":{"command":"git -C /repo commit --amend"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_asks \
  "amend with --no-edit still detected" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --amend --no-edit"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_silent \
  "a later --no-amend overrides an earlier --amend (git last-flag-wins)" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --amend --no-amend --allow-empty -m x"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_asks \
  "a later --amend overrides an earlier --no-amend (git last-flag-wins)" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --no-amend --amend"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_asks \
  "the unambiguous abbreviation --am is detected as --amend" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --am"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_asks \
  "the unambiguous abbreviation --amen is detected as --amend" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --amen"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_silent \
  "the ambiguous prefix --a is not treated as --amend" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --a"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_silent \
  "the unambiguous abbreviation --no-am overrides --amend (git last-flag-wins)" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --amend --no-am --allow-empty -m x"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_asks \
  "a commit message literally reading --no-amend is not misread as the real flag (real --amend still detected)" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --amend -m \"--no-amend\""}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_silent \
  "a commit message literally reading --amend is not misread as the real flag (no real amend, stays silent)" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit -m \"--amend\""}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_asks \
  "amend wrapped in sh -c still detected" \
  '{"tool_name":"Bash","tool_input":{"command":"sh -c \"git commit --amend\""}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_asks \
  "a paren-wrapped amend with a quoted multi-word flag-like message does not lose its quote boundary" \
  '{"tool_name":"Bash","tool_input":{"command":"(git commit --amend -m \"flag looks --no-amend\")"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_asks \
  "a wrapper composed with a shell (sudo sh -c ...) still detects the real amend" \
  '{"tool_name":"Bash","tool_input":{"command":"sudo sh -c \"git commit --amend\""}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_asks \
  "a subshell with a && separator still detects the real amend as its own command" \
  '{"tool_name":"Bash","tool_input":{"command":"(cd /tmp && git commit --amend)"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent feat/other" assert_reason_includes \
  "three or more shared branches use plural verb agreement" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --amend"}}' \
  "also point at"

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_asks \
  "qualified /usr/bin/git path still detected" \
  '{"tool_name":"Bash","tool_input":{"command":"/usr/bin/git commit --amend"}}'

GIT_STUB_BRANCH=HEAD assert_silent \
  "detached HEAD skipped" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --amend"}}'

GIT_REVPARSE_FAIL=1 assert_asks \
  "unverifiable current branch asks" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --amend"}}'

GIT_STUB_BRANCH=feat/child GIT_POINTSAT_FAIL=1 assert_asks \
  "unverifiable points-at asks" \
  '{"tool_name":"Bash","tool_input":{"command":"git commit --amend"}}'

GIT_STUB_BRANCH=feat/child GIT_STUB_POINTS_AT="feat/child feat/parent" assert_asks \
  "excessively nested eval fails closed" \
  "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":$(node -e 'console.log(JSON.stringify("eval \"".repeat(9) + "git commit --amend" + "\"".repeat(9)))')}}"

# Real repositories: the repository the command names is the one judged, not
# the session's folder; git itself resolves the options.
REAL="$(scratch_folder)" || fail "mktemp"
GITC="git -c user.email=a@b.c -c user.name=x"
(
  PATH="$ORIG_PATH"
  git init -q -b main "$REAL/shared" && $GITC -C "$REAL/shared" commit -q --allow-empty -m init && git -C "$REAL/shared" branch feat/parent
  git init -q -b main "$REAL/alone" && $GITC -C "$REAL/alone" commit -q --allow-empty -m init
) || fail "scratch repositories"
mkdir "$REAL/plain"
real_run() {
  input=$(node -e 'console.log(JSON.stringify({tool_name:"Bash",cwd:process.argv[1],tool_input:{command:process.argv[2]}}))' "$2" "$3")
  printf '%s' "$input" | PATH="$ORIG_PATH" node "$HOOK" || fail "$1: hook crashed"
}
real_asks() {
  out=$(real_run "$1" "$2" "$3")
  echo "$out" | grep -q '"permissionDecision":"ask"' || fail "$1: expected ask, got: $out"
  [ -z "$4" ] || echo "$out" | grep -q "$4" || fail "$1: expected reason to include '$4', got: $out"
}
real_silent() {
  out=$(real_run "$1" "$2" "$3")
  [ -z "$out" ] || fail "$1: expected silent allow, got: $out"
}
AMEND="commit --amend --no-edit"
real_asks "-C names a shared repository while the session folder is not one" "$REAL/alone" "git -C $REAL/shared $AMEND" "feat/parent"
real_silent "-C names an unshared repository while the session folder is shared" "$REAL/shared" "git -C $REAL/alone $AMEND"
real_asks "two -C options apply in order, each relative to the previous (ends in the shared one)" "$REAL" "git -C alone -C ../shared $AMEND" "feat/parent"
real_silent "two -C options apply in order, each relative to the previous (ends in the unshared one)" "$REAL" "git -C shared -C ../alone $AMEND"
real_asks "--git-dir with --work-tree names the shared repository" "$REAL/alone" "git --git-dir=$REAL/shared/.git --work-tree=$REAL/shared $AMEND" "feat/parent"
real_silent "--git-dir with --work-tree names the unshared repository" "$REAL/shared" "git --git-dir $REAL/alone/.git --work-tree $REAL/alone $AMEND"
real_asks "a -C path that does not exist cannot be verified" "$REAL/alone" "git -C $REAL/missing $AMEND" "Could not verify"
real_asks "a -C path that is not a repository cannot be verified" "$REAL/alone" "git -C $REAL/plain $AMEND" "Could not verify"
real_asks "one unshared and one shared amend in a command still asks" "$REAL/alone" "git -C $REAL/alone $AMEND && git -C $REAL/shared $AMEND" "feat/parent"
real_asks "timeout before git is looked through" "$REAL/shared" "timeout 5 git $AMEND" "feat/parent"
real_asks "timeout with a signal option and -C is looked through" "$REAL/alone" "timeout -s KILL 5 git -C $REAL/shared $AMEND" "feat/parent"
real_asks "exec before git is looked through" "$REAL/shared" "exec git $AMEND" "feat/parent"
real_silent "an amend of an unshared repository behind timeout stays silent" "$REAL/alone" "timeout 5 git $AMEND"

unreadable "malformed stdin" 'not json' 'SyntaxError after reading 8 characters'
assert_silent "non-Bash tool allowed" '{"tool_name":"Read","tool_input":{"file_path":"/x"}}'

echo "PASS: amend-shared-commit-guard"
