# Spec: branch-name-guard for pi

> The why is in `intent.md`. The code is `smith-ctx-pi/scripts/branch-name-guard.mjs`; the test is `tests/smith-ctx-pi/scripts/branch-name-guard.sh`.
> The core is `smith-style/scripts/lib/branch-name.mjs`; the frame is `smith-ctx-pi/scripts/lib/guard.mjs`.

## §block

**EARS**: When a `tool_call` of `bash` is a `bash` command that creates, renames or pushes a branch with a name that breaks the Conventional Branch pattern, the extension shall
return `block` with the core's reason.

**GWT**:
- Given `git switch -c Bad_Name`
- When the handler runs
- Then it returns `block` with a reason that says the name does not match the Conventional Branch pattern.

## §notify

**EARS**: While `ctx.hasUI` is true and a call is blocked, the extension shall
show one `ctx.ui.notify` line, `branch-name-guard blocked: «what»`, with level
`warning`, and shall not when `ctx.hasUI` is false.

**GWT**:
- Given a blocked call and `hasUI` true, then false
- When the handler runs
- Then `notify` holds the line once, then not at all.

## §spared

**EARS**: While a call is none of the above, the extension shall neither block
nor show a dialog.

**GWT**:
- Given valid names, `git branch -a`, `git status`, a push of a valid name, another tool, and a `bash` call without a command
- When the handler runs for each
- Then none is blocked and no dialog is shown.

## §fails-closed

**EARS**: When the handler or the dialog fails, the extension shall block, and
the reason shall name the guard and the first line of the error.

**GWT**:
- Given a failing event or a dialog that throws
- When the handler runs
- Then it returns `block` with a reason that starts `branch-name-guard: the guard failed`.

## §independent

**EARS**: The extension and the core shall name no Claude Code folder, file or
variable.

**GWT**:
- Given `smith-ctx-pi/scripts/branch-name-guard.mjs` and `smith-style/scripts/lib/branch-name.mjs`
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
