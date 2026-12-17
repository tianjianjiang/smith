# Plan: volatile-paths.mjs core

> What is asked for, in `intent.md`; what must hold, in `spec.md`.

## Files that change

- `smith-removal/scripts/lib/volatile-paths.mjs` (new): the logic of `smith-ctx-claude/scripts/volatile-artifact-guard.mjs`, exporting `collectVolatileWrite`.
- `smith-ctx-claude/scripts/volatile-artifact-guard.mjs`: reads the hook input, calls the module, writes the output.
- The HOOKS.md paragraph of the hook names the module.
- `docs/smith-removal/scripts/lib/volatile-paths.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Capture the hook's output on a fixed list of inputs.
3. Move the logic into the module; the hook becomes an adapter.
4. Run the unchanged hook test and the capture again.

## Risks

- The adapter and the module could differ in a case that the test and the capture do not hold.
- The harness adds its own prefixes and words the end of the message.

## Proof

- `sh tests/smith-ctx-claude/scripts/volatile-artifact-guard.sh` prints `PASS` before and after the move.
- The capture of the hook on the fixed list is identical before and after.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
