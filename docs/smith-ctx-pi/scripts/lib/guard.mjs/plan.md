# Plan: the frame of the pi guards

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decision, in `adr/`.

## Files that change

- `smith-ctx-pi/scripts/lib/guard.mjs` (new): `guardExtension` and
  `bashCommand`.
- `tools/test/helpers/pi-extension.sh` (new): a fake pi that the tests of the
  guards drive.
- `docs/smith-ctx-pi/scripts/lib/guard.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Write the tests of the guards that use the frame; run them; they fail.
3. Write the frame and the guards until they pass.

## Risks

- A change of the frame changes every guard; the six tests of the guards cover
  the texts.

## Proof

- `sh tests/smith-ctx-pi/scripts/branch-rename-open-pr.sh` prints a `PASS` line
  that covers `deny`, `ask`, the declined dialog, no dialog and a failing dialog.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.

## Addition of 2026-12-18

`smith-ctx-pi/scripts/lib/guard.mjs` sends an ask to the coordinator when the
session is an Orca worker; the order of work and the proof are in
`lib/coordinator-ask.mjs/plan.md`.
