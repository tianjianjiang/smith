#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
TOOLING="$(cd "$HERE/../../../tools/test" && pwd)"
TMPD="$(scratch_folder)"
fail() { echo "FAIL: $1"; exit 1; }

suite() {
  dir="$TMPD/$1"
  mkdir -p "$dir"
  cp "$TOOLING/run.sh" "$TOOLING/run-affected.sh" "$dir/"
  echo "$dir"
}

fake_test() {
  printf '#!/bin/sh\necho ran >> "$(dirname "$0")/%s.ran"\nexit %s\n' "$2" "$3" > "$1/$2.test.sh"
}

dir=$(suite jobs-count)
out=$(SMITH_TEST_JOBS=3 sh "$dir/run.sh" --jobs 2>&1) || fail "--jobs must succeed for a valid SMITH_TEST_JOBS, got: $out"
[ "$out" = 3 ] || fail "--jobs must print the validated job count and nothing else, got: $out"
out=$(SMITH_TEST_JOBS=0 sh "$dir/run.sh" --jobs 2>&1) && fail "--jobs must reject SMITH_TEST_JOBS=0, got: $out"
printf '%s\n' "$out" | grep -q 'SMITH_TEST_JOBS must be a positive whole number' ||
  fail "--jobs must report an invalid SMITH_TEST_JOBS as the cause, got: $out"

dir=$(suite discovered)
fake_test "$dir" alpha-new 0
fake_test "$dir" beta-new 0
printf '#!/bin/sh\necho ran >> "$(dirname "$0")/helper.ran"\n' > "$dir/helper.sh"
printf 'console.log(1)\n' > "$dir/unit.test.mjs"
out=$(sh "$dir/run.sh" --all 2>&1) || fail "a suite whose tests pass must exit zero, got: $out"
[ -f "$dir/alpha-new.ran" ] || fail "a test file not named in run.sh must still run"
[ -f "$dir/beta-new.ran" ] || fail "every *.test.sh in the folder must run"
[ ! -f "$dir/helper.ran" ] || fail "a file that is not *.test.sh must not run"
printf '%s\n' "$out" | grep -q 'ALL PASS' || fail "a passing suite must report ALL PASS, got: $out"

dir=$(suite skipping)
fake_test "$dir" alpha-ok 0
printf '#!/bin/sh\necho "SKIP: nothing was checked"\nexit 0\n' > "$dir/beta-skips.test.sh"
out=$(sh "$dir/run.sh" --all 2>&1) || fail "a test that prints SKIP and exits zero must not fail the suite, got: $out"
printf '%s\n' "$out" | grep -q 'SKIPPED: .*beta-skips.test.sh' ||
  fail "a test that prints SKIP must be named in a SKIPPED line, got: $out"
printf '%s\n' "$out" | grep -q 'SKIPPED: .*alpha-ok.test.sh' &&
  fail "a test that prints no SKIP must not be named as skipped, got: $out"
printf '%s\n' "$out" | grep -q 'ALL PASS' || fail "a suite with a skipping test must still report ALL PASS, got: $out"

dir=$(suite failing)
fake_test "$dir" alpha-fails 1
fake_test "$dir" beta-passes 0
out=$(sh "$dir/run.sh" --all 2>&1) && fail "a suite with a failing test must exit non-zero"
[ -f "$dir/beta-passes.ran" ] || fail "a failing test must not stop the tests after it"
printf '%s\n' "$out" | grep -q 'SOME FAILED' || fail "a failing suite must report SOME FAILED, got: $out"

dir=$(suite empty)
out=$(sh "$dir/run.sh" --all 2>&1) && fail "a folder with no *.test.sh must exit non-zero, got: $out"
printf '%s\n' "$out" | grep -q 'ALL PASS' && fail "a folder with no *.test.sh must not report ALL PASS"

rendezvous_test() {
  cat > "$1/$2.test.sh" <<EOF
#!/bin/sh
here="\$(dirname "\$0")"
: > "\$here/$2.arrived"
tries=0
until [ -f "\$here/$3.arrived" ]; do
  tries=\$((tries + 1))
  [ "\$tries" -gt 300 ] && { echo "$2 never saw $3"; exit 1; }
  sleep 0.1
done
EOF
}

dir=$(suite parallel)
rendezvous_test "$dir" alpha-waits beta-waits
rendezvous_test "$dir" beta-waits alpha-waits
out=$(SMITH_TEST_JOBS=2 sh "$dir/run.sh" --all 2>&1) || fail "tests must run at the same time, so two tests waiting for each other both pass, got: $out"

dir=$(suite grouped)
for name in alpha-talks beta-talks; do
  printf '#!/bin/sh\necho %s-first\nsleep 0.3\necho %s-second\n' "$name" "$name" > "$dir/$name.test.sh"
done
out=$(sh "$dir/run.sh" --all 2>&1)
printf '%s\n' "$out" | grep -A1 'alpha-talks-first' | grep -q 'alpha-talks-second' ||
  fail "a test's output must stay together, not interleave with another test's, got: $out"
first_alpha=$(printf '%s\n' "$out" | grep -n 'alpha-talks-first' | cut -d: -f1)
first_beta=$(printf '%s\n' "$out" | grep -n 'beta-talks-first' | cut -d: -f1)
[ "$first_alpha" -lt "$first_beta" ] || fail "outputs must be printed in name order, got: $out"

dir=$(suite named-failure)
printf '#!/bin/sh\necho boom\nexit 1\n' > "$dir/gamma-breaks.test.sh"
out=$(sh "$dir/run.sh" --all 2>&1) && fail "a failing test must still fail the suite when tests run at the same time"
printf '%s\n' "$out" | grep -q 'FAIL.*gamma-breaks' || fail "the report must name the failing test file, got: $out"
printf '%s\n' "$out" | grep -q 'boom' || fail "the failing test's own output must be shown, got: $out"

dir=$(suite stderr-failure)
printf '#!/bin/sh\necho oops >&2\nexit 3\n' > "$dir/delta-stderr.test.sh"
fake_test "$dir" echo-passes 0
out=$(sh "$dir/run.sh" --all 2>&1) && fail "a test exiting 3 must fail the suite"
printf '%s\n' "$out" | grep -q 'FAIL.*delta-stderr' || fail "a test exiting 3 must be named as failed, got: $out"
printf '%s\n' "$out" | grep -q 'oops' || fail "a failing test's stderr must be shown, got: $out"

dir=$(suite "folder with spaces")
fake_test "$dir" alpha-spaced 0
out=$(sh "$dir/run.sh" --all 2>&1) || fail "a folder path with spaces must still run its tests, got: $out"
[ -f "$dir/alpha-spaced.ran" ] || fail "a folder path with spaces must run every test"

deep="$(printf 'd%.0s' $(seq 1 200))/$(printf 'e%.0s' $(seq 1 100))"
dir=$(suite "$deep")
fake_test "$dir" alpha-deep 0
out=$(sh "$dir/run.sh" --all 2>&1) || fail "a test path longer than 255 bytes must still run, got: $out"
[ -f "$dir/alpha-deep.ran" ] || fail "a test path longer than 255 bytes must run its test"

dir=$(suite serial)
fake_test "$dir" alpha-serial 0
fake_test "$dir" beta-serial 0
out=$(SMITH_TEST_JOBS=1 sh "$dir/run.sh" --all 2>&1) || fail "SMITH_TEST_JOBS=1 must still run the suite, got: $out"
[ -f "$dir/alpha-serial.ran" ] && [ -f "$dir/beta-serial.ran" ] || fail "SMITH_TEST_JOBS=1 must run every test"

dir=$(suite odd-entries)
fake_test "$dir" alpha-real 0
mkdir "$dir/beta-folder.test.sh"
ln -s "$dir/nowhere" "$dir/gamma-dangling.test.sh"
out=$(sh "$dir/run.sh" --all 2>&1) && fail "a *.test.sh that is not a runnable file must fail the suite, got: $out"
printf '%s\n' "$out" | grep -q 'FAIL.*beta-folder' || fail "a folder named *.test.sh must be named as failed, got: $out"
printf '%s\n' "$out" | grep -q 'FAIL.*gamma-dangling' || fail "a dangling *.test.sh link must be named as failed, got: $out"

dir=$(suite bad-jobs)
fake_test "$dir" alpha-jobs 0
for jobs in abc 0 -2; do
  out=$(SMITH_TEST_JOBS=$jobs sh "$dir/run.sh" --all 2>&1) && fail "SMITH_TEST_JOBS=$jobs must fail the suite"
  printf '%s\n' "$out" | grep -q 'SMITH_TEST_JOBS must be a positive whole number' ||
    fail "SMITH_TEST_JOBS=$jobs must be reported as the cause, got: $out"
done
[ ! -f "$dir/alpha-jobs.ran" ] || fail "an invalid SMITH_TEST_JOBS must run no test"

dir=$(suite explicit-list)
fake_test "$dir" alpha-listed 0
fake_test "$dir" beta-unlisted 0
fake_test "$dir" gamma-listed 0
out=$(sh "$dir/run.sh" "$dir/gamma-listed.test.sh" "$dir/alpha-listed.test.sh" 2>&1) ||
  fail "an explicit list of passing tests must exit zero, got: $out"
[ -f "$dir/alpha-listed.ran" ] && [ -f "$dir/gamma-listed.ran" ] || fail "every listed test must run"
[ ! -f "$dir/beta-unlisted.ran" ] || fail "a test that is not listed must not run"
printf '%s\n' "$out" | grep -q 'ALL PASS' || fail "a passing explicit list must report ALL PASS, got: $out"

dir=$(suite explicit-failure)
fake_test "$dir" alpha-listed-fails 1
out=$(sh "$dir/run.sh" "$dir/alpha-listed-fails.test.sh" 2>&1) && fail "a failing listed test must fail the run"
printf '%s\n' "$out" | grep -q 'FAIL.*alpha-listed-fails' || fail "a failing listed test must be named, got: $out"
out=$(sh "$dir/run.sh" "$dir/missing.test.sh" 2>&1) && fail "a listed test that does not exist must fail the run"
printf '%s\n' "$out" | grep -q 'FAIL.*missing' || fail "a listed test that does not exist must be named, got: $out"

dir=$(suite no-arguments-outside-git)
fake_test "$dir" alpha-default 0
fake_test "$dir" beta-default 0
out=$(sh "$dir/run.sh" 2>&1) || fail "no arguments outside a git checkout must still pass a passing suite, got: $out"
[ -f "$dir/alpha-default.ran" ] && [ -f "$dir/beta-default.ran" ] ||
  fail "no arguments outside a git checkout must fall back to every test, got: $out"
printf '%s\n' "$out" | grep -q 'full suite, because' ||
  fail "falling back to every test must say why, got: $out"
printf '%s\n' "$out" | grep -q 'self-containedness check cannot run outside a git checkout' ||
  fail "outside a git checkout the run must say the self-containedness check cannot run, got: $out"
printf '%s\n' "$out" | grep -q 'no new or changed test' &&
  fail "outside a git checkout the run must not give a second reason for the missing check, got: $out"

dir=$(suite no-arguments-outside-git-failing)
fake_test "$dir" alpha-breaks 1
out=$(sh "$dir/run.sh" 2>&1) && fail "no arguments outside a git checkout must fail when a test fails, got: $out"
printf '%s\n' "$out" | grep -q 'FAIL.*alpha-breaks' ||
  fail "no arguments outside a git checkout must name the failing test, got: $out"

dir=$(suite bad-options)
fake_test "$dir" alpha-options 0
for options in "--bogus" "--all extra.test.sh"; do
  out=$(sh "$dir/run.sh" $options 2>&1)
  [ "$?" = 2 ] || fail "options '$options' must exit 2, got: $out"
  printf '%s\n' "$out" | grep -q 'usage: sh run.sh' ||
    fail "options '$options' must print the usage, got: $out"
done
[ ! -f "$dir/alpha-options.ran" ] || fail "invalid options must run no test"

quiet_git() {
  env -u GIT_DIR -u GIT_WORK_TREE -u GIT_INDEX_FILE \
    git -c user.name=fake -c user.email=fake@example.invalid \
    -c commit.gpgsign=false -c core.hooksPath=/dev/null "$@"
}

repository() {
  repo="$TMPD/$1"
  mkdir -p "$repo/tools/test"
  cp "$TOOLING/run.sh" "$TOOLING/run-affected.sh" "$TOOLING/select.mjs" "$TOOLING/hidden-reads.json" "$repo/tools/test/"
  quiet_git -C "$repo" init -q
}

stage() {
  mkdir -p "$repo/$(dirname "$1")"
  printf '#!/bin/sh\necho ran >> "%s/ran"\n' "$TMPD" > "$repo/$1"
  quiet_git -C "$repo" add -A
}

repository orphan-test
stage tests/smith-x/scripts/orphan.sh
stage tests/smith-x/scripts/kept.sh
stage smith-x/scripts/kept.mjs
ran_log="$TMPD/ran"
out=$(sh "$repo/tools/test/run.sh" --all 2>&1) && fail "a file under tests/ with no subject must fail the run, got: $out"
printf '%s\n' "$out" | grep -q 'tests/smith-x/scripts/orphan.sh' ||
  fail "the run must name the test that has no subject, got: $out"
printf '%s\n' "$out" | grep -q 'tests/smith-x/scripts/kept.sh' &&
  fail "a test that has a subject must not be named as rejected, got: $out"
[ ! -f "$ran_log" ] || fail "a rejected test must stop the run before any test runs"

repository odd-extension
stage smith-x/scripts/thing.py
stage tests/smith-x/scripts/thing.py
out=$(sh "$repo/tools/test/run.sh" --all 2>&1) && fail "a file under tests/ that is not .sh or .mjs must fail the run, got: $out"
printf '%s\n' "$out" | grep -q 'tests/smith-x/scripts/thing.py' ||
  fail "the run must name the file under tests/ that is not a test, got: $out"

repository finds-every-test
stage smith-x/scripts/alpha.sh
stage tests/smith-x/scripts/alpha.sh
stage smith-y/scripts/tests/old.test.sh
stage deep/er/folder/odd.test.sh
stage deep/er/folder/not-a-test.sh
out=$(sh "$repo/tools/test/run.sh" --all 2>&1) || fail "a suite of three passing tests must pass, got: $out"
[ "$(wc -l < "$TMPD/ran" | tr -d ' ')" = 3 ] ||
  fail "the run must run the test under tests/ and both *.test.sh files, and nothing else, got: $out"
printf '%s\n' "$out" | grep -q 'ALL PASS' || fail "a passing repository must report ALL PASS, got: $out"
[ ! -e "$TOOLING/list-folders.sh" ] || fail "list-folders.sh must not exist"

ROOT="$(cd "$HERE/../../.." && pwd)"
listed="$(git -C "$ROOT" ls-files)"
printf '%s\n' "$listed" | grep -E '(^|/)\.claude-plugin/plugin\.json$' | grep -E '^(tools/test|tests)/' &&
  fail "neither tools/test nor tests may hold .claude-plugin/plugin.json"
printf '%s\n' "$listed" | grep -E '(^|/)(list-folders|run-all)\.sh$' &&
  fail "list-folders.sh and every run-all.sh must be gone, because the one runner lists and runs every test"
printf '%s\n' "$listed" | grep -E '^smith-[^/]*/scripts/tests/lib/' &&
  fail "no test helper may stay in a lib folder of a skill's tests"

dir=$(suite scratch-passing)
fake_test "$dir" alpha-passes 0
empty_tmp="$TMPD/scratch-passing.tmp"
mkdir "$empty_tmp"
out=$(TMPDIR="$empty_tmp" sh "$dir/run.sh" --all 2>&1) ||
  fail "a passing suite must exit zero, got: $out"
[ -z "$(ls -A "$empty_tmp")" ] ||
  fail "a passing run must leave nothing in TMPDIR, left: $(ls -A "$empty_tmp")"

dir=$(suite scratch-failing)
fake_test "$dir" alpha-fails 1
empty_tmp="$TMPD/scratch-failing.tmp"
mkdir "$empty_tmp"
out=$(TMPDIR="$empty_tmp/" sh "$dir/run.sh" --all 2>&1) && fail "a failing suite must exit non-zero, got: $out"
kept="$(ls -A "$empty_tmp")"
case "$kept" in
  tmp.*) [ "$(printf '%s\n' "$kept" | wc -l | tr -d ' ')" = 1 ] ||
    fail "a failing run must keep exactly one folder in TMPDIR, found: $kept" ;;
  *) fail "a failing run must keep one tmp.* folder in TMPDIR, found: $kept" ;;
esac
printf '%s\n' "$out" | grep -qF "kept the scratch folder $empty_tmp/$kept" ||
  fail "a failing run must print the path of the folder it kept, got: $out"

dir=$(suite scratch-interrupted)
printf '#!/bin/sh\n: > "$(dirname "$0")/started"\nsleep 3\n' > "$dir/alpha-slow.test.sh"
empty_tmp="$TMPD/scratch-interrupted.tmp"
mkdir "$empty_tmp"
TMPDIR="$empty_tmp" sh "$dir/run.sh" --all > "$TMPD/scratch-interrupted.out" 2>&1 &
runner=$!
tries=0
until [ -f "$dir/started" ]; do
  tries=$((tries + 1))
  [ "$tries" -gt 100 ] && fail "the slow test of the interrupted run never started"
  sleep 0.1
done
kill -TERM "$runner"
wait "$runner" && fail "a run stopped by TERM must exit non-zero"
kept="$(ls -A "$empty_tmp")"
case "$kept" in
  tmp.*) [ "$(printf '%s\n' "$kept" | wc -l | tr -d ' ')" = 1 ] ||
    fail "a run stopped by TERM must keep exactly one folder in TMPDIR, found: $kept" ;;
  *) fail "a run stopped by TERM must keep its tmp.* folder in TMPDIR, found: $kept" ;;
esac
grep -qF "kept the scratch folder $empty_tmp/$kept" "$TMPD/scratch-interrupted.out" ||
  fail "a run stopped by TERM must print the path of the folder it kept, got: $(cat "$TMPD/scratch-interrupted.out")"

echo "PASS: run"
