# Plan: enforce-clear.sh hardening

Source: `intent.md` and `spec.md` in this folder.

## Files that change

- `smith-ctx-claude/scripts/enforce-clear.sh`
- `tests/smith-ctx-claude/scripts/enforce-clear.sh`
- `smith-mode-plan-claude/references/HOOKS.md` (the launch command line)
- this folder

## Order of work

A stack of three pull requests, each one signed commit:

1. Documents (this folder).
2. The repairs, EC-1 to EC-4 and EC-6: tests seen failing, then the code,
   and the launch command line in `HOOKS.md`.
3. The stop verdict, EC-5, alone: it changes when a successor is started,
   so it can be accepted or reverted on its own.

## Risks

- The tests that spell out the `claude` arguments change from
  `--name «name»` to `--name=«name»`; the real `claude` command line is
  assumed to accept the `=` form of an option.
- Unit 2 changes one more thing someone could notice: a restore flag found
  deeper in the flags folder was read and moved before, and is now treated
  as no restore flag.
- EC-5 (unit 3) changes the older path only when a stop record of another hook is
  the latest; an unknown format still dispatches as before.

## Proof

- `bash tests/smith-ctx-claude/scripts/enforce-clear.sh`: every line `PASS`, none `FAIL`.
- From unit 2 on, `git grep -n check_resume_allowed -- smith-ctx-claude`: no output.
- `tools/test/run.sh --all`: ends without a failure
  other than the known `test-inject-plan.sh` Tests 23 to 31.

## Definition of done

What the repository requires of every change: `smith-dev` quality gates,
`smith-preflight` GO, and a converged `smith-review` with its receipt.

## Update of 2026-12-15

Source: "Update of 2026-12-15" in `intent.md` and `spec.md`.

### Files that change

- `smith-ctx-claude/scripts/ctx-reset-state.sh` (lock)
- `smith-ctx-claude/scripts/enforce-clear.sh` (launcher, profile guard)
- `tests/smith-ctx-claude/scripts/ctx-reset-state.sh`,
  `tests/smith-ctx-claude/scripts/enforce-clear.sh` (new)
- `smith-ctx-claude/SKILL.md` "Stop Hook (60%)" and
  `smith-mode-plan-claude/references/HOOKS.md` "enforce-clear.sh (Stop)"
- `smith-ctx-claude/references/auto-context-reset/` (open questions answered,
  counts of recorded writes)
- this folder

### Order of work

A stack of three pull requests, each one signed commit:

1. Documents: this folder, and the corrections in
   `smith-ctx-claude/references/auto-context-reset/`.
2. The race: a test that starts 20 stops at once, seen failing, then the lock.
3. The Orca launch with the profile guard, tests first with `orca` and
   `claude` stubbed on `PATH`; the descriptions in `SKILL.md` and `HOOKS.md`.

### Risks

- The race test depends on timing. It repeats rounds, and its failure rate
  before the fix is reported.
- A lock left by a killed process: moved aside once its process is gone.
- The guard cannot see a shell function or alias that remaps `claude` in the
  terminal Orca opens; the limit is named in the ADR and in `HOOKS.md`.
- The shape of the reply of `orca agent launch --json` is known from its help
  only, so success is the exit status.

### Proof

- `bash tests/smith-ctx-claude/scripts/ctx-reset-state.sh`: every line
  `PASS`, including the overlapping stops.
- `bash tests/smith-ctx-claude/scripts/enforce-clear.sh`:
  every line `PASS`, none `FAIL`.
- `sh tools/test/run-affected.sh origin/main` and
  `sh tools/test/run.sh --all`: no failure other than the known
  `test-inject-plan.sh` Tests 23 to 31.

### Definition of done

What the repository requires of every change: `smith-dev` quality gates,
`smith-preflight` GO, and a converged `smith-review` with its receipt.

## Update of 2026-12-17

Source: "Update of 2026-12-17" in `intent.md` and `spec.md`.

### Files that change

- `smith-ctx-claude/scripts/ctx-reset-state.sh` (lock primitive, recovery,
  release)
- `tests/smith-ctx-claude/scripts/ctx-reset-state.sh` (PID guard, empty
  lock, stale guard tests)
- this folder

### Order of work

One pull request, one signed commit:

1. Documents: this folder.
2. Tests: PID guard, empty lock file (old and fresh), stale recovery
   guard, plus the existing overlapping-stops and dead-holder stress
   tests kept as-is.
3. The fix: replace `mkdir` with `set -C` (O_EXCL) in `take_lock` and
   `recover_stale_lock`; `release_lock` checks PID.

### Risks

- The PID guard test waits for the lock timeout (50 × 0.1 s ≈ 5 s),
  adding about 5 seconds to the test run.
- The stale-guard limit is unchanged: a recovery that stalls for more
  than a minute can overlap a second one.

### Proof

- `bash tests/smith-ctx-claude/scripts/ctx-reset-state.sh`: every line
  `PASS`, including the new tests.
- CI loop: 240 rounds each for overlapping stops and dead holder,
  at least 3 runs, 0 failures.
- `sh tools/test/run.sh --all`: no failure other than the known
  `test-inject-plan.sh` Tests 23 to 31.

### Definition of done

What the repository requires of every change: `smith-dev` quality gates,
`smith-preflight` GO, and a converged `smith-review` with its receipt.
