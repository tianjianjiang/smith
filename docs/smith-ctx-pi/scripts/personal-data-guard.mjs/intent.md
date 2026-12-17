# Intent: personal-data-guard for pi

## Problem

Claude Code runs `personal-data-guard` as a hook; in pi nothing stops a tool call whose input spells out a string of the user's protected personal data.

## Proposed outcome

- A pi extension judges every tool calls through the core `smith-guidance/scripts/lib/personal-data.mjs`
  (`docs/smith-guidance/scripts/lib/personal-data.mjs/`) and
  blocks what the rule refuses, with the core's reason.
- The extension is its own file, shares only `smith-ctx-pi/scripts/lib/guard.mjs`
  with the other guards, and reads no Claude Code folder, file or variable.

## Affected users and systems

- People who run pi with the extension installed, and their agents.
- `smith-ctx-pi/scripts/personal-data-guard.mjs` (new), `tests/smith-ctx-pi/scripts/personal-data-guard.sh` (new), `smith-ctx-pi/SKILL.md` and
  `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- Only git's `user.email` and `user.name` and the file named by the variable `SMITH_PERSONAL_DATA_GUARD_CONFIG` are read; one notice at the start of a session says so while the variable is unset and a UI exists.
- Installation and registration are not part of this change.
- Pi takes the working directory from `ctx.cwd`, not from the process.

## Open questions

None.

## Out of scope

- Installing or registering the extension.
- Calls that bypass the `bash` or file tools (`references/EXTENSIONS.md`,
  "What this does not cover").
