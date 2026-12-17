# Plan: context-warning.mjs core

> What is asked for, in `intent.md`; what must hold, in `spec.md`.

## Files that change

- `smith-ctx/scripts/lib/context-warning.mjs` (new): the logic of `smith-ctx-claude/scripts/context-warning.sh`, exporting `contextBand`.
- `smith-ctx-claude/scripts/context-warning.sh`: reads the hook input, calls the module, writes the output.
- The HOOKS.md paragraph of the hook names the module.
- `docs/smith-ctx/scripts/lib/context-warning.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Capture the hook's output on a fixed list of inputs.
3. Move the logic into the module; the hook becomes an adapter.
4. Run the unchanged hook test and the capture again.

## Risks

- The adapter and the module could differ in a case that the test and the capture do not hold.
- The core names no harness command; each harness words the advice itself. The Claude Code hook is a shell script and keeps its own thresholds; a pi test shows they equal the core's.

## Proof

- `sh tests/smith-ctx-claude/scripts/context-warning.sh` prints `PASS` before and after the move.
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
