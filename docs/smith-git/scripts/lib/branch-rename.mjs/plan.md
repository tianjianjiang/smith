# Plan: branch-rename.mjs core

> What is asked for, in `intent.md`; what must hold, in `spec.md`.

## Files that change

- `smith-git/scripts/lib/branch-rename.mjs` (new): the logic of `smith-ctx-claude/scripts/branch-rename-open-pr.mjs`, exporting `judgeBranchRename`.
- `smith-ctx-claude/scripts/branch-rename-open-pr.mjs`: reads the hook input, calls the module, writes the output.
- `smith-ctx-claude/references/HOOKS.md` (and `smith-git/references/HOOKS.md`
  for the hooks of `smith-git`): the paragraph names the module.
- `docs/smith-git/scripts/lib/branch-rename.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Capture the hook's output on a fixed list of inputs.
3. Move the logic into the module; the hook becomes an adapter.
4. Run the unchanged hook test and the capture again.

## Risks

- The adapter and the module could differ in a case the test and the capture
  do not hold; the capture covers a fixed list only.
- The working directory is a parameter, so a harness gives its own.

## Proof

- `sh tests/smith-ctx-claude/scripts/branch-rename-open-pr.sh` prints `PASS` before and after the move.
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

## 2026-12-17: a rename behind a wrapper, and in the named repository

### Files that change

- `smith-git/scripts/lib/branch-rename.mjs`: reads the command with
  `unwrappedCommandSegments` and `gitInvocation`; passes `repositoryOptions` to
  its git calls and runs `gh` in the top level that git resolves.
- `smith-git/scripts/lib/git-command-tokenizer.mjs`: see
  `docs/smith-git/scripts/lib/git-command-tokenizer.mjs/plan.md`.
- `tests/smith-ctx-claude/scripts/branch-rename-open-pr.sh` and
  `tests/smith-ctx-pi/scripts/branch-rename-open-pr.sh`: the cases of `spec.md`
  of the same date. The stand-in `git` of the Claude test answers
  `rev-parse --show-toplevel`, which the module now asks for when options name a repository.

### Order of work

1. Commit these documents.
2. Write the cases and see them fail at `origin/main`.
3. Change the module until both tests pass.

### Risks

- `--work-tree` is not passed to the call that finds where `gh` runs; with
  `--git-dir` that call asks for the git folder, because git takes the current
  folder as the work tree when none is given.
- The command is read as typed and behind wrappers, and a rename found by
  either is judged, so no decision of `origin/main` is lost.

### Proof

- `sh tests/smith-ctx-claude/scripts/branch-rename-open-pr.sh` and
  `sh tests/smith-ctx-pi/scripts/branch-rename-open-pr.sh` print `PASS`; both
  fail on the new cases at `origin/main`.

### Definition of done

Unchanged, above.
