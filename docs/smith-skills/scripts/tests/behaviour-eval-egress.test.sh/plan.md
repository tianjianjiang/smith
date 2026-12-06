# Plan: removal of the chain is asserted from the log (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-skills/scripts/tests/behaviour-eval-egress.test.sh`: a helper
  `chain_removed` next to `removed_anything`, used by the two cases.
- `docs/smith-skills/scripts/tests/behaviour-eval-egress.test.sh/`: these
  documents. No ADR: the change takes no decision that outlives it.

## Order of work

1. `docs(smith-skills): add intent, spec and plan for egress test`.
2. `test(smith-skills): assert no chain removal in egress up cases`.

## Risks

- The `-X` pattern must match the line the fake logs (`iptables ... -X
  SMITH-EGRESS`, or the long form `--delete-chain`); the Proof below shows it matching a stand-in.

## Proof

Run in the repository root.

1. Stand-in: copy the test and the script to an OS temporary folder, make the
   script call `iptables -X` on the refused path, run the copy. Expected: the
   cases named in EG-1 and EG-2 print `FAIL: an up refused for an existing
   chain must not ask to remove that chain` (EG-1) or the matching EG-2
   message. With a fake that applies `-X`, the older marker check fails
   first; the new line fails alone only when the fake does not apply `-X`.
2. `sh smith-skills/scripts/tests/behaviour-eval-egress.test.sh`. Expected:
   success, no `FAIL`.
3. `sh smith-skills/scripts/tests/run-all.sh`. Expected: success.

## Definition of done

What the repository requires of every change: `smith-dev` quality gates,
`smith-preflight` GO, and a converged `smith-review` with its receipt.
