# smith-preflight anchor-signatures probe grant — Spec

> The why is in `intent.md`; the order of work is in `plan.md`. The test is
> `smith-preflight/scripts/tests/anchor-signatures.test.sh`; the grants are
> the `allowed-tools` line of `smith-preflight/SKILL.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §grant

**EARS**: The `allowed-tools` line of `smith-preflight/SKILL.md` shall
grant `Bash(sh *smith-preflight/scripts/anchor-signatures.sh*)`.

**GWT**:
- Given `smith-preflight/SKILL.md`
- When the test reads its first `allowed-tools:` line
- Then the line contains `Bash(sh *smith-preflight/scripts/anchor-signatures.sh*)`;
  the test fails otherwise

## §probe-line

**EARS**: While `smith-preflight/SKILL.md` runs `anchor-signatures.sh` from
a `!` live-state line, the test shall require exactly one such line.

**GWT**:
- Given `smith-preflight/SKILL.md`
- When the test counts the lines that hold both
  `smith-preflight/scripts/anchor-signatures.sh` and `` !` ``
- Then the count is 1; the test fails on 0 or on more than 1
