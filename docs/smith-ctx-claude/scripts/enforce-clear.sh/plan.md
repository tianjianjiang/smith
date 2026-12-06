# Plan: enforce-clear.sh hardening

Source: `intent.md` and `spec.md` in this folder.

## Files that change

- `smith-ctx-claude/scripts/enforce-clear.sh`
- `smith-ctx-claude/scripts/tests/enforce-clear.test.sh`,
  `enforce-clear-dispatch.test.sh`, `enforce-clear-state-dispatch.test.sh`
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

- `bash smith-ctx-claude/scripts/tests/enforce-clear.test.sh`,
  `enforce-clear-dispatch.test.sh`, `enforce-clear-state-dispatch.test.sh`,
  `enforce-clear-state.test.sh`: every line `PASS`, none `FAIL`.
- From unit 2 on, `git grep -n check_resume_allowed -- smith-ctx-claude`: no output.
- `smith-ctx-claude/scripts/tests/run.sh --all`: ends without a failure
  other than the known `test-inject-plan.sh` Tests 23 to 31.

## Definition of done

What the repository requires of every change: `smith-dev` quality gates,
`smith-preflight` GO, and a converged `smith-review` with its receipt.
