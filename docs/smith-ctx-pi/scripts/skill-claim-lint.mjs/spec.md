# Spec: skill-claim-lint for pi

> The why is in `intent.md`; the decisions are in `adr/` where there is one. The code is
> `smith-ctx-pi/scripts/skill-claim-lint.mjs`; the test is `tests/smith-ctx-pi/scripts/skill-claim-lint.sh`. The core is `smith-skills/scripts/lib/skill-claims.mjs`.

## §speak

**EARS**: When a last message that says `using @skill` for a skill of this repository that is not loaded is found at `agent_before_settle`, the extension shall tell it as the core and the adapter word it.

**GWT**:
- Given the last message `using @smith-git (commit)` and no read of that skill on the branch
- When the handler runs
- Then the handler returns `continue: true` and the entries proposed so far plus one custom message that asks to read the whole SKILL.md or take the claim back; a settle that follows in the same run continues nothing.

## §spared

**EARS**: While there is nothing to tell, the extension shall return nothing and show nothing.

**GWT**:
- Given a loaded skill, a negated claim, no claim, and a name that is no skill of this repository (a notice only)
- When the handler runs for each
- Then nothing is returned or shown.

## §independent

**EARS**: The extension and the core shall name no Claude Code folder, file, variable or command.

**GWT**:
- Given `smith-ctx-pi/scripts/skill-claim-lint.mjs` and `smith-skills/scripts/lib/skill-claims.mjs`
- When the test reads them
- Then neither holds `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` nor `CLAUDE_PROJECT_DIR`.

## §loads

**EARS**: Pi's own loader shall load the extension and find a `agent_before_settle` handler.

**GWT**:
- Given the extension named by its absolute path and a scratch agent folder
- When `tools/test/helpers/pi-loader.sh` runs with the event name
- Then it reports no error; it skips when no pi is on `PATH`.
