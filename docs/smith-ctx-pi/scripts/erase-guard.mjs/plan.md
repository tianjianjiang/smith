# Plan: erase-guard for pi

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decisions, in `adr/`.

## Files that change

- `smith-ctx-pi/scripts/erase-guard.mjs` (new): the extension.
- `tests/smith-ctx-pi/scripts/erase-guard.sh` (new) and
  `tools/test/helpers/pi-loader.sh` (new) with its test
  `tests/tools/test/helpers/pi-loader.sh`, which the tests of the pi
  extensions source; `tests/smith-ctx-pi/scripts/external-write-guard.sh`
  sources it too.
- `smith-ctx-pi/SKILL.md` and `smith-ctx-pi/references/EXTENSIONS.md`: the
  guard, how it loads, what it does not cover.
- `docs/smith-ctx-pi/scripts/erase-guard.mjs/`: these documents.

## Order of work

1. Commit these documents (and those of the core).
2. Write the tests of `spec.md`; run them; they fail.
3. Write the extension until they pass.
4. Update the skill and the reference.
5. Run the repository's test runner.
6. Ship with `/smith-ship`, as the first guard layer of the stack.

## Risks

- A pi version that renames the `bash` tool or its `command` input: the call
  is not matched and runs. The test uses the documented event shape, so only
  the check under "Verify" in `EXTENSIONS.md`, run again after a pi upgrade,
  can catch it.
- An extension that does not load is skipped by pi with a warning only; the
  loader test is the guard against that.
- A guard in pi does not see a command that bypasses the `bash` tool
  (`EXTENSIONS.md`, "What this does not cover").

## Proof

- `sh tests/smith-ctx-pi/scripts/erase-guard.sh` prints
  `PASS: pi erase-guard; pi loads it`; before the extension exists it fails.
- The same run of `tests/smith-ctx-pi/scripts/external-write-guard.sh`
  prints `PASS: pi external-write-guard; pi loads it`; both say that the
  loader check was skipped when no pi is on `PATH`.
- `sh tests/tools/test/helpers/pi-loader.sh` prints `PASS: pi-loader`: a pi
  that loads passes, a scratch `pi` on `PATH` that resolves to no package
  fails with `layout not supported`, and no pi on `PATH` skips.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
