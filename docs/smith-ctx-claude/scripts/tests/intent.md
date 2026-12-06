# Intent: tests of smith-ctx-claude that pass on the wrong state

## Problem

Several tests under `smith-ctx-claude/scripts/tests/` pass when the state they
judge is not the state they claim to judge:

- `checkout-provenance.test.sh`, `context-warning.test.sh` and
  `on-session-compact.test.sh` run `mktemp -d` without a check. If it fails,
  every fixture path becomes root-relative, and two of the files export an
  empty `CLAUDE_CONFIG_DIR`.
- The case "fable 5.1 uses 1M window" of `context-warning.test.sh` only checks
  that `critical` is absent, so a hook that prints nothing passes.
- The detached HEAD case of `spawn-ledger-report.test.sh` only checks that the
  report names the commit, whatever verdict it gives.
- The absent-config case of `subagent-contract-guard.test.sh` does not check
  that the config file was removed; the message it expects is the same for a
  missing file and for a file that holds no array.
- `quiet_git` of `run-affected.test.sh` leaves `GIT_DIR`, `GIT_WORK_TREE` and
  `GIT_INDEX_FILE` as the caller set them, so a run started by git inside a
  hook would stage the fake repository's files into another index. Four
  cases assert that a test did not run without checking that the selection
  succeeded.
- `run.sh` counts a test that prints `SKIP` and exits 0 as passed, and says
  nothing about it at the end of the run.

## Proposed outcome

- A failing `mktemp -d` stops each of the three tests before it uses the
  fixture root.
- Each case named above fails when the state it judges is wrong: a silent
  hook, a ledger that shows another record, a config file that is still there,
  a selection that failed, git variables that point elsewhere.
- `run.sh` ends with one line per test that printed `SKIP`, so a skipped test
  is visible beside `ALL PASS`. The exit status does not change.

## Affected users and systems

Whoever changes `smith-ctx-claude` and relies on its tests, and CI, which runs
`run.sh --all`.

## Constraints

- Test files stay where they are; the move to `tools/test/` has not happened.
- `enforce-clear*.test.sh` are not touched; another change owns them.
- Nothing is erased: files are moved aside (`smith-undoable`).

## Open questions

- Whether a test that prints `SKIP` should one day fail the run is not decided.
  The live evals skip on purpose when their switch is unset, so failing every
  skip would fail them; the summary line only makes a skip visible.
- Whether `affected` should run the selection with the caller's git variables
  unset is not decided; only the helper that builds the fake repositories does.

## Out of scope

- The reported random failures of `context-warning.test.sh` and
  `on-session-compact.test.sh` under parallel runs: not reproduced (see
  `docs/smith-ctx-claude/scripts/lib-context.sh/intent.md`, the section of
  2026-12-06). The related `printf` write error of `session_key` is fixed in
  `lib-context.sh`.
- The fixture root of the review receipt test: `verify-review-receipt.test.sh`
  in `smith-preflight/scripts/tests/` already stops when `mktemp -d` fails.
- Negative assertions of `run-affected.test.sh` that follow a positive `ran`
  check or a status check in the same case: the selection is already proven
  there. Cases that expect a failing run assert the status and the message.
- `mktemp -d` calls of other test files, which were not searched.

## Section of 2026-12-06: no lint for `rm` in skill text

### Problem

Nothing in the tests warns when Markdown skill text tells an agent to run
`rm`. `erasing-calls.test.sh` scans code files only, and `erase-guard.mjs`
denies the call at run time, not in text. Three options were open: a
heuristic lint with a stated limit, an allowlist that flags every `rm` word,
or no lint.

### Proposed outcome

No lint is added. The decision and its reasons are in
`adr/2026-12-06-no-rm-text-lint.md`.

### Evidence

At `origin/main`, a heuristic that flags `rm` at a line start, after a
shell operator, after `xargs`, `-exec`, `then`, `do` or `$(`, or after
"run", "use", "with" or "execute" in a code span, finds one line in all
tracked Markdown: step 28 of `smith-ctx-claude/references/HOOKS.md`, a probe
that runs `rm probe.txt` to confirm that `erase-guard.mjs` denies it. The
heuristic cannot tell that probe from an instruction to erase files, so a
lint built on it fails on a correct line from its first run. A pattern that
flags every `rm` word fails on the 28 tracked lines outside `docs/` that
carry the word, which are prose.

### Open questions

- Whether skill text should be scanned once a way exists to tell a probe of
  the guard from an instruction. Not decided; the lint can be added later
  without changing anything built now.

### Out of scope

- Rewording step 28 of `HOOKS.md`: it is correct and outside this subject.
