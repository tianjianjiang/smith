# Plan: the frame of the pi advisories

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the decision, in `adr/`.

## Files that change

- `smith-ctx-pi/scripts/lib/advisory.mjs` (new): `advisoryExtension` and `addedText`.
- `smith-ctx-pi/scripts/lib/branch-text.mjs` (new): the last assistant text and the tool calls of a branch, for the extensions that judge at the end of a run.
- `tools/test/helpers/pi-extension.sh`: `pi_steps`, `pi_tool_result` and `pi_check_advisory_failure`.
- `docs/smith-ctx-pi/scripts/lib/advisory.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Write the tests of the advisories; run them; they fail.
3. Write the frame and the extensions until they pass.

## Risks

- A change of the frame changes every advisory; the tests of the five advisories cover the text added and the failure.

## Proof

- `sh tests/smith-ctx-pi/scripts/skill-lint.sh` prints a `PASS` line that covers the append, the silence and the failure.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
