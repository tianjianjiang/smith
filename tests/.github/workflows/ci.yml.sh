#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
CI="${CI_FILE:-$ROOT/.github/workflows/ci.yml}"
LOCK="${LOCK_FILE:-$ROOT/.github/workflows/actions.lock}"
fail() { echo "FAIL: $1"; exit 1; }

# The steps of the job check, from its header to the next job header.
CHECK_JOB="$(awk '/^  check:/ { on = 1; next } /^  [a-z]+:/ { on = 0 } on' "$CI")"
[ -n "$CHECK_JOB" ] || fail "ci.yml has no job check"

# The step blocks of the job check that run the extension; a block starts at a line "      - ".
BLOCK="$(printf '%s\n' "$CHECK_JOB" | awk '/^      - / { if (hit) print block; block = ""; hit = 0 } { block = block $0 "\n" } /uses: github\/gh-actions-lock@/ { hit = 1 } END { if (hit) print block }')"

# §lock-check-step
STEP="$(printf '%s\n' "$BLOCK" | grep -E '^ +(- )?uses: github/gh-actions-lock@verify/v[0-9]+\.[0-9]+\.[0-9]+$')" ||
  fail "the job check has no step that runs github/gh-actions-lock at a verify/vX.Y.Z tag"
[ "$(printf '%s\n' "$STEP" | grep -c .)" = 1 ] || fail "the job check runs the lockfile check more than once"

# §lock-check-is-frozen: the default mode is --verify, so no args may change it
printf '%s\n' "$BLOCK" | grep -qE '^ +args:' && fail "the lockfile check step passes args"

# §lock-check-always-runs: no condition on the step, none on the job
printf '%s\n' "$BLOCK" | grep -qE '^ +if:' && fail "the lockfile check step has an if: condition"
awk '/^  check:/ { on = 1; next } /^  [a-z]+:/ { on = 0 } on && /^    if:/ { bad = 1 } END { exit !bad }' "$CI" &&
  fail "the job check has an if: condition"
awk '/^on:/ { on = 1; next } /^[a-z]/ { on = 0 } on' "$CI" | grep -q 'pull_request:' || fail "ci.yml does not run on pull_request"
awk '/^on:/ { on = 1; next } /^[a-z]/ { on = 0 } on' "$CI" | grep -q 'branches: \[main\]' || fail "ci.yml does not run on push to main"

# §lock-check-is-read-only
grep -qE '^ +[a-z-]+: write$' "$CI" && fail "ci.yml grants a write permission"
grep -qE '^  contents: read$' "$CI" || fail "ci.yml does not grant contents: read at the top"

# §lock-check-is-locked: the action is recorded in the lockfile, workflow and dependency
REF="$(printf '%s\n' "$STEP" | sed -E 's/^ +(- )?uses: //')"
grep -qF "        - '$REF'" "$LOCK" || fail "actions.lock does not list $REF under ci.yml"
grep -qF "    '$REF':" "$LOCK" || fail "actions.lock has no dependency entry for $REF"
grep -qE "^        commit: 'sha1-[0-9a-f]{40}'$" "$LOCK" || fail "actions.lock has no full commit hash"

# §lock-is-valid: the extension's own read-only check, when it is installed
if command -v gh > /dev/null 2>&1 && gh actions-lock --version > /dev/null 2>&1; then
  (cd "$ROOT" && gh actions-lock --no-fix > /dev/null 2>&1) || fail "gh actions-lock --no-fix rejects the lockfile"
else
  echo "SKIP: gh actions-lock --no-fix, the extension is not installed"
fi
echo "PASS: ci.yml lockfile check"
