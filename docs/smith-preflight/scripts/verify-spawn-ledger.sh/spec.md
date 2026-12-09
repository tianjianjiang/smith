# smith-preflight spawn-ledger probe — Spec

> The why is in `intent.md`; the order of work is in `plan.md`. The script is
> `smith-preflight/scripts/verify-spawn-ledger.sh`, the test is
> `tests/smith-preflight/scripts/verify-spawn-ledger.sh`. Verdict rules are
> those of `smith-ctx-claude/scripts/lib/spawn-ledger.mjs`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §probe-in-script

**EARS**: The spawn-ledger probe line of `smith-preflight/SKILL.md` shall
run `smith-preflight/scripts/verify-spawn-ledger.sh`, and the tool grant of
`SKILL.md` shall allow it.

**GWT**:
- Given `smith-preflight/SKILL.md`
- When the test extracts its one `verify-spawn-ledger.sh` probe line and its
  `allowed-tools` line
- Then the line is a live-state command and the grant covers it

## §verdict-pass

**EARS**: While the ledger of the checkout records only checked spawns, the
probe shall print `subagent-contract PASS`.

**GWT**:
- Given a fixture checkout with a ledger of checked spawns
- When the probe line runs with the configuration folder set, and again
  with it unset and `HOME` holding the skills
- Then both runs print a line starting `subagent-contract PASS` and equal
  the output of the former inline line

## §verdict-fail

**EARS**: While the ledger records a spawn that cannot be shown checked,
the probe shall print `subagent-contract FAIL:unchecked-spawn(«reason»)`.

**GWT**:
- Given a ledger that holds an unchecked spawn
- When the probe line runs in both configuration forms
- Then it prints `subagent-contract FAIL:unchecked-spawn(opt-out)` and
  equals the former inline line

## §verdict-no-ledger

**EARS**: While no ledger exists for the checkout, the probe shall print
`subagent-contract SKIP:no-ledger`.

**GWT**:
- Given a guard installed and no ledger file
- When the probe line runs in both configuration forms
- Then it prints `subagent-contract SKIP:no-ledger` and equals the former
  inline line

## §probe-unavailable

**EARS**: If no guard is installed at the skills path, the probe shall print
`subagent-contract PROBE-UNAVAILABLE — this profile has no guard installed at its skills path`.

**GWT**:
- Given a configuration folder with no `smith-ctx-claude` skill
- When the probe line runs
- Then it prints exactly that text and equals the former inline line
