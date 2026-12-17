# Plan: amend-shared.mjs core

> What is asked for, in `intent.md`; what must hold, in `spec.md`.

## Files that change

- `smith-git/scripts/lib/amend-shared.mjs` (new): the logic of `smith-ctx-claude/scripts/amend-shared-commit-guard.mjs`, exporting `judgeAmend`.
- `smith-ctx-claude/scripts/amend-shared-commit-guard.mjs`: reads the hook input, calls the module, writes the output.
- `smith-ctx-claude/references/HOOKS.md` (and `smith-git/references/HOOKS.md`
  for the hooks of `smith-git`): the paragraph names the module.
- `docs/smith-git/scripts/lib/amend-shared.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Capture the hook's output on a fixed list of inputs.
3. Move the logic into the module; the hook becomes an adapter.
4. Run the unchanged hook test and the capture again.

## Risks

- The adapter and the module could differ in a case the test and the capture
  do not hold; the capture covers a fixed list only.
- Any failure of the check returns `ask`, as the Claude Code hook always did.

## Proof

- `sh tests/smith-ctx-claude/scripts/amend-shared-commit-guard.sh` prints `PASS` before and after the move.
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

## 2026-12-17: the command names the repository

### Files that change

- `smith-git/scripts/lib/amend-shared.mjs`: reads the subcommand's global
  options with `gitInvocation` and passes `repositoryOptions` to its own git calls.
- `smith-git/scripts/lib/git-command-tokenizer.mjs`: see
  `docs/smith-git/scripts/lib/git-command-tokenizer.mjs/plan.md`.
- `tests/smith-ctx-claude/scripts/amend-shared-commit-guard.sh` and
  `tests/smith-ctx-pi/scripts/amend-shared-commit-guard.sh`: the cases of
  `spec.md` of the same date, on real scratch repositories.
- `docs/smith-git/scripts/lib/amend-shared.mjs/adr/`: one decision.

### Order of work

1. Commit these documents.
2. Write the cases and see them fail at `origin/main`.
3. Change the module until both tests pass.

### Risks

- A relative `--git-dir` is read by git relative to the folder after every
  `-C`; the module hands the options to git unchanged so that git decides.

### Proof

- `sh tests/smith-ctx-claude/scripts/amend-shared-commit-guard.sh` and
  `sh tests/smith-ctx-pi/scripts/amend-shared-commit-guard.sh` print `PASS`;
  both fail on the new cases at `origin/main`.

### Definition of done

Unchanged, above.
