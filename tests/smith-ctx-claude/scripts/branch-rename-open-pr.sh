#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
HOOK="$HERE/../../../smith-ctx-claude/scripts/branch-rename-open-pr.mjs"

ORIG_PATH="$PATH"
SHIM="$(scratch_folder)"
fail() { echo "FAIL: $1"; exit 1; }

cat > "$SHIM/gh" <<'EOF'
#!/bin/sh
[ "${GH_STUB_FAIL:-0}" = "1" ] && exit 1
head=""
state=""
while [ $# -gt 0 ]; do
  case "$1" in
    --head) head="$2"; shift 2 ;;
    --state) state="$2"; shift 2 ;;
    *) shift ;;
  esac
done
if [ "${GH_STUB_OPEN:-0}" = "1" ] && [ -n "$head" ] && [ "$state" = "open" ] \
   && { [ -z "${EXPECT_HEAD:-}" ] || [ "$head" = "$EXPECT_HEAD" ]; }; then
  echo '[{"number":42}]'
else
  echo '[]'
fi
EOF
cat > "$SHIM/git" <<'EOF'
#!/bin/sh
case "$*" in
  *"rev-parse --abbrev-ref HEAD"*)
    [ "${GIT_REVPARSE_FAIL:-0}" = "1" ] && exit 1
    echo "${GIT_STUB_BRANCH:-feature}" ;;
  *"rev-parse --show-toplevel"*)
    [ "${GIT_TOPLEVEL_FAIL:-0}" = "1" ] && exit 1
    pwd ;;
  *) exit 0 ;;
esac
EOF
chmod +x "$SHIM/gh" "$SHIM/git"
export PATH="$SHIM:$PATH"

GIT_ONLY="$(scratch_folder)"
cp "$SHIM/git" "$GIT_ONLY/git"
chmod +x "$GIT_ONLY/git"
NODE="$(command -v node)"

assert_exit() {
  printf '%s' "$2" | node "$HOOK" >/dev/null 2>&1
  got=$?
  [ "$got" = "$3" ] || fail "$1 (expected exit $3, got $got)"
}

assert_asks() {
  out=$(printf '%s' "$2" | node "$HOOK") || fail "$1: hook crashed"
  echo "$out" | grep -q '"permissionDecision":"ask"' || fail "$1: expected ask, got: $out"
}

GH_STUB_OPEN=1 EXPECT_HEAD=feature assert_exit "rename current branch with open PR blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"git branch -m newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=oldname assert_exit "rename old to new queries the old head and blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"git branch -m oldname newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=feature assert_exit "git -C before branch still blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"git -C /repo branch -m newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=feature assert_exit "git -c option before branch still blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"git -c user.name=x branch -m newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=oldname assert_exit "quoted branch names strip quotes and block" \
  '{"tool_name":"Bash","tool_input":{"command":"git branch -m \"oldname\" \"newname\""}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=oldname assert_exit "rename after earlier non-rename branch blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"git branch -a; git branch -m oldname newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=feature assert_exit "chained rename blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"cd /repo && git branch -m newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=feature assert_exit "force rename -M blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"git branch -M newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=feature assert_exit "long-form --move blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"git branch --move newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=feature assert_exit "newline-joined multiline rename blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"git add -A\ngit commit -m wip\ngit branch -m newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=feature assert_exit "env-prefixed rename blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"GIT_EDITOR=true git branch -m newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=feature assert_exit "git -C with quoted path containing spaces blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"git -C \"/repo with spaces\" branch -m newname"}}' 2

GH_STUB_OPEN=0 assert_exit "rename without open PR allowed" \
  '{"tool_name":"Bash","tool_input":{"command":"git branch -m newname"}}' 0

GH_STUB_FAIL=1 assert_asks "unverifiable PR state on rename asks" \
  '{"tool_name":"Bash","tool_input":{"command":"git branch -m newname"}}'

GH_STUB_OPEN=1 GIT_REVPARSE_FAIL=1 assert_asks "unverifiable current branch asks" \
  '{"tool_name":"Bash","tool_input":{"command":"git branch -m newname"}}'

GIT_STUB_BRANCH=HEAD assert_exit "detached HEAD rename is skipped" \
  '{"tool_name":"Bash","tool_input":{"command":"git branch -m newname"}}' 0

assert_exit "null stdin allowed" 'null' 0

unset GH_STUB_FAIL GIT_REVPARSE_FAIL GIT_STUB_BRANCH

out=$(printf '%s' '{"tool_name":"Bash","tool_input":{"command":"git branch -m newname"}}' | PATH="$GIT_ONLY" "$NODE" "$HOOK") \
  || fail "gh missing: hook crashed"
[ -z "$out" ] || fail "gh missing (ENOENT) should allow silently, got: $out"

GH_STUB_OPEN=1 EXPECT_HEAD=feature assert_exit "env assignment before a wrapper before git blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"env X=1 git branch -m newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=oldname assert_exit "timeout before git blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"timeout 5 git branch -m oldname newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=oldname assert_exit "timeout with a signal option before git blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"timeout -s KILL 5 git branch -m oldname newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=oldname assert_exit "exec before git blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"exec git branch -m oldname newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=oldname assert_exit "nice and nohup before git block" \
  '{"tool_name":"Bash","tool_input":{"command":"nice -n 5 nohup git branch -m oldname newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=oldname assert_exit "a qualified git path blocks" \
  '{"tool_name":"Bash","tool_input":{"command":"/usr/bin/git branch -m oldname newname"}}' 2
GH_STUB_OPEN=1 EXPECT_HEAD=feature GIT_TOPLEVEL_FAIL=1 assert_asks "a -C folder whose top level cannot be read asks" \
  '{"tool_name":"Bash","tool_input":{"command":"git -C /repo branch -m newname"}}'
unset GIT_TOPLEVEL_FAIL

assert_no_memory_name() {
  out=$(printf '%s' '{"tool_name":"Bash","tool_input":{"command":"git branch -m newname"}}' | node "$HOOK" 2>&1)
  echo "$out" | grep -q "CLOSE" || fail "$1: expected a reason, got: $out"
  if echo "$out" | grep -q '[a-z]_[a-z]*_[a-z]'; then fail "$1: the reason names a memory: $out"; fi
}
GH_STUB_OPEN=1 assert_no_memory_name "blocked reason"
GH_STUB_FAIL=1 assert_no_memory_name "unverifiable reason"
unset GH_STUB_OPEN GH_STUB_FAIL

# Real repositories: git itself resolves the repository the command names, and
# gh runs in that repository's top level.
REAL="$(scratch_folder)" || fail "mktemp"
GITC="git -c user.email=a@b.c -c user.name=x"
REALBIN="$(scratch_folder)"
printf '#!/bin/sh\ncase "$(pwd -P)" in */prs|*/prs/.git) echo "[{\\"number\\":9}]" ;; *) echo "[]" ;; esac\n' > "$REALBIN/gh"
chmod +x "$REALBIN/gh"
(
  PATH="$ORIG_PATH"
  git init -q -b topic "$REAL/prs" && $GITC -C "$REAL/prs" commit -q --allow-empty -m init
  git init -q -b topic "$REAL/clean" && $GITC -C "$REAL/clean" commit -q --allow-empty -m init
) || fail "scratch repositories"
mkdir "$REAL/plain"
real_exit() {
  input=$(node -e 'console.log(JSON.stringify({tool_name:"Bash",cwd:process.argv[1],tool_input:{command:process.argv[2]}}))' "$2" "$3")
  printf '%s' "$input" | PATH="$REALBIN:$ORIG_PATH" node "$HOOK" >"$REAL/out" 2>/dev/null
  got=$?
  [ "$got" = "$4" ] || fail "$1 (expected exit $4, got $got: $(cat "$REAL/out"))"
}
real_silent() {
  real_exit "$1" "$2" "$3" 0
  [ ! -s "$REAL/out" ] || fail "$1: expected no output, got: $(cat "$REAL/out")"
}
real_asks() {
  real_exit "$1" "$2" "$3" 0
  grep -q '"permissionDecision":"ask"' "$REAL/out" || fail "$1: expected ask, got: $(cat "$REAL/out")"
}
real_exit "-C names a repository with an open PR while the session folder has none" "$REAL/clean" "git -C $REAL/prs branch -m newname" 2
real_exit "-C names a repository with an open PR, old and new name given" "$REAL/clean" "git -C $REAL/prs branch -m topic newname" 2
real_silent "-C names a repository without a PR while the session folder has one" "$REAL/prs" "git -C $REAL/clean branch -m newname"
real_exit "--work-tree naming another folder does not move the PR lookup" "$REAL/prs" "git --work-tree=$REAL/clean branch -m newname" 2
real_silent "--work-tree naming a folder with a PR does not move the lookup to it" "$REAL/clean" "git --work-tree=$REAL/prs branch -m newname"
real_exit "--git-dir alone names the repository whose PR is looked up" "$REAL/clean" "git --git-dir=$REAL/prs/.git branch -m newname" 2
real_exit "two -C options apply in order" "$REAL" "git -C clean -C ../prs branch -m newname" 2
real_exit "--git-dir with --work-tree names the repository with an open PR" "$REAL/clean" "git --git-dir=$REAL/prs/.git --work-tree=$REAL/prs branch -m newname" 2
real_exit "timeout and -C together" "$REAL/clean" "timeout 5 git -C $REAL/prs branch -m newname" 2
real_asks "a -C path that does not exist cannot be verified" "$REAL/clean" "git -C $REAL/missing branch -m newname"
real_asks "a -C path that is not a repository cannot be verified" "$REAL/clean" "git -C $REAL/plain branch -m newname"

GH_STUB_OPEN=1 assert_exit "create branch allowed even when an open PR exists" \
  '{"tool_name":"Bash","tool_input":{"command":"git branch newname"}}' 0
GH_STUB_OPEN=1 assert_exit "git status allowed even when an open PR exists" \
  '{"tool_name":"Bash","tool_input":{"command":"git status"}}' 0
GH_STUB_OPEN=1 assert_exit "echoed git branch is not a rename" \
  '{"tool_name":"Bash","tool_input":{"command":"echo git branch -m x"}}' 0
GH_STUB_OPEN=1 assert_exit "non-Bash tool allowed" \
  '{"tool_name":"Read","tool_input":{"file_path":"/x"}}' 0
GH_STUB_OPEN=1 assert_exit "malformed stdin allowed" 'not json' 0

echo "PASS: branch-rename-open-pr"
