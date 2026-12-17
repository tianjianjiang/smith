# Intent: a harness-neutral core for post-merge-pull-reminder

## Problem

Whether a shell command merges a pull request at once, so that the default branch has to be pulled is decided inside a Claude Code hook script, beside the code that reads
the hook's input and writes its output. Pi has no such hook, so the same rule
cannot be applied there from the same code.

## Proposed outcome

- `smith-git/scripts/lib/post-merge.mjs` decides it and knows no harness.
- The Claude Code hook `smith-git/scripts/hooks/post-merge-pull-reminder.mjs` is an adapter over it, with the same output as before.
- A pi extension, `smith-ctx-pi/scripts/post-merge-pull-reminder.mjs`, is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-git/scripts/lib/post-merge.mjs` (new), `smith-git/scripts/hooks/post-merge-pull-reminder.mjs`, `tests/smith-git/scripts/hooks/post-merge-pull-reminder.sh` (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the rule of `smith-git/SKILL.md` and `smith-worktree/SKILL.md` that the primary checkout follows a merge; the decision does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule says.
