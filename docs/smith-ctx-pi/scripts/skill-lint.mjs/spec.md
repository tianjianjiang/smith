# Spec: skill-lint for pi

> The why is in `intent.md`; the decision on the frame is in
> `docs/smith-ctx-pi/scripts/lib/advisory.mjs/adr/`. The code is
> `smith-ctx-pi/scripts/skill-lint.mjs`; the test is `tests/smith-ctx-pi/scripts/skill-lint.sh`. The core is `smith-skills/scripts/lib/skill-lint.mjs`.

## §append

**EARS**: When a `tool_result` of `write` and `edit` of a `SKILL.md` is a write of a skill file that breaks a rule, the extension shall append the core's message to the result as one text block and keep the original content first.

**GWT**:
- Given a `write` result for a `SKILL.md` that holds a calendar date
- When the handler runs
- Then the result holds a second text block that starts `skill-lint: a skill file opens with valid frontmatter` and holds one line per finding.

## §spared

**EARS**: While a result is none of the above, the extension shall return nothing.

**GWT**:
- Given a clean skill, another file, a file that is not there, another tool and a write that failed
- When the handler runs for each
- Then none changes the result.

## §failure

**EARS**: When judging fails, the extension shall leave the result as it is, and shall show one notice `skill-lint: the advisory failed: «first line of the error»` while `ctx.hasUI` is true and none otherwise.

**GWT**:
- Given an event whose input getter throws
- When the handler runs with and without a UI
- Then the result is unchanged and the notice is shown only with a UI.

## §independent

**EARS**: The extension and the core shall name no Claude Code folder, file or variable.

**GWT**:
- Given `smith-ctx-pi/scripts/skill-lint.mjs` and `smith-skills/scripts/lib/skill-lint.mjs`
- When the test reads them
- Then neither holds `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` nor `CLAUDE_PROJECT_DIR`.

## §loads

**EARS**: Pi's own loader shall load the extension and find a `tool_result` handler.

**GWT**:
- Given the extension named by its absolute path and a scratch agent folder
- When `tools/test/helpers/pi-loader.sh` runs
- Then it reports no error; it skips when no pi is on `PATH`.
