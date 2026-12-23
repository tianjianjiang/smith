#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
SCRIPT="$HERE/../../../smith-preflight/scripts/anchor-signatures.sh"
WORK="$(scratch_folder)"
FAILURES=0

fail() {
  echo "FAIL: anchor-signatures: $1"
  FAILURES=$((FAILURES + 1))
}

pass() { echo "PASS: anchor-signatures: $1"; }

new_repo() {
  repo="$WORK/$1"
  mkdir -p "$repo"
  git -C "$repo" init -q
  printf '%s\n' "$repo"
}

write_stub_check() {
  mkdir -p "$1/smith-axiom-identifier/scripts"
  cat > "$1/smith-axiom-identifier/scripts/verify-anchors.sh" <<EOF
#!/bin/sh
printf '%s\n' "\$*" > "$WORK/stub-arguments"
$2
EOF
}

expect_verdict() {
  name="$1"
  folder="$2"
  expected_line="$3"
  expected_status="$4"
  out="$(cd "$folder" && sh "$SCRIPT" 2>&1)"
  status=$?
  if [ "$out" = "$expected_line" ] && [ "$status" = "$expected_status" ]; then
    pass "$name"
  else
    fail "$name: expected exit $expected_status and exactly '$expected_line', got exit $status: $out"
  fi
}

repo="$(new_repo pass)"
write_stub_check "$repo" 'echo "verify-anchors: 3 anchors and 1 pointers checked, 0 problems"; exit 0'
expect_verdict "exit 0 from verify-anchors.sh is PASS" "$repo" "anchor-signatures PASS" 0
root="$(cd "$repo" && pwd -P)"
[ "$(cat "$WORK/stub-arguments")" = "--signatures $root" ] \
  && pass "verify-anchors.sh runs with --signatures on the repository root" \
  || fail "verify-anchors.sh arguments: $(cat "$WORK/stub-arguments")"

repo="$(new_repo problem)"
write_stub_check "$repo" 'echo "verify-anchors: smith-axiom-demo/SKILL.md:7: anchor x does not match its section"; echo "verify-anchors: second problem"; echo "verify-anchors: 1 anchors and 0 pointers checked, 2 problems"; exit 1'
expect_verdict "exit 1 is FAIL with the first problem line" "$repo" "anchor-signatures FAIL:verify-anchors: smith-axiom-demo/SKILL.md:7: anchor x does not match its section" 1

repo="$(new_repo cannot-verify)"
write_stub_check "$repo" 'echo "verify-anchors: cannot verify commit abc: gh is not installed" >&2; exit 2'
expect_verdict "exit 2 is FAIL with the line it printed on standard error" "$repo" "anchor-signatures FAIL:verify-anchors: cannot verify commit abc: gh is not installed" 1

repo="$(new_repo silent)"
write_stub_check "$repo" 'exit 3'
expect_verdict "any other failure without output is FAIL" "$repo" "anchor-signatures FAIL:verify-anchors.sh exited 3 with no output" 1

repo="$(new_repo no-check)"
expect_verdict "a repository without verify-anchors.sh is N/A" "$repo" "anchor-signatures N/A:no-check-script" 0

repo="$(new_repo subfolder)"
write_stub_check "$repo" 'exit 0'
mkdir -p "$repo/deep/er"
expect_verdict "a run from a subfolder finds the check at the repository root" "$repo/deep/er" "anchor-signatures PASS" 0

mkdir -p "$WORK/outside"
out="$(cd "$WORK/outside" && GIT_CEILING_DIRECTORIES="$WORK" sh "$SCRIPT" 2>&1)"
status=$?
case "$out" in
  "anchor-signatures FAIL:"*) [ "$status" = 1 ] && [ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" = 1 ] && pass "outside a git checkout is FAIL on one line" || fail "outside a git checkout: exit $status: $out" ;;
  *) fail "outside a git checkout: exit $status: $out" ;;
esac

PREFLIGHT="$HERE/../../../smith-preflight/SKILL.md"
PROBE_MARK='smith-preflight/scripts/anchor-signatures.sh'
GRANT="Bash(sh *$PROBE_MARK*)"
if [ ! -r "$PREFLIGHT" ]; then
  fail "cannot read smith-preflight/SKILL.md"
else
  [ "$(grep -F -- "\${CLAUDE_SKILL_DIR}/${PROBE_MARK#smith-preflight/}" "$PREFLIGHT" | grep -c -F -- '!`')" = 1 ] \
    && pass "SKILL.md runs the probe from exactly one live-state line" \
    || fail "SKILL.md does not run $PROBE_MARK from exactly one live-state line"
  grep -m 1 '^allowed-tools:' "$PREFLIGHT" | grep -q -F -- "$GRANT" \
    && pass "allowed-tools grants the probe" \
    || fail "the allowed-tools line of smith-preflight/SKILL.md does not grant $GRANT, so the probe aborts the invocation"
fi

[ "$FAILURES" = 0 ] || exit 1
echo "anchor-signatures: all tests pass"
