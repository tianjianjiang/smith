# Spec: removal of the chain is asserted from the log (behaviour-eval-egress.test.sh)

Test: `smith-skills/scripts/tests/behaviour-eval-egress.test.sh`. Script
under test: the egress script it names in `SCRIPT`.

## EG-1 Existing chain stays

If `up` is refused because the chain already exists, then the test shall fail
when the invocation log holds an `iptables -X` call.

- Given the chain already exists
- When `up` runs and exits 3
- Then the log holds no `iptables ... -X` line, and the case fails if one
  appears.

## EG-2 Half-built chain stays

If a rule fails after the chain was created, then the test shall fail when
the invocation log holds an `iptables -X` call.

- Given appending a rule fails
- When `up` runs and exits 4
- Then the log holds no `iptables ... -X` line, and the case fails if one
  appears.

## EG-3 Healthy run unchanged

While the script behaves as before, the test shall pass.

- Given no change to the script
- When the test runs
- Then it ends with its usual success line.
