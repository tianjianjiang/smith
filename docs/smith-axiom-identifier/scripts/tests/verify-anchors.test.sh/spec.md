# Spec: verify-anchors test write errors

Authoritative code: `smith-axiom-identifier/scripts/tests/verify-anchors.test.sh`.

## §verdicts-unchanged

**EARS**: While the redirect is in place, the test shall give the same pass and
fail verdicts as before.

**GWT**:
- Given the redirect on all seven pipes
- When `sh smith-axiom-identifier/scripts/tests/verify-anchors.test.sh` runs
- Then it prints `verify-anchors: all tests pass` and exits 0
