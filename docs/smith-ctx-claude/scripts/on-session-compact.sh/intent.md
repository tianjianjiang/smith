# Intent: register the compact-time checkpoint reminder

## Problem

`smith-ctx-claude/scripts/on-session-compact.sh` reminds a session of its own
pending checkpoint after `/compact`. `smith-mode-plan-claude/references/HOOKS.md`
describes the hook and says it implements the `compact` case of the checkpoint
memory-restore flag. Its `settings.json` block, however, registers only
`mark-session-restart.sh` under the `compact` matcher. Nothing in the block, the
hook table or the install notes says the omission is on purpose, and the hook's
own header and the reference both describe it as a hook that runs on every
compaction. A reader who copies the block gets no reminder after `/compact`.

## Proposed outcome

The registration block, the hook table and the list of scripts in
`smith-mode-plan-claude/references/HOOKS.md` name `on-session-compact.sh` under
the `compact` matcher, so that copying the block registers it. A test keeps the
block and the script in step.

## Affected users and systems

- A person who registers the hooks from `smith-mode-plan-claude/references/HOOKS.md`.
- `smith-mode-plan-claude/references/HOOKS.md` and a new test under
  `smith-ctx-claude/scripts/tests/`.

## Constraints

- No settings file outside the repository changes.
- The hook stays narrow and non-destructive as its header states; its code does
  not change.
- Hook entries use the same `timeout` value as the other hooks of the block.

## Open questions

None.

## Out of scope

- Registration in any user's own `settings.json`.
- The code of `on-session-compact.sh`.
- The README hook table, which lists no `SessionStart:clear` or `compact`
  plan hook either; those hooks are documented in
  `smith-mode-plan-claude/references/HOOKS.md` alone.
- Evidence that the omission is deliberate: none found. `git grep on-session-compact`
  at `origin/main` shows the hook documented as intended to run (HOOKS.md
  "Checkpoint memory-restore flag") and a test for it, and no text that excludes it
  from registration.
