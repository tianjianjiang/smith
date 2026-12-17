# Spec: amend-shared-commit-guard for pi

> The why is in `intent.md`. The code is `smith-ctx-pi/scripts/amend-shared-commit-guard.mjs`; the test is `tests/smith-ctx-pi/scripts/amend-shared-commit-guard.sh`.
> The core is `smith-git/scripts/lib/amend-shared.mjs`; the frame is `smith-ctx-pi/scripts/lib/guard.mjs`.

## §ask

**EARS**: When a `tool_call` of `bash` is a `bash` command `git commit --amend` that would rewrite a commit another branch points at, the extension shall
show `ctx.ui.confirm` with the core's reason and let the call run only on a yes.

**GWT**:
- Given `git commit --amend --no-edit` in a repository where two branches point at HEAD
- When the handler runs and the dialog answers yes, then no
- Then yes lets the call run; no returns `block` with `amend-shared-commit-guard: the command was not run: the user did not approve it.`.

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
- Given an amend on a branch of its own, `git commit -m`, `git status` and another tool
- When the handler runs for each
- Then none is blocked and no dialog is shown.

## §fails-closed

**EARS**: When the handler or the dialog fails, the extension shall block, and
the reason shall name the guard and the first line of the error.

**GWT**:
- Given a failing event or a dialog that throws
- When the handler runs
- Then it returns `block` with a reason that starts `amend-shared-commit-guard: the guard failed`.

## §independent

**EARS**: The extension and the core shall name no Claude Code folder, file or
variable.

**GWT**:
- Given `smith-ctx-pi/scripts/amend-shared-commit-guard.mjs` and `smith-git/scripts/lib/amend-shared.mjs`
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
