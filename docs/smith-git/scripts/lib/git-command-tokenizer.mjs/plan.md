# Plan: git-command-tokenizer.mjs wrappers and global options

> What is asked for, in `intent.md`; what must hold, in `spec.md`.

## Files that change

- `smith-git/scripts/lib/git-command-tokenizer.mjs`: `timeout`, `gtimeout` and
  `exec` join the table of wrappers, and `sudo` gains the value-taking options
  `--other-user`, `-r`, `--role`, `-t` and `--type` (found by the erasing-command test); `gitInvocation` and `repositoryOptions` are
  new; `gitSubcommandArguments` calls `gitInvocation`.
- `smith-guidance/scripts/lib/external-write.mjs`: its own table of wrappers
  loses `timeout` and `exec`, which the shared table now holds; `builtin`,
  `noglob` and `rtk` stay there, because the shared table does not look through
  them and removing them would change its verdicts.
- `tests/smith-git/scripts/lib/git-command-tokenizer.sh`: the cases of `spec.md`.
- `docs/smith-git/scripts/lib/git-command-tokenizer.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Write the cases and see them fail at `origin/main`.
3. Change the module, then run the test of every file that imports it.

## Risks

- A guard that read a command named `timeout` or `exec` as an unknown command now
  reads what is behind it, so it can ask or block where it was silent. This is
  the purpose of the change for the three guards of `amend-shared.mjs`,
  `branch-rename.mjs` and `gh-stack.mjs`; for the others the tests below show
  that no verdict of theirs changed.

## Proof

- `sh tests/smith-git/scripts/lib/git-command-tokenizer.sh` prints `PASS`; it fails on the new cases at `origin/main`.
- Each file that imports `unwrappedCommandSegments` keeps its test passing:
  `tests/smith-guidance/scripts/lib/external-write.sh`,
  `tests/smith-ctx-claude/scripts/external-write-guard.sh`,
  `tests/smith-ctx-pi/scripts/external-write-guard.sh`,
  `tests/smith-ctx-claude/scripts/stack-merge-guard.sh`,
  `tests/smith-ctx-pi/scripts/stack-merge-guard.sh`,
  `tests/smith-git/scripts/lib/shell-scan.sh`,
  `tests/smith-removal/scripts/lib/erasing-commands.sh`,
  `tests/smith-ctx-claude/scripts/attribution-guard.sh`,
  `tests/smith-ctx-claude/scripts/skill-load-gate.sh`,
  `tests/smith-ctx-claude/scripts/coderabbit-status-check.sh`,
  `tests/smith-ctx-claude/scripts/rtk-find-symlink-guard.sh` and
  `tests/smith-git/scripts/hooks/post-merge-pull-reminder.sh`.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
