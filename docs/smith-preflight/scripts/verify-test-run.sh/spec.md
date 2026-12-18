# smith-preflight local-test-run probe — Spec

> The why is in `intent.md`; the order of work is in `plan.md`. The script is
> `smith-preflight/scripts/verify-test-run.sh`, the test is
> `tests/smith-preflight/scripts/verify-test-run.sh`. The record it reads is
> specified in `docs/tools/test/run.sh/spec.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.
`/smith-preflight` runs in every repository, so the runner's absence is the
one case that is not applicable. Every verdict line starts `tests-run-locally`, as `review-converged` does.

## §probe-in-skill

**EARS**: The Local test run probe line of `smith-preflight/SKILL.md` shall
run `smith-preflight/scripts/verify-test-run.sh`, and the tool grant of
`SKILL.md` shall allow it.

**GWT**:
- Given `smith-preflight/SKILL.md`
- When the test extracts its one `verify-test-run.sh` live-state line and
  its `allowed-tools` line
- Then the line is a live-state command and the grant covers it

## §verdict-pass

**EARS**: While the checkout is clean and its record says the last full run
passed on this platform for the tree of `HEAD`, the probe shall print
`tests-run-locally PASS`.

**GWT**:
- Given a scratch repository whose `--all` run passed on a clean tree
- When the probe runs in it
- Then it prints a line starting `tests-run-locally PASS` and exits 0

## §verdict-no-record

**EARS**: While the checkout has no record, the probe shall print
`tests-run-locally FAIL:no record`.

**GWT**:
- Given a scratch repository that no `--all` run has touched
- When the probe runs in it
- Then it prints `tests-run-locally FAIL:no record…` and exits 1

## §verdict-failed-run

**EARS**: While the record says the run failed, the probe shall print
`tests-run-locally FAIL:failed run («reason»)` with the recorded reason.

**GWT**:
- Given a scratch repository whose `--all` run failed
- When the probe runs in it
- Then it prints `tests-run-locally FAIL:failed run (tests-failed)`

## §verdict-other-tree

**EARS**: While the tree of `HEAD` differs from the recorded tree, the probe
shall print `tests-run-locally FAIL:other tree`.

**GWT**:
- Given a passing record, then a further commit that changes a file
- When the probe runs
- Then it prints `tests-run-locally FAIL:other tree…`

## §verdict-other-platform

**EARS**: While the recorded platform differs from `uname -s`, the probe
shall print `tests-run-locally FAIL:other platform`.

**GWT**:
- Given a passing record whose `platform` line names another system
- When the probe runs
- Then it prints `tests-run-locally FAIL:other platform…`

## §verdict-uncommitted

**EARS**: While the checkout holds uncommitted or untracked changes, the
probe shall print `tests-run-locally FAIL:uncommitted changes`.

**GWT**:
- Given a passing record and then an untracked file
- When the probe runs
- Then it prints `tests-run-locally FAIL:uncommitted changes…`

## §one-snapshot

**EARS**: The probe shall read the record once and take every field from
that copy, and shall print `tests-run-locally FAIL:git status failed` when
`git status` exits non-zero.

**GWT**:
- Given a passing record and a truncated `.git/index`
- When the probe runs
- Then it prints `tests-run-locally FAIL:git status failed`; the single read
  is checked by reading the script

## §read-only

**EARS**: The probe shall change no file and run no test.

**GWT**:
- Given a scratch repository with a passing record
- When the probe runs
- Then the record and `git status --porcelain` are the same as before

## §no-runner

**EARS**: Where the top level of the checkout has no `tools/test/run.sh`,
the probe shall print `tests-run-locally N/A:no-runner` and exit 0; no other
case gives `N/A`.

**GWT**:
- Given a scratch repository without `tools/test/run.sh`
- When the probe runs in it
- Then it prints `tests-run-locally N/A:no-runner` and exits 0

## §not-a-checkout

**EARS**: If the folder is not a git checkout, the probe shall print
`tests-run-locally FAIL:not a git checkout`.

**GWT**:
- Given a folder outside any repository
- When the probe runs there
- Then it prints `tests-run-locally FAIL:not a git checkout`
