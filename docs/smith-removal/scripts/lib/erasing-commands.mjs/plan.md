# Plan: erasing-commands core

> What is asked for, in `intent.md`; what must hold, in `spec.md`.

## Files that change

- `smith-removal/scripts/lib/erasing-commands.mjs` (new): the logic of
  `erase-guard.mjs`, exporting `judgeErasure(command)`.
- `smith-ctx-claude/scripts/erase-guard.mjs`: reads the hook input, calls the
  module, writes the `deny` output.
- `tests/smith-removal/scripts/lib/erasing-commands.sh` (new).
- `smith-ctx-claude/scripts/tests/erasing-calls.allowlist`: the entries that
  name `smith-ctx-claude/scripts/erase-guard.mjs` name the module instead.
- `smith-ctx-claude/references/HOOKS.md`: the erase-guard paragraph names the
  module.
- `docs/smith-removal/scripts/lib/erasing-commands.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Write the test of `spec.md`; run it; it fails.
3. Move the logic into the module; the hook becomes an adapter.
4. Move the allowlist entries; update `HOOKS.md`.
5. Run the erase scan and the existing hook test.

## Risks

- A line moved without its allowlist entry fails the erase scan; the scan
  names the line.
- The adapter and the module could differ in a case the fixtures do not hold;
  the before and after capture under Proof covers a fixed set of inputs.

## Proof

- `sh tests/smith-removal/scripts/lib/erasing-commands.sh` prints
  `PASS: erasing-commands`; before the module exists it fails.
- `sh tests/smith-ctx-claude/scripts/erase-guard.sh` prints `PASS` with the
  same counts as before the change (158 denied, 75 allowed, 11 and 3 deeply
  wrapped).
- `sh smith-ctx-claude/scripts/tests/erasing-calls.test.sh` prints `PASS`.
- The output of the hook on a fixed list of commands (erasing, spared and
  wrapped), captured before and after the change, is identical.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.

## 2026-12-17: a quote-spelled eraser behind a deep chain of wrappers

### Files that change

- `smith-removal/scripts/lib/erasing-commands.mjs`: the too-deeply fallback also tests the command without quotes and backslashes.
- `tests/smith-removal/scripts/lib/erasing-commands.sh`: the cases of `spec.md` of the same date.

### Order of work

1. Commit these documents.
2. Write the cases and see them fail.
3. Change the fallback.

### Risks

- A command that names an eraser only by quotes inside a too-deeply wrapped command is now judged too; that is the point.

### Proof

- `sh tests/smith-removal/scripts/lib/erasing-commands.sh`, `sh tests/smith-ctx-claude/scripts/erase-guard.sh` and `sh tests/smith-ctx-pi/scripts/erase-guard.sh` print `PASS`.

### Definition of done

Unchanged, above.
