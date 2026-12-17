# Intent: the shared reader of a shell command looks through timeout and exec, and hands out git's global options

## Problem

`smith-git/scripts/lib/git-command-tokenizer.mjs` splits a shell command into
the commands it runs and looks through wrappers such as `env`, `nice`, `nohup`,
`sudo`, `command` and `sh -c`. It does not look through `timeout` or `exec`, so
every guard that reads a command through it misses `timeout 30 git …`. A guard
that must act on the repository a `git -C «path» …` names also has no way to
get the options that name it: the reader skips them.

## Proposed outcome

- `timeout` (and `gtimeout`) with its options and its duration, and `exec` with
  its options, are looked through like the other wrappers.
- The reader knows every value-taking option of `sudo` that the erasing-command
  scan of `smith-git/scripts/lib/shell-scan.mjs` knows, so that a command that
  was read behind `timeout` by the scan is still read once `timeout` is looked
  through here.
- The reader hands out the global options that come before a git subcommand, and
  the subset of them that select a repository (`-C`, `--git-dir`, `--work-tree`).
- The guards of `amend-shared.mjs`, `branch-rename.mjs` and `gh-stack.mjs` use
  both (`docs/smith-git/scripts/lib/amend-shared.mjs/`,
  `docs/smith-git/scripts/lib/branch-rename.mjs/`,
  `docs/smith-gh-pr/scripts/lib/gh-stack.mjs/`).

## Affected users and systems

- Every file that imports `unwrappedCommandSegments`: the guards of
  `amend-shared.mjs`, `branch-rename.mjs`, `gh-stack.mjs`, `stack-merge.mjs`,
  `smith-git/scripts/lib/shell-scan.mjs` (and through it the guards that scan
  for erasing commands, attribution and skill loading),
  `smith-guidance/scripts/lib/external-write.mjs`,
  `smith-git/scripts/hooks/post-merge-pull-reminder.mjs`,
  `smith-ctx-claude/scripts/coderabbit-status-check.mjs` and
  `smith-ctx-claude/scripts/rtk-find-symlink-guard.mjs`. Each of them now also
  sees a command behind `timeout` or `exec`, which it had read as a command
  named `timeout` or `exec`.

## Constraints

- No second tokenizer; the existing functions keep their results for every
  input that holds no `timeout` or `exec` wrapper.
- No text that any guard shows changes.

## Open questions

None.

## Out of scope

- Other wrappers (`xargs`, `setsid`, `stdbuf`, `builtin`, `noglob`, `rtk`).
