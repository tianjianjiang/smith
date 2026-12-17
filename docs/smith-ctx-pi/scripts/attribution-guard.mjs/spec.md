# Spec: attribution-guard for pi

> The why is in `intent.md`. The code is `smith-ctx-pi/scripts/attribution-guard.mjs`; the test is `tests/smith-ctx-pi/scripts/attribution-guard.sh`.
> The core is `smith-style/scripts/lib/attribution-check.mjs`; the frame is `smith-ctx-pi/scripts/lib/guard.mjs`.

## §block

**EARS**: When a `tool_call` of `bash` and the tools that post text is a commit or pull request text, or a posted message, whose text lacks the `Assisted-by:` line of the session, the extension shall
return `block` with the core's reason.

**GWT**:
- Given `git commit -F` a draft file without the line `Assisted-by: Pi:model-x`
- When the handler runs with `ctx.model` `model-x`
- Then it returns `block` with a reason that names `Assisted-by: Pi:model-x`.

## §notify

**EARS**: While `ctx.hasUI` is true and a call is blocked, the extension shall
show one `ctx.ui.notify` line, `attribution-guard blocked: «what»`, with level
`warning`, and shall not when `ctx.hasUI` is false.

**GWT**:
- Given a blocked call and `hasUI` true, then false
- When the handler runs
- Then `notify` holds the line once, then not at all.

## §spared

**EARS**: While a call is none of the above, the extension shall neither block
nor show a dialog.

**GWT**:
- Given `ls`, `git status`, `gh pr view`, a `read` call and a `bash` call without a command
- When the handler runs for each
- Then none is blocked and no dialog is shown.

## §fails-closed

**EARS**: When the handler or the dialog fails, the extension shall block, and
the reason shall name the guard and the first line of the error.

**GWT**:
- Given a failing event or a dialog that throws
- When the handler runs
- Then it returns `block` with a reason that starts `attribution-guard: the guard failed`.

## §own-source

**EARS**: The extension shall ask the model source of pi alone, and no model
source of another harness shall run on its behalf, whatever environment the pi
process inherited.

**GWT**:
- Given `CLAUDE_CODE_SESSION_ID` and `CLAUDE_CONFIG_DIR` set in the pi process, pointing at a folder with a stamped model file
- When the handler judges a draft that carries `Assisted-by: Pi:model-x`
- Then the call runs, and for a draft without the line the reason names the Pi line, never the Claude line.

## §independent

**EARS**: The extension, the core and the model source that the extension asks
shall name no Claude Code folder, file or variable, and the source it asks
shall be a file of `smith-ctx-pi/scripts/`.

**GWT**:
- Given `smith-ctx-pi/scripts/attribution-guard.mjs` and `smith-style/scripts/lib/attribution-check.mjs`
- When the test reads them
- Then neither holds `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` nor
  `CLAUDE_PROJECT_DIR`.

## §loads

**EARS**: Pi's own loader shall load the extension and find a `tool_call`
handler.

**GWT**:
- Given the extension named by its absolute path and a scratch agent folder
- When `tools/test/helpers/pi-loader.sh` runs
- Then it reports no error; it skips when no pi is on `PATH`.
