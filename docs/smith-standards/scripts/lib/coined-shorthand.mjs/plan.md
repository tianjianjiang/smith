# Plan: coined-shorthand.mjs core

> What is asked for, in `intent.md`; what must hold, in `spec.md`.

## Files that change

- `smith-standards/scripts/lib/coined-shorthand.mjs` (new): the logic of `smith-ctx-claude/scripts/coined-shorthand-lint.mjs`, exporting `judgeCoinedShorthand`.
- `smith-ctx-claude/scripts/coined-shorthand-lint.mjs`: reads the hook input, calls the module, writes the output.
- The HOOKS.md paragraph of the hook names the module.
- `docs/smith-standards/scripts/lib/coined-shorthand.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Capture the hook's output on a fixed list of inputs.
3. Move the logic into the module; the hook becomes an adapter.
4. Run the unchanged hook test and the capture again.

## Risks

- The adapter and the module could differ in a case that the test and the capture do not hold.
- The configuration file `coined-shorthand-config.json` moved with the module from `smith-ctx-claude/` to `smith-standards/`.

## Proof

- `sh tests/smith-ctx-claude/scripts/coined-shorthand-lint.sh` prints `PASS` before and after the move.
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
