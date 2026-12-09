# Plan: spawn-ledger probe as a script (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-preflight/scripts/verify-spawn-ledger.sh`: new, the probe.
- `smith-preflight/SKILL.md`: the probe line runs the script; the
  `allowed-tools` line grants it.
- `tests/smith-preflight/scripts/verify-spawn-ledger.sh`: new test.
- `docs/smith-preflight/scripts/verify-spawn-ledger.sh/`: these documents.

## Order of work

1. `docs(smith-preflight): add intent, spec and plan for the ledger probe`.
2. `test(smith-preflight): bind the spawn-ledger probe` — the test first,
   comparing against the former inline line; it fails without the script.
3. `refactor(smith-preflight): move the spawn-ledger probe into a script`.

## Risks

- The script path differs from the old import: it runs the report as a
  process, so a failure to start prints the unavailable text as before.
- Permission grant missing: the test checks `allowed-tools`.

## Proof

- `sh tests/smith-preflight/scripts/verify-spawn-ledger.sh` prints
  `PASS: verify-spawn-ledger`.
- Before the script exists it prints a `FAIL:` line.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
