# Intent: inline-comment-lint for pi

## Problem

Claude Code runs `inline-comment-lint` as a hook; in pi nothing tells the agent about an edit or a write that adds a comment block to a code file.

## Proposed outcome

- A pi extension judges `write` and `edit` calls through the core `smith-standards/scripts/lib/inline-comments.mjs` and adds the core's message to the result of the call, as a text block after the original content.
- The advisory never blocks and opens no dialog; it works with and without a UI.

## Affected users and systems

- People who run pi with the extension installed, and their agents.
- `smith-ctx-pi/scripts/inline-comment-lint.mjs` (new), `tests/smith-ctx-pi/scripts/inline-comment-lint.sh` (new), `smith-ctx-pi/SKILL.md` and `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- The extension names no Claude Code folder, file or variable.
- Installation is not part of this change.

## Open questions

None.

## Out of scope

- Installing the extension.
