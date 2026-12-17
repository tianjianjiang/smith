# Spec: inline-comment-lint for pi

> The why is in `intent.md`; the decision on the frame is in
> `docs/smith-ctx-pi/scripts/lib/advisory.mjs/adr/`. The code is
> `smith-ctx-pi/scripts/inline-comment-lint.mjs`; the test is `tests/smith-ctx-pi/scripts/inline-comment-lint.sh`. The core is `smith-standards/scripts/lib/inline-comments.mjs`.

## §append

**EARS**: When a `tool_result` of `write` and `edit` is an edit or a write that adds a comment block to a code file, the extension shall append the core's message to the result as one text block and keep the original content first.

**GWT**:
- Given a `write` result for `/x/a.js` whose content holds `// note` before code
- When the handler runs
- Then the result holds its text and a second text block that starts `inline-comment-lint: this edit adds 1 comment block(s).`.

## §spared

**EARS**: While a result is none of the above, the extension shall return nothing.

**GWT**:
- Given a file of no known language, a text without comments, a call with no content, a `read` call and a `bash` call
- When the handler runs for each
- Then none changes the result.

## §failure

**EARS**: When judging fails, the extension shall leave the result as it is, and shall show one notice `inline-comment-lint: the advisory failed: «first line of the error»` while `ctx.hasUI` is true and none otherwise.

**GWT**:
- Given an event whose input getter throws
- When the handler runs with and without a UI
- Then the result is unchanged and the notice is shown only with a UI.

## §independent

**EARS**: The extension and the core shall name no Claude Code folder, file or variable.

**GWT**:
- Given `smith-ctx-pi/scripts/inline-comment-lint.mjs` and `smith-standards/scripts/lib/inline-comments.mjs`
- When the test reads them
- Then neither holds `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` nor `CLAUDE_PROJECT_DIR`.

## §loads

**EARS**: Pi's own loader shall load the extension and find a `tool_result` handler.

**GWT**:
- Given the extension named by its absolute path and a scratch agent folder
- When `tools/test/helpers/pi-loader.sh` runs
- Then it reports no error; it skips when no pi is on `PATH`.
