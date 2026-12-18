# tools/test/run.sh full-run record — Spec

> The why is in `intent.md`; the order of work is in `plan.md`. The code is
> `tools/test/run.sh`, the test is `tests/tools/test/run.sh`. The reader is
> specified in `docs/smith-preflight/scripts/verify-test-run.sh/spec.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §record-location

**EARS**: When `run.sh --all` finishes a run inside a git checkout, the
runner shall write the record to the file `smith-test-run` in that
checkout's git directory, replacing the previous record in one step.

**GWT**:
- Given a scratch git repository holding one passing test
- When `sh run.sh --all` runs in it
- Then `git rev-parse --absolute-git-dir` names a folder holding
  `smith-test-run`, and `git status --porcelain` lists nothing new

## §record-fields

**EARS**: The record shall hold the lines `tree`, `result` (`PASS` or
`FAIL`), `reason` (only for `FAIL`: `tests-failed`, `tree-changed`, `interrupted`,
`no-tree-snapshot`), `skipped` (a count), one
`skipped_test` line per skipped test, `platform` (the output of
`uname -s`), `started` and `ended` (UTC, ISO 8601).

**GWT**:
- Given a scratch repository with one passing test and one test that prints
  `SKIP` and exits 0
- When `sh run.sh --all` runs
- Then the record says `result=PASS`, `skipped=1`, names the skipped test,
  holds the platform, and `tree` equals the tree id that git gives the
  committed content

## §record-fail

**EARS**: When a test fails in a `--all` run, the runner shall write
`result=FAIL` and `reason=tests-failed`.

**GWT**:
- Given a passing record, then a failing test added and committed
- When `sh run.sh --all` runs
- Then the record says `result=FAIL` and `reason=tests-failed` for the new
  tree

## §record-tree-changed

**EARS**: When the tree at the end of a `--all` run differs from the tree at
its start, the runner shall write `result=FAIL`, `reason=tree-changed` and
the start tree.

**GWT**:
- Given a scratch repository whose test writes a new file into the working
  tree
- When `sh run.sh --all` runs
- Then the record says `result=FAIL`, `reason=tree-changed` and the tree of
  the start

## §tree-key

**EARS**: The runner shall take the tree as the git tree id of the working
tree: the content of `HEAD`, the changes of tracked files and the untracked
files that git does not ignore, computed in a temporary index.

**GWT**:
- Given a clean checkout, then an uncommitted edit
- When `--all` runs in each state
- Then the first record's tree equals `git rev-parse HEAD^{tree}`, the
  second differs from it, and `git status --porcelain` is unchanged

## §tree-before-listing

**EARS**: The runner shall take the tree at the start of the run before it
lists the tests, so that every test in the recorded tree is in the list or
the end tree differs.

**GWT**:
- Given `tools/test/run.sh`
- When a reader follows the `--all` path
- Then `begin_record` (the start tree) runs before `list_tests`; a race is
  not tested, the order is checked by reading

## §interrupted-record

**EARS**: Before any test runs, in a checkout, the runner shall replace the
record with `result=FAIL` and `reason=interrupted` for the start tree, and
shall stop with exit 1 before any test when it cannot write that record. A
run that is interrupted therefore leaves a `FAIL` record, never the older
`PASS`.

**GWT**:
- Given a passing record and a test that reads the record while it runs
- When `sh run.sh --all` runs
- Then the test sees `result=FAIL` and `reason=interrupted`, and the record
  afterwards says `result=PASS`
- Given a checkout whose git directory cannot be written
- When `sh run.sh --all` runs
- Then it exits non-zero and no test runs

## §final-write-fails

**EARS**: When the final record cannot be written after the tests ran, the
runner shall exit non-zero, shall not print `ALL PASS`, and shall leave the
`FAIL` record of `§interrupted-record` in place.

**GWT**:
- Given a test that makes the git directory unwritable while it runs
- When `sh run.sh --all` runs
- Then it exits non-zero, prints no `ALL PASS`, and the record still says
  `reason=interrupted`

## §known-limits

**EARS**: The record shall attest the tree at the start and at the end of
the run, not its content in between.

**GWT**:
- Given a tracked file that changes during the run and is restored before
  the end snapshot
- When the run ends
- Then the record is `PASS`; this is a known limit, as are a hidden edit
  (`git update-index --assume-unchanged`) and two full runs at once in one
  checkout

## §no-snapshot

**EARS**: When git cannot make the start tree (for example a required clean
filter fails), the runner shall replace the record with `result=FAIL`,
`reason=no-tree-snapshot` and an empty `tree`, and keep it after the run.

**GWT**:
- Given a passing record and a required clean filter that fails
- When `sh run.sh --all` runs
- Then the record says `result=FAIL` and `reason=no-tree-snapshot`

## §other-modes

**EARS**: `--list`, `--jobs`, an explicit list of tests and the
changed-tests run without arguments shall write no record.

**GWT**:
- Given a scratch repository with no record
- When each of those modes runs
- Then no `smith-test-run` file exists afterwards

## §fallback-is-full

**EARS**: When `run-affected.sh` falls back to the full suite, the record
shall be written by that `run.sh --all` run.

**GWT**:
- Given a scratch repository and a base ref that has no merge base with
  `HEAD`
- When `sh run.sh` runs without arguments
- Then a record exists with `result=PASS`

## §not-a-checkout

**EARS**: Outside a git checkout the runner shall write no record.

**GWT**:
- Given a folder holding the runner and a passing test, outside any
  repository
- When `sh run.sh --all` runs
- Then it prints `ALL PASS` and creates no `smith-test-run` file
