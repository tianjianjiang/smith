# Spec: inline-comments.mjs core

> The why is in `intent.md`. The code is `smith-standards/scripts/lib/inline-comments.mjs`; the tests are the unchanged
> `tests/smith-standards/scripts/inline-comment-lint.sh` and the pi test of `smith-ctx-pi/scripts/inline-comment-lint.mjs`.

## §decision

**EARS**: When the module is given what it judges, it shall return `{ message }` or `null`.

**GWT**:
- Given the extension `.js` and the text `// note` followed by code
- When `judgeInlineComments` runs
- Then it returns a message that starts `inline-comment-lint: this edit adds 1 comment block(s).`.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as before the move.

**GWT**:
- Given `tests/smith-standards/scripts/inline-comment-lint.sh`, unchanged, and a capture of the hook on a fixed list of inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-standards/scripts/lib/inline-comments.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` and `CLAUDE_PROJECT_DIR`.
