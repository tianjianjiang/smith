# Spec: verify-anchors test write errors

Authoritative code: `tests/smith-axiom-identifier/scripts/verify-anchors.sh`.

## §verdicts-unchanged

**EARS**: While the redirect is in place, the test shall give the same pass and
fail verdicts as before.

**GWT**:
- Given the redirect on all seven pipes
- When `sh tests/smith-axiom-identifier/scripts/verify-anchors.sh` runs
- Then it prints `verify-anchors: all tests pass` and exits 0
