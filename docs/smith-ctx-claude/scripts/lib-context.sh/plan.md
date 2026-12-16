# Plan: plan state that belongs to one session

Implements `spec.md`. Where this plan and `spec.md` disagree, `spec.md` wins
and this file is corrected in the same commit.

## Files that change

- `smith-ctx-claude/scripts/lib-context.sh`: `plan_state_key` takes the key of
  `session_key`, with an optional second argument for the process id.
- `smith-checkpoint/scripts/write-checkpoint.sh`: `detect_active_plan` computes
  the key with `plan_state_key` and the Claude process id.
- `smith-mode-plan-claude/references/HOOKS.md`: the two sentences that say
  every session in a directory shares one state file.
- Tests: `tests/smith-ctx-claude/scripts/lib-context.sh` (new) and
  `tests/smith-checkpoint/scripts/write-checkpoint.sh`.
- This folder.

## Order of work

1. Documents (this folder), one commit.
2. Failing tests for each requirement of `spec.md`.
3. The change to `lib-context.sh` and `write-checkpoint.sh`; the tests pass.
4. `HOOKS.md`.

## Risks

- A new process (restart, resume, the background successor) finds no state file. The guess of
  `newest_adoptable_plan` covers it; a plan older than 24 hours is refused.
- If Claude Code changed its process id on `/compact`, the record would be
  lost there. The hooks' own documentation says it does not.
- State files already on disk are ignored and age out.

## Proof

- `sh tools/test/run.sh tests/smith-ctx-claude/scripts/lib-context.sh`
  prints one `PASS` line per requirement and exits 0; before the change it
  fails at `state-key-per-session`.
- `sh tools/test/run.sh tests/smith-checkpoint/scripts/write-checkpoint.sh`
  exits 0.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Definition of done

What `smith-dev` "Pre-PR Quality Gates" and "Before You Finish", `smith-preflight`
and `smith-review` already require of every change: the tests pass, the
secret scan is clean, `/smith-review` has converged, and `/smith-preflight`
reports `GO`.

## 2026-12-06: the hash step of the session key

### Files that change

- `smith-ctx-claude/scripts/lib-context.sh`: the `printf` of each hash
  pipeline in `session_key` writes its errors to `/dev/null`.
- `tests/smith-ctx-claude/scripts/lib-context.sh`: the case of
  `§session-key-silent`.
- This folder.

### Order of work

1. Documents, one commit.
2. The failing case, then the change; the case passes.

### Risks

- A `printf` that fails for a reason other than a closed pipe says nothing.
  The pipeline then ends with a failing status, as before, and the next hash
  command is tried; if none answers, `session_key` still reports that no hash
  command was found.

### Proof

- Before the change, `bash tests/smith-ctx-claude/scripts/lib-context.sh`
  fails at `session-key-silent-when-hash-command-fails` with
  `printf: Broken pipe`; after it, the file ends with `PASS: lib-context`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## 2026-12-06: the move-aside helpers, their report and their tests

### Files that change

- `smith-ctx-claude/scripts/lib-context.sh`: `SET_ASIDE_COUNT`; `move_file_to_temp`
  adds to it and returns a failure when the rename fails.
- `smith-ctx-claude/scripts/on-session-clear.sh`: see its own folder.
- Tests: the sections of `tests/smith-ctx-claude/scripts/lib-context.sh`
  that move a file to a temporary folder and that sweep the plans folder
  (new cases).
- This folder.

### Order of work

1. Documents, one commit.
2. The failing cases (the count), then the change; the cases pass.
3. The hook-level sweep test, which passes at once: it pins what exists.

### Risks

- The count is in the caller's shell. A call inside `$(...)` does not count;
  the hooks call the helpers directly.
- A sweep still leaves matching empty folders and `.set-aside.*` files; both
  are open questions in `intent.md`.

### Proof

- `bash tests/smith-ctx-claude/scripts/lib-context.sh` fails at
  `SET_ASIDE_COUNT must become 1` before the change and prints
  `PASS: move-to-temp` after it.
- `bash tests/smith-ctx-claude/scripts/lib-context.sh` prints
  `PASS: inject-plan-sweeps` as well; with the `.model-*` sweep line of
  `inject-plan.sh` commented out it fails at `.model-sweep-old`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.
