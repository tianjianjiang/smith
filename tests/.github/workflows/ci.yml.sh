#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
. "$ROOT/tools/test/helpers/scratch.sh"
CI="${CI_FILE:-$ROOT/.github/workflows/ci.yml}"
LOCK="${LOCK_FILE:-$ROOT/.github/workflows/actions.lock}"
fail() { echo "FAIL: $1"; exit 1; }

# The steps of the job check, from its header to the next job header (any job id).
CHECK_JOB="$(awk '/^  check:/ { on = 1; next } /^  [A-Za-z0-9_-]+:/ { on = 0 } on' "$CI")"
[ -n "$CHECK_JOB" ] || fail "ci.yml has no job check"

# The step blocks of the job check that run the extension; a block starts at a line "      - ".
BLOCK="$(printf '%s\n' "$CHECK_JOB" | awk '/^      - / { if (hit) print block; block = ""; hit = 0 } { block = block $0 "\n" } /uses: github\/gh-actions-lock@/ { hit = 1 } END { if (hit) print block }')"

# §lock-check-step
STEP="$(printf '%s\n' "$BLOCK" | grep -E '^ +(- )?uses: github/gh-actions-lock@verify/v[0-9]+\.[0-9]+\.[0-9]+$')" ||
  fail "the job check has no step that runs github/gh-actions-lock at a verify/vX.Y.Z tag"
[ "$(printf '%s\n' "$STEP" | grep -c .)" = 1 ] || fail "the job check runs the lockfile check more than once"

# §lock-check-is-frozen: the default mode is --verify, so no args may change it, in block or flow style
printf '%s\n' "$BLOCK" | grep -qE '(^|[^A-Za-z0-9_-])args:' && fail "the lockfile check step passes args"

# §lock-check-always-runs: no condition on the step (also as its first key), none on the job
printf '%s\n' "$BLOCK" | grep -qE '(^|[^A-Za-z0-9_-])if:' && fail "the lockfile check step has an if: condition"
printf '%s\n' "$CHECK_JOB" | grep -qE '^    if:' && fail "the job check has an if: condition"
awk '/^on:/ { on = 1; next } /^[a-z]/ { on = 0 } on' "$CI" | grep -q 'pull_request:' || fail "ci.yml does not run on pull_request"
awk '/^on:/ { on = 1; next } /^[a-z]/ { on = 0 } on' "$CI" | grep -q 'branches: \[main\]' || fail "ci.yml does not run on push to main"

# §lock-check-is-read-only
grep -qE '^ +[a-z-]+: write$' "$CI" && fail "ci.yml grants a write permission"
grep -qE '^  contents: read$' "$CI" || fail "ci.yml does not grant contents: read at the top"

# §lock-check-is-locked: the action is listed under ci.yml and has a full commit as its own dependency
REF="$(printf '%s\n' "$STEP" | sed -E 's/^ +(- )?uses: //')"
awk '$0 == "    '"'.github/workflows/ci.yml'"':" { on = 1; next } on && !/^        / { on = 0 } on' "$LOCK" |
  grep -qxF "        - '$REF'" || fail "actions.lock does not list $REF under .github/workflows/ci.yml"
DEPENDENCY="$(awk -v ref="    '$REF':" '$0 == ref { on = 1; next } on && !/^        / { on = 0 } on' "$LOCK")"
[ -n "$DEPENDENCY" ] || fail "actions.lock has no dependency entry for $REF"
printf '%s\n' "$DEPENDENCY" | grep -qE "^        commit: 'sha1-[0-9a-f]{40}'$" || fail "the dependency $REF has no full commit hash"

# §lock-is-valid: the extension's own read-only check on the repository, when it is installed and
# the files are the repository's own
if [ -n "${CI_FILE:-}${LOCK_FILE:-}" ]; then
  echo "SKIP: gh actions-lock --no-fix, CI_FILE or LOCK_FILE selects other files than the repository's"
elif command -v gh > /dev/null 2>&1 && gh actions-lock --version > /dev/null 2>&1; then
  (cd "$ROOT" && gh actions-lock --no-fix > /dev/null 2>&1) || fail "gh actions-lock --no-fix rejects the lockfile"
else
  echo "SKIP: gh actions-lock --no-fix, the extension is not installed"
fi

step_block() {
  awk -v want="$1" '/^      - / { if (hit) print block; block = ""; hit = 0 } { block = block $0 "\n" } index($0, want) { hit = 1 } END { if (hit) print block }'
}
require_pi_before_the_tests() {
  INSTALL="$(printf '%s\n' "$CHECK_JOB" | step_block 'npm ci --ignore-scripts')"
  REQUIRE="$(printf '%s\n' "$CHECK_JOB" | step_block 'command -v pi')"
  printf '%s\n' "$INSTALL" | grep -qxF '        working-directory: .github/pi' || fail "the pi install does not run in .github/pi"
  printf '%s\n' "$INSTALL" | grep -qxF '          echo "$PWD/node_modules/.bin" >> "$GITHUB_PATH"' || fail "the pi install does not add its bin folder to GITHUB_PATH"
  printf '%s\n' "$REQUIRE" | grep -qxF '        run: command -v pi' || fail "the job check has no step that requires pi on PATH"
  printf '%s\n%s\n' "$INSTALL" "$REQUIRE" | grep -qE '(^|[^A-Za-z0-9_-])(if|continue-on-error):' && fail "a pi step has an if: or continue-on-error:"
  printf '%s\n' "$CHECK_JOB" | awk '/npm ci --ignore-scripts/ { installed = 1 } /run: command -v pi$/ { required = installed } /run: sh tools\/test\/run.sh --all/ { found = required } END { exit !found }' ||
    fail "the job check does not install pi, then require it, then run the tests"
}
require_pi_before_the_tests

job_block() {
  awk -v head="  $1:" '$0 == head { on = 1; next } /^  [A-Za-z0-9_-]+:/ { on = 0 } on' "$CI"
}
require_the_anchor_job_to_block_a_merge() {
  ANCHORS="$(job_block anchors)"
  ACTION="$(job_block action)"
  VERIFY='        run: sh smith-axiom-identifier/scripts/verify-anchors.sh'
  [ -n "$ANCHORS" ] || fail "ci.yml has no job anchors"
  OFFLINE="$(printf '%s\n' "$ANCHORS" | step_block 'name: Check anchors offline')"
  SIGNED="$(printf '%s\n' "$ANCHORS" | step_block 'name: Check anchors and their signatures')"
  printf '%s\n' "$OFFLINE" | grep -qxF "$VERIFY" || fail "the job anchors does not check anchors offline"
  printf '%s\n' "$OFFLINE" | grep -qxF "        if: github.event_name == 'pull_request'" || fail "the offline check does not run on a pull request"
  printf '%s\n' "$SIGNED" | grep -qxF "$VERIFY --signatures" || fail "the job anchors does not check signatures"
  printf '%s\n' "$SIGNED" | grep -qxF "        if: github.event_name == 'push'" || fail "the signature check does not run on a push"
  printf '%s\n' "$ANCHORS" | grep -qxF '          fetch-depth: 0' || fail "the job anchors has no full history"
  printf '%s\n' "$ANCHORS" | grep -qE '^    if:|continue-on-error:|needs:|npm ' && fail "the job anchors can be skipped, ignored or follow npm code"
  printf '%s\n' "$CHECK_JOB" | grep -q 'verify-anchors' && fail "the job check, which runs pi, checks anchors"
  printf '%s\n' "$ACTION" | grep -qxF '    needs: anchors' || fail "the job action does not need the job anchors"
  printf '%s\n' "$ACTION" | grep -qxF '    if: always()' || fail "the job action is skipped, and so passes, when the job anchors fails"
  printf '%s\n' "$ACTION" | grep -qE '^    continue-on-error:' && fail "the job action ignores its failure"
  GATE="$(printf '%s\n' "$ACTION" | step_block 'needs.anchors.result')"
  printf '%s\n' "$GATE" | grep -qxF "        if: always() && needs.anchors.result != 'success'" || fail "the job action has no step that runs when the job anchors did not succeed"
  [ "$(printf '%s\n' "$GATE" | grep -w exit)" = '          exit 1' ] || fail "that step does not fail the job action"
  printf '%s\n' "$GATE" | grep -q 'continue-on-error:' && fail "that step ignores its failure"
}
require_the_anchor_job_to_block_a_merge

# The test itself: each broken copy of the files must fail it, and a good copy must pass it.
if [ -z "${CI_FILE:-}${LOCK_FILE:-}" ]; then
  SCRATCH="$(scratch_folder)" || fail "mktemp"
  USES="$(printf '%s\n' "$STEP" | sed -E 's/^ +(- )?//')"
  must_fail() { # name, ci file, lock file
    CI_FILE="$2" LOCK_FILE="$3" sh "$0" > "$SCRATCH/out" 2>&1 && fail "the test accepts $1"
    grep -q '^FAIL:' "$SCRATCH/out" || fail "the test did not fail on $1 with a FAIL line: $(cat "$SCRATCH/out")"
  }
  add_after_uses() { awk -v add="$1" '{ print } /uses: github\/gh-actions-lock@/ { print add }' "$CI"; }
  add_after_uses '        with: {args: --verify-local}' > "$SCRATCH/flow-args.yml"
  must_fail "args in flow style" "$SCRATCH/flow-args.yml" "$LOCK"
  awk '/name: Check the actions lockfile/ { print "      - if: false"; print "        name: Check the actions lockfile"; next } { print }' "$CI" > "$SCRATCH/first-key-if.yml"
  must_fail "a step that starts with if" "$SCRATCH/first-key-if.yml" "$LOCK"
  awk -v uses="$USES" '/name: Check the actions lockfile/ { skip = 2 } skip > 0 { skip--; next } /^  action:/ { print "  build-2:"; print "    runs-on: ubuntu-latest"; print "    steps:"; print "      - name: Check the actions lockfile"; print "        " uses } { print }' "$CI" > "$SCRATCH/other-job.yml"
  must_fail "the step in another job" "$SCRATCH/other-job.yml" "$LOCK"
  awk -v ref="        - '$REF'" '$0 == ref { next } { print } END { print "    '"'.github/workflows/other.yml'"':"; print ref }' "$LOCK" > "$SCRATCH/lock-other-workflow"
  must_fail "the action listed under another workflow" "$CI" "$SCRATCH/lock-other-workflow"
  awk -v ref="    '$REF':" '$0 == ref { on = 1 } on && /commit:/ { sub(/sha1-[0-9a-f]+/, "sha1-abc"); on = 0 } { print }' "$LOCK" > "$SCRATCH/lock-short-commit"
  must_fail "a short commit on the action" "$CI" "$SCRATCH/lock-short-commit"
  broken_ci() {
    awk "$2" "$CI" > "$SCRATCH/broken.yml"
    must_fail "$1" "$SCRATCH/broken.yml" "$LOCK"
  }
  broken_ci "a pi install outside GITHUB_PATH" '!/GITHUB_PATH/'
  broken_ci "a pi install in another folder" '!/working-directory: .github\/pi/'
  broken_ci "no step that requires pi" '!/run: command -v pi$/'
  for key in 'if: false' 'continue-on-error: true'; do
    broken_ci "$key on the pi install" "{ print } /name: Install pi/ { print \"        $key\" }"
    broken_ci "$key on the pi requirement" "{ print } /name: Require pi/ { print \"        $key\" }"
  done
  broken_ci "no offline anchor check" '!/verify-anchors.sh$/'
  broken_ci "no signature check" '!/verify-anchors.sh --signatures$/'
  broken_ci "an action job that does not need anchors" '!/^    needs: anchors$/'
  broken_ci "an action job skipped with anchors" '!/^    if: always\(\)$/'
  broken_ci "a gate that does not fail" '!/^          exit 1$/'
  broken_ci "a gate that accepts a skipped anchors job" '{ sub(/anchors.result != .success./, "anchors.result == \047failure\047"); print }'
  for key in 'if: false' 'continue-on-error: true'; do
    broken_ci "$key on the anchors job" "{ print } /^  anchors:\$/ { print \"    $key\" }"
  done
  broken_ci "continue-on-error on the action job" '{ print } /^  action:$/ { print "    continue-on-error: true" }'
  broken_ci "swapped anchor events" '/if: github.event_name == .pull_request./ { sub(/pull_request/, "push"); print; next } /if: github.event_name == .push./ { sub(/push/, "pull_request") } { print }'
  broken_ci "a gate that exits 0 first" '/anchor job succeeded/ { gate = 1 } gate && /exit 1$/ { print "          exit 0" } { print }'
  broken_ci "an anchor check beside pi" '{ print } /run: command -v pi$/ { print "      - run: sh smith-axiom-identifier/scripts/verify-anchors.sh" }'
  # a good copy under the override variables passes and does not run the extension on the repository
  cp "$CI" "$SCRATCH/good.yml"
  cp "$LOCK" "$SCRATCH/good.lock"
  CI_FILE="$SCRATCH/good.yml" LOCK_FILE="$SCRATCH/good.lock" sh "$0" > "$SCRATCH/out" 2>&1 || fail "the test rejects a good copy: $(cat "$SCRATCH/out")"
  grep -q '^SKIP: gh actions-lock --no-fix, CI_FILE or LOCK_FILE' "$SCRATCH/out" || fail "the test ran the extension on the repository for a selected copy"
fi
echo "PASS: ci.yml lockfile check"
