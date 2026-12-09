# Spec: smith-axiom-identifier scripts

Authoritative code: `smith-axiom-identifier/scripts/verify-anchors.sh`. Test:
`tests/smith-axiom-identifier/scripts/verify-anchors.sh`. The erasing-calls
rule lives in `smith-ctx-claude/scripts/tests/erasing-calls.test.sh` and its
`erasing-calls.allowlist`.

## NE-1 The check erases nothing

The check shall call no erasing command, in a trap or elsewhere, and shall
leave its scratch folder to the operating system.

- Given a checkout of the repository and a `PATH` whose first entry holds a
  recording stand-in for the erasing command
- When `verify-anchors.sh` checks a repository whose anchors are correct
- Then it exits 0 and the stand-in's log is empty.

## NE-2 The allowlist holds no entry for the check

The erasing-calls allowlist shall hold no line for
`smith-axiom-identifier/scripts/verify-anchors.sh` or for its test.

- Given the allowlist after this change
- When `sh smith-ctx-claude/scripts/tests/erasing-calls.test.sh` runs
- Then it prints `erasing-calls: PASS` and reports no stale entry.
