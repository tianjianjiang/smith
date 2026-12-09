# smith-preflight spawn-ledger probe — Intent

## Problem

`smith-preflight/SKILL.md` reads the subagent spawn ledger with one long
inline `node -e` line that imports `spawn-ledger-report.mjs` through the
configuration folder, falling back to `$HOME/.claude`. No test runs that
line. `tests/smith-ctx-claude/scripts/spawn-ledger-report.sh` tests the
report script alone, so a break in the line (a wrong path, a lost fallback,
a changed unavailable text) would pass every test and reach preflight.

The probe beside it, the review receipt, already lives in a script
(`smith-preflight/scripts/verify-review-receipt.sh`) with its own test.

## Proposed outcome

The spawn-ledger probe becomes a script in `smith-preflight/scripts/`, and
`SKILL.md` runs that script. A test runs the line of `SKILL.md` and shows it
prints the same verdicts the inline line printed, for a ledger that passes,
a ledger that fails, no ledger, and no guard installed.

## Affected users and systems

- Anyone who runs `/smith-preflight`: the same verdict lines appear.
- Maintainers: the probe is now covered by a test.
- `smith-preflight/SKILL.md` (probe line and its tool grant) changes;
  `smith-ctx-claude/scripts/spawn-ledger-report.mjs` does not.

## Constraints

- Verdicts and the `PROBE-UNAVAILABLE` text stay word for word.
- The skills path is still found through the configuration folder with the
  `$HOME/.claude` fallback.
- The probe still runs in the normal permission mode (it needs a tool grant
  like its sibling).

## Open questions

- None.

## Out of scope

- The ledger does not record Orca workers, so a run under them prints
  `SKIP:no-ledger`. That is known and is not changed here.
- No ADR: no decision outlives the change; it follows the precedent of the
  review-receipt probe.
