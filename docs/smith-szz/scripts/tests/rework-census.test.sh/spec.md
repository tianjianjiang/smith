# Spec: rework-census test failure line

Authoritative code: `tests/smith-maintainability-rework/scripts/rework-census.sh`,
`smith-maintainability-rework/scripts/rework-census.mjs`.

## §fail-line-visible

**EARS**: When the census exits non-zero during a test run, the test shall
write its `FAIL: census exited non-zero for: «arguments»` line to standard
error, not into the captured census output.

**GWT**:
- Given the test's `run()` helper and an option the census rejects
- When `run --bogus 1` is called with its standard output discarded
- Then the `FAIL: census exited non-zero for: --bogus 1` line is still on
  standard error

The test `tests/smith-maintainability-rework/scripts/rework-census.sh`
carries this out with the rejected option `--bogus`.
