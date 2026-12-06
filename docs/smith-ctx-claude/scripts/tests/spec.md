# Spec: tests of smith-ctx-claude that pass on the wrong state

> The why is in `intent.md`; the decisions are in `adr/`. The code under test
> is the test files themselves, in `smith-ctx-claude/scripts/tests/`, and
> `smith-ctx-claude/scripts/tests/run.sh`.

## §fixture-root-checked

**EARS**: When `mktemp -d` fails, `checkout-provenance.test.sh`,
`context-warning.test.sh` and `on-session-compact.test.sh` shall stop with a
`FAIL` line before they use the fixture root.

**GWT**:
- Given a `mktemp` on `PATH` that exits 1
- When each of the three tests runs
- Then each prints `FAIL: mktemp could not create a fixture folder` and exits
  non-zero

## §window-case-needs-output

**EARS**: When the hook prints nothing for a transcript of 510K tokens of
`claude-fable-5-1`, the case "fable 5.1 uses 1M window" of
`context-warning.test.sh` shall fail.

**GWT**:
- Given a hook that exits 0 and prints nothing for that transcript
- When `context-warning.test.sh` runs
- Then it fails at the case, with a message that says the hook must warn

## §detached-head-own-record

**EARS**: When the checkout is on a detached HEAD, `spawn-ledger-report.mjs`
shall count the records filed under that commit and not the checked records
of the branch.

**GWT**:
- Given a ledger with one checked record for the branch and one checked
  record for the detached commit
- When the report runs on the detached HEAD
- Then it says `subagent-contract PASS` and `1 spawn(s)`

## §absent-config-gone

**EARS**: When `subagent-contract-guard.test.sh` judges an absent exemption
config, it shall first prove that the config file was moved aside.

**GWT**:
- Given the config file of the case before it
- When the case sets it aside
- Then the case fails if the file still exists or the move failed

## §git-variables-ignored

**EARS**: When the caller exports `GIT_DIR`, `GIT_WORK_TREE` or
`GIT_INDEX_FILE`, `quiet_git` of `run-affected.test.sh` shall act on the
repository named by `-C` only.

**GWT**:
- Given the three variables point into another repository
- When `quiet_git` initialises, stages and commits in the fake repository
- Then the fake repository has the commit and the other repository has no
  staged file

## §selection-judged-before-absence

**EARS**: When `run-affected.test.sh` asserts that a test did not run, it
shall first assert that the selection exited 0, or that another test the same
selection must run did run.

**GWT**:
- Given the cases `substitution-argument`, `basename-of-zero`, `main-guard`
  and the second run of `defaulted-path`
- When `affected` fails before it runs anything
- Then each of them fails with "the selection must succeed before its choice
  is judged"

## §skipped-test-named

**EARS**: When a test run by `run.sh` exits 0 and prints a line that starts
with `SKIP`, `run.sh` shall print a `SKIPPED:` line that names the test before
`ALL PASS`, and the exit status shall stay 0.

**GWT**:
- Given one test that passes and one that prints `SKIP: nothing was checked`
  and exits 0
- When `run.sh --all` runs
- Then the output holds `SKIPPED:` and the second test's file name, none for
  the first, and `ALL PASS`; the exit status is 0

The tests are the files named above and `smith-ctx-claude/scripts/tests/run.test.sh`.
The decisions are `adr/2026-12-06-reset-hook-scanned-file.md` and
`adr/2026-12-06-name-skipped-tests.md`.

## §skill-text-rm-denied-at-run-time

Added 2026-12-06; the decision is `adr/2026-12-06-no-rm-text-lint.md`.

**EARS**: When a Bash tool call runs `rm`, `erase-guard.mjs` shall deny it and
name `/usr/bin/trash`, whatever text asked for the call.

**GWT**:
- Given the command `rm notes.txt`
- When `erase-guard.mjs` judges it
- Then it denies the call, the case `plain rm` of
  `smith-ctx-claude/scripts/tests/fixtures/erase-guard/commands.tsv`, run by
  `smith-ctx-claude/scripts/tests/erase-guard.test.sh`

No test scans skill text for `rm`; the reasons are in the ADR.
