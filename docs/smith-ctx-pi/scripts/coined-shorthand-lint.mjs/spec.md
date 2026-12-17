# Spec: coined-shorthand-lint for pi

> The why is in `intent.md`; the decision on the frame is in
> `docs/smith-ctx-pi/scripts/lib/advisory.mjs/adr/`. The code is
> `smith-ctx-pi/scripts/coined-shorthand-lint.mjs`; the test is `tests/smith-ctx-pi/scripts/coined-shorthand-lint.sh`. The core is `smith-standards/scripts/lib/coined-shorthand.mjs`.

## §append

**EARS**: When a `tool_result` of `write` and `edit` is an edit or a write that adds two or more coined labels, the extension shall append the core's message to the result as one text block and keep the original content first.

**GWT**:
- Given a `write` result whose content holds `T1` and `T2`
- When the handler runs
- Then the result holds a second text block that names `T1, T2`.

## §spared

**EARS**: While a result is none of the above, the extension shall return nothing.

**GWT**:
- Given one label alone, no label, a call with no content, and another tool
- When the handler runs for each
- Then none changes the result.

## §failure

**EARS**: When judging fails, the extension shall leave the result as it is, and shall show one notice `coined-shorthand-lint: the advisory failed: «first line of the error»` while `ctx.hasUI` is true and none otherwise.

**GWT**:
- Given an event whose input getter throws
- When the handler runs with and without a UI
- Then the result is unchanged and the notice is shown only with a UI.

## §independent

**EARS**: The extension and the core shall name no Claude Code folder, file or variable.

**GWT**:
- Given `smith-ctx-pi/scripts/coined-shorthand-lint.mjs` and `smith-standards/scripts/lib/coined-shorthand.mjs`
- When the test reads them
- Then neither holds `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` nor `CLAUDE_PROJECT_DIR`.

## §loads

**EARS**: Pi's own loader shall load the extension and find a `tool_result` handler.

**GWT**:
- Given the extension named by its absolute path and a scratch agent folder
- When `tools/test/helpers/pi-loader.sh` runs
- Then it reports no error; it skips when no pi is on `PATH`.
