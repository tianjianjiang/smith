# Intent: refused `up` must not take the chain down (behaviour-eval-egress.test.sh)

## Problem

Two cases of `smith-skills/scripts/tests/behaviour-eval-egress.test.sh` claim
that an `up` which fails leaves the egress chain alone, but they only check
that the fake's chain marker file still exists:

- the case "an up refused for an existing chain must leave that chain in
  place";
- the case "the fake must leave the half-built chain, which the caller has to
  take down".

If the script under test deleted the chain (`iptables -X`) and the fake did
not apply it, or the fake kept the marker for another reason, both cases
would still pass. The invocation log is the record of what the script asked
for, and these cases do not read it.

## Proposed outcome

Both cases also fail when the invocation log holds an `iptables -X` of the
chain.

## Affected users and systems

Whoever runs `smith-skills/scripts/tests/behaviour-eval-egress.test.sh` or
`smith-skills/scripts/tests/run-all.sh`. The script under test is not changed.

## Constraints

Test-only change; the assertions stay small and local.

## Open questions

None.

## Out of scope

- The `down` cases that check the chain stays in place after a refusal: they
  expect no change either, and are not part of this change.
