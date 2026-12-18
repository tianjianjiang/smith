# Plan: full-run record of run.sh (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit. The reader's plan is
> `docs/smith-preflight/scripts/verify-test-run.sh/plan.md`.

## Files that change

- `tools/test/run.sh`: writes the record after a `--all` run.
- `tests/tools/test/run.sh`: the writer's cases.
- `docs/tools/test/run.sh/`: these documents and `adr/`.

## Order of work

1. Documents, one commit (shared with the probe's documents).
2. The failing writer cases in `tests/tools/test/run.sh`.
3. The writer.

## Risks

- A real test that leaves a file in the working tree makes every full run
  record `tree-changed`. It is a true finding about that test.
- Known limit: git filters, `autocrlf`, submodules and linked worktrees can make the runner's tree id differ from `HEAD^{tree}` for the same content; the probe then prints `FAIL:other tree`, so the check fails safe.
- Git's temporary index must never touch the real one: the temporary index
  lives in the runner's own `mktemp -d` folder.

## Proof

- `sh tests/tools/test/run.sh` prints `PASS`.
- In a scratch repository, `sh run.sh --all` leaves `smith-test-run` in its
  git directory; `--list` and an explicit list leave none.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
