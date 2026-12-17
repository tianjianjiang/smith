#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../../tools/test/helpers/scratch.sh"
FIXTURE="$HERE/../../../../tools/test/helpers/anchor-fixture.sh"
CHECK="$HERE/../../../../smith-axiom-identifier/scripts/verify-anchors.sh"
WORK="$(scratch_folder)"
FAILURES=0

fail() {
  echo "FAIL: $1"
  FAILURES=$((FAILURES + 1))
}

pass() { echo "PASS: $1"; }

out="$(sh "$FIXTURE" "$WORK/valid" valid 2>&1)"
status=$?
if [ "$status" != 0 ]; then
  fail "valid: the helper exited $status: $out"
else
  out="$(sh "$CHECK" "$WORK/valid" 2>&1)"
  status=$?
  if [ "$status" = 0 ] && printf '%s\n' "$out" 2>/dev/null | grep -q -- '1 anchors and 0 pointers checked, 0 problems'; then
    pass "valid: the check passes the fixture"
  else
    fail "valid: expected exit 0 and one anchor checked, got $status: $out"
  fi
fi

out="$(sh "$FIXTURE" "$WORK/stale" stale 2>&1)"
status=$?
if [ "$status" != 0 ]; then
  fail "stale: the helper exited $status: $out"
else
  out="$(sh "$CHECK" "$WORK/stale" 2>&1)"
  status=$?
  if [ "$status" = 1 ] && printf '%s\n' "$out" 2>/dev/null | grep -q -- 'does not match its section'; then
    pass "stale: the check fails the fixture on its anchor"
  else
    fail "stale: expected exit 1 and 'does not match its section', got $status: $out"
  fi
fi

if git -C "$WORK/valid" diff --quiet HEAD && [ -z "$(git -C "$WORK/valid" status --porcelain)" ]; then
  pass "valid: the fixture is committed and clean"
else
  fail "valid: the fixture has uncommitted changes"
fi

out="$(sh "$FIXTURE" "$WORK/other" odd 2>&1)"
status=$?
if [ "$status" = 2 ] && printf '%s\n' "$out" 2>/dev/null | grep -q -- '^usage:' && [ ! -e "$WORK/other" ]; then
  pass "an unknown kind exits 2 with the usage and makes nothing"
else
  fail "an unknown kind: expected exit 2, a usage line and no folder, got $status: $out"
fi

out="$(sh "$FIXTURE" 2>&1)"
status=$?
if [ "$status" = 2 ] && printf '%s\n' "$out" 2>/dev/null | grep -q -- '^usage:'; then
  pass "no arguments exit 2 with the usage"
else
  fail "no arguments: expected exit 2 and a usage line, got $status: $out"
fi

if [ "$FAILURES" = 0 ]; then
  echo "anchor-fixture: all tests pass"
  exit 0
fi
echo "anchor-fixture: $FAILURES tests failed"
exit 1
