# Intent: heredoc-guard for pi

## Problem

An agent in pi can run a command with an empty or unterminated heredoc, which
succeeds and writes nothing or takes the rest of the command as its body. The
reason and the cause are in `docs/smith-git/scripts/lib/incomplete-heredocs.mjs/`.

## Proposed outcome

A pi extension blocks a `bash` call that the core
`smith-git/scripts/lib/incomplete-heredocs.mjs` judges, with the core's reason,
in every mode, and opens no dialog. It follows the frame of
`smith-ctx-pi/scripts/lib/guard.mjs`, like the other guards of the skill.

## Affected users and systems

- People who run pi with the extension installed.
- `smith-ctx-pi/scripts/heredoc-guard.mjs` (new), its test
  `tests/smith-ctx-pi/scripts/heredoc-guard.sh`, `smith-ctx-pi/SKILL.md`,
  `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- The extension names no Claude Code file, folder or variable.
- Installing it in the user's pi settings is not part of this change.

## Open questions

None.

## Out of scope

- The detection rule: it belongs to the core.
- Calls that bypass the `bash` tool.
