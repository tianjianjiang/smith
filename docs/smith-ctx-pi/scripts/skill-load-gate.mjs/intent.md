# Intent: skill-load-gate for pi

## Problem

Claude Code runs `skill-load-gate` as a hook; in pi nothing stops a governed action while the skill that governs it is not loaded.

## Proposed outcome

- A pi extension judges `bash`, `edit`, `write` and MCP tools calls through the core `smith-guidance/scripts/lib/skill-gate.mjs`
  (`docs/smith-guidance/scripts/lib/skill-gate.mjs/`) and
  blocks what the rule refuses, with the core's reason.
- The extension is its own file, shares only `smith-ctx-pi/scripts/lib/guard.mjs`
  with the other guards, and reads no Claude Code folder, file or variable.

## Affected users and systems

- People who run pi with the extension installed, and their agents.
- `smith-ctx-pi/scripts/skill-load-gate.mjs` (new), `tests/smith-ctx-pi/scripts/skill-load-gate.sh` (new), `smith-ctx-pi/SKILL.md` and
  `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- A skill counts as loaded after a full read of its `SKILL.md` (no offset, no limit) with a result that is not an error, or after a `/skill:name` command, read from `ctx.sessionManager.getBranch()` with the paths that `pi.getCommands()` lists (`smith-ctx-pi/scripts/lib/skills-loaded.mjs`); `alwaysLoaded` is not used. A command wrapped too deeply to scan is put to the user in a dialog.
- Installation and registration are not part of this change.
- Pi takes the working directory from `ctx.cwd`, not from the process.

## Open questions

None.

## Out of scope

- Installing or registering the extension.
- Calls that bypass the `bash` or file tools (`references/EXTENSIONS.md`,
  "What this does not cover").
