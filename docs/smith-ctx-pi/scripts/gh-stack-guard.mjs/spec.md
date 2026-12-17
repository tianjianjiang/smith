# Spec: gh-stack-guard for pi

> The why is in `intent.md`. The code is `smith-ctx-pi/scripts/gh-stack-guard.mjs`; the test is `tests/smith-ctx-pi/scripts/gh-stack-guard.sh`.
> The core is `smith-gh-pr/scripts/lib/gh-stack.mjs`; the frame is `smith-ctx-pi/scripts/lib/guard.mjs`.

## §ask

**EARS**: When a `tool_call` of `bash` is a `bash` command that hand-rolls a stack rebase while the `gh stack` extension is installed, the extension shall
show `ctx.ui.confirm` with the core's reason and let the call run only on a yes.

**GWT**:
- Given `git rebase --onto main feat/a feat/b` while `gh extension list` names `gh-stack`
- When the handler runs and the dialog answers yes, then no
- Then yes lets the call run; no returns `block` with `gh-stack-guard: the command was not run: the user did not approve it.`.

## §no-ui

**EARS**: While `ctx.hasUI` is false, the extension shall block a call that
needs a yes, without trying a dialog.

**GWT**:
- Given the same call and `hasUI` false
- When the handler runs
- Then it returns `block` with the reason and `No dialog is available to ask the user, so the command was not run.`, and no dialog was shown.

## §spared

**EARS**: While a call is none of the above, the extension shall neither block
nor show a dialog.

**GWT**:
- Given `gh pr create --base feat/a` (the suggestion belongs to a later layer), other commands, another tool, and any command while `gh stack` is not installed
- When the handler runs for each
- Then none is blocked and no dialog is shown.

## §fails-closed

**EARS**: When the handler or the dialog fails, the extension shall block, and
the reason shall name the guard and the first line of the error.

**GWT**:
- Given a failing event or a dialog that throws
- When the handler runs
- Then it returns `block` with a reason that starts `gh-stack-guard: the guard failed`.

## §independent

**EARS**: The extension and the core shall name no Claude Code folder, file or
variable.

**GWT**:
- Given `smith-ctx-pi/scripts/gh-stack-guard.mjs` and `smith-gh-pr/scripts/lib/gh-stack.mjs`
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

## Added on 2026-12-17: the suggestion

## §suggestion

**EARS**: When a `bash` `tool_result` is a `gh pr create` with a non-default `--base` while the `gh stack` extension is installed, the extension shall append the core's suggestion to the result as one text block.

**GWT**:
- Given the result of `gh pr create --base feat/a` with `gh stack` installed and a default branch that is not `feat/a`
- When the `tool_result` handler runs
- Then the result holds its text and a second block that starts `gh-stack-guard: this command hand-builds a stacked pull request`; with no `gh stack`, or the default base, nothing is added.
