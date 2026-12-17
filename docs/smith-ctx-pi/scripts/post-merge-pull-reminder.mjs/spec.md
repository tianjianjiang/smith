# Spec: post-merge-pull-reminder for pi

> The why is in `intent.md`; the decision on the frame is in
> `docs/smith-ctx-pi/scripts/lib/advisory.mjs/adr/`. The code is
> `smith-ctx-pi/scripts/post-merge-pull-reminder.mjs`; the test is `tests/smith-ctx-pi/scripts/post-merge-pull-reminder.sh`. The core is `smith-git/scripts/lib/post-merge.mjs`.

## §append

**EARS**: When a `tool_result` of `bash` is a `gh pr merge` that runs at once, the extension shall append the core's message to the result as one text block and keep the original content first.

**GWT**:
- Given a `bash` result for `gh pr merge 5 --squash` that is not an error
- When the handler runs
- Then the result holds a second text block that starts `post-merge-pull-reminder: a `gh pr merge` just ran.` and names no Claude Code tool.

## §spared

**EARS**: While a result is none of the above, the extension shall return nothing.

**GWT**:
- Given `--auto`, `--help`, other commands, another tool and a merge that failed
- When the handler runs for each
- Then none changes the result.

## §failure

**EARS**: When judging fails, the extension shall leave the result as it is, and shall show one notice `post-merge-pull-reminder: the advisory failed: «first line of the error»` while `ctx.hasUI` is true and none otherwise.

**GWT**:
- Given an event whose input getter throws
- When the handler runs with and without a UI
- Then the result is unchanged and the notice is shown only with a UI.

## §independent

**EARS**: The extension and the core shall name no Claude Code folder, file or variable.

**GWT**:
- Given `smith-ctx-pi/scripts/post-merge-pull-reminder.mjs` and `smith-git/scripts/lib/post-merge.mjs`
- When the test reads them
- Then neither holds `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` nor `CLAUDE_PROJECT_DIR`.

## §loads

**EARS**: Pi's own loader shall load the extension and find a `tool_result` handler.

**GWT**:
- Given the extension named by its absolute path and a scratch agent folder
- When `tools/test/helpers/pi-loader.sh` runs
- Then it reports no error; it skips when no pi is on `PATH`.
