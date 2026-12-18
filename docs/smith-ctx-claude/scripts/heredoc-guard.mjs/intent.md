# Intent: heredoc-guard for Claude Code

## Problem

An agent in Claude Code can run a command with an empty or unterminated
heredoc, which succeeds and writes nothing or takes the rest of the command as
its body. The reason and the cause are in
`docs/smith-git/scripts/lib/incomplete-heredocs.mjs/`.

## Proposed outcome

A `PreToolUse` hook for the `Bash` tool denies a command that the core
`smith-git/scripts/lib/incomplete-heredocs.mjs` judges, with the core's
reason. It is the Claude Code counterpart of the pi extension.

## Affected users and systems

- People who run Claude Code with the hook registered.
- `smith-ctx-claude/scripts/heredoc-guard.mjs` (new), its test
  `tests/smith-ctx-claude/scripts/heredoc-guard.sh`,
  `smith-ctx-claude/SKILL.md`, `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- Registering the hook in a profile is not part of this change.
- The hook never blocks on its own failure: it says so on standard error.

## Open questions

None.

## Out of scope

- The detection rule: it belongs to the core.
