#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/../../.." && pwd)"
PREFLIGHT="$ROOT/smith-preflight/SKILL.md"
PROBE_MARK='smith-preflight/scripts/verify-test-run.sh'
RUNNER="$ROOT/tools/test/run.sh"
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE

fail() { echo "FAIL: verify-test-run: $1"; exit 1; }

[ -r "$PREFLIGHT" ] || fail "cannot read smith-preflight/SKILL.md"
case "$(grep -F -- "$PROBE_MARK" "$PREFLIGHT" | grep -c -F -- '!`')" in
  0) fail "smith-preflight/SKILL.md no longer runs $PROBE_MARK" ;;
  1) ;;
  *) fail "smith-preflight/SKILL.md runs $PROBE_MARK on more than one line" ;;
esac
probe="$(grep -F -- "$PROBE_MARK" "$PREFLIGHT" | grep -F -- '!`' | sed -n 's/^.*!`\(.*\)`$/\1/p')"
[ -n "$probe" ] || fail "the $PROBE_MARK line is not a !\`command\` live-state probe"
GRANT="Bash(sh *$PROBE_MARK*)"
grep -m 1 '^allowed-tools:' "$PREFLIGHT" | grep -q -F -- "$GRANT" \
  || fail "the allowed-tools line of smith-preflight/SKILL.md does not grant $GRANT"
grep -q '^- \*\*tests-run-locally\*\* — machine' "$PREFLIGHT" \
  || fail "the Checks list of smith-preflight/SKILL.md has no machine entry tests-run-locally"
grep -q '^\*\*tests-run-locally\.\*\*' "$PREFLIGHT" \
  || fail "smith-preflight/SKILL.md has no tests-run-locally paragraph"

SHIP="$ROOT/smith-ship/SKILL.md"
ship_text="$(tr '\n' ' ' < "$SHIP" | tr -s ' ')"
case "$ship_text" in
  *'A `tests-run-locally FAIL` is expected before step 4 and is answered there.'*) ;;
  *) fail "smith-ship/SKILL.md step 0 does not say a tests-run-locally FAIL is expected before step 4" ;;
esac
case "$ship_text" in
  *'no check other than `review-converged` or `tests-run-locally` also fails'*) ;;
  *) fail "smith-ship/SKILL.md step 0 does not let tests-run-locally ride with a routed branch-first FAIL" ;;
esac
case "$ship_text" in
  *'and, when the check is not N/A, run the full local test run that the `tests-run-locally` check names, then re-run `/smith-preflight` on it'*) ;;
  *) fail "smith-ship/SKILL.md step 4 does not run the full local test run before the preflight" ;;
esac

TMPD="$(scratch_folder)" && [ -d "$TMPD" ] || fail "mktemp could not create a fixture folder"
mkdir -p "$TMPD/config/skills" "$TMPD/empty-home" "$TMPD/home/.claude/skills" "$TMPD/nogit"
cp -R "$ROOT/smith-preflight" "$TMPD/config/skills/" || fail "could not copy smith-preflight into the CLAUDE_CONFIG_DIR fixture"
cp -R "$ROOT/smith-preflight" "$TMPD/home/.claude/skills/" || fail "could not copy smith-preflight into the HOME fixture"
REPO="$TMPD/repo"
git init -q -b main "$REPO" || fail "could not create the fixture repository"
repo_git() { git -C "$REPO" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false -c core.hooksPath=/dev/null "$@"; }
mkdir -p "$REPO/tools/test"
cp "$RUNNER" "$REPO/tools/test/run.sh"
printf '#!/bin/sh\nexit 0\n' > "$REPO/ok.test.sh"
repo_git add -A && repo_git commit -q -m base || fail "could not commit the fixture"
RECORD="$REPO/.git/smith-test-run"

expect() {
  want="$1"
  shift
  out="$(cd "$REPO" && sh "$ROOT/$PROBE_MARK" 2>&1)"
  printf '%s\n' "$out" | grep -q -E "^tests-run-locally $want" \
    || fail "with $*, $PROBE_MARK printed no 'tests-run-locally $want' line, got: $out"
  out="$(cd "$REPO" && HOME="$TMPD/empty-home" CLAUDE_CONFIG_DIR="$TMPD/config" sh -c "$probe")"
  printf '%s\n' "$out" | grep -q -E "^tests-run-locally $want" \
    || fail "with $* and CLAUDE_CONFIG_DIR set, the line of the skill printed no 'tests-run-locally $want' line, got: $out"
  out="$(cd "$REPO" && unset CLAUDE_CONFIG_DIR && HOME="$TMPD/home" sh -c "$probe")"
  printf '%s\n' "$out" | grep -q -E "^tests-run-locally $want" \
    || fail "with $* and CLAUDE_CONFIG_DIR unset, the line of the skill printed no 'tests-run-locally $want' line, got: $out"
}

expect 'FAIL:no record' "no record"
sh "$REPO/tools/test/run.sh" --all > /dev/null 2>&1 || fail "the fixture's --all run must pass"
before="$(cksum < "$RECORD") $(git -C "$REPO" status --porcelain)"
expect 'PASS' "a passing record for the tree of HEAD"
[ "$before" = "$(cksum < "$RECORD") $(git -C "$REPO" status --porcelain)" ] \
  || fail "the probe changed the record or the checkout"

cp "$REPO/.git/index" "$TMPD/index.keep"
head -c 20 "$TMPD/index.keep" > "$REPO/.git/index"
expect 'FAIL:git status failed' "a truncated index"
cp "$TMPD/index.keep" "$REPO/.git/index"

printf 'x\n' > "$REPO/untracked.txt"
expect 'FAIL:uncommitted changes' "an untracked file"
repo_git add -A && repo_git commit -q -m later || fail "could not commit the later file"
expect 'FAIL:other tree' "a commit after the run"

sh "$REPO/tools/test/run.sh" --all > /dev/null 2>&1 || fail "the second --all run must pass"
expect 'PASS' "a second passing record"
cp "$RECORD" "$TMPD/record.keep"
sed 's/^platform=.*/platform=OtherOS/' "$TMPD/record.keep" > "$RECORD"
expect 'FAIL:other platform' "a record of another platform"
cp "$TMPD/record.keep" "$RECORD"

printf '#!/bin/sh\nexit 1\n' > "$REPO/bad.test.sh"
repo_git add -A && repo_git commit -q -m bad || fail "could not commit the failing test"
sh "$REPO/tools/test/run.sh" --all > /dev/null 2>&1 && fail "the failing fixture must fail"
expect 'FAIL:failed run \(tests-failed\)' "a failed run for the tree of HEAD"

out="$(cd "$TMPD/nogit" && sh "$ROOT/$PROBE_MARK" 2>&1)"
printf '%s\n' "$out" | grep -q '^tests-run-locally FAIL:not a git checkout' \
  || fail "outside a checkout the probe must print FAIL:not a git checkout, got: $out"

# A repository without the runner: not applicable, and nothing else is.
OTHER="$TMPD/other"
git init -q -b main "$OTHER" || fail "could not create the repository without the runner"
printf 'x\n' > "$OTHER/file.txt"
git -C "$OTHER" add -A && git -C "$OTHER" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false -c core.hooksPath=/dev/null commit -q -m base \
  || fail "could not commit in the repository without the runner"
out="$(cd "$OTHER" && sh "$ROOT/$PROBE_MARK" 2>&1)"
status=$?
[ "$status" = 0 ] || fail "without tools/test/run.sh the probe must exit 0, exited $status: $out"
printf '%s\n' "$out" | grep -q '^tests-run-locally N/A:no-runner' \
  || fail "without tools/test/run.sh the probe must print N/A:no-runner, got: $out"

echo "PASS: verify-test-run"
