# Intent: branch-name-guard for pi

## Problem

Claude Code runs `branch-name-guard` as a hook; in pi nothing stops a `bash` command that creates, renames or pushes a branch with a name that breaks the Conventional Branch pattern.

## Proposed outcome

- A pi extension judges `bash` calls through the core `smith-style/scripts/lib/branch-name.mjs`
  (`docs/smith-style/scripts/lib/branch-name.mjs/`) and
  blocks what the rule refuses, with the core's reason.
- The extension is its own file, shares only `smith-ctx-pi/scripts/lib/guard.mjs`
  with the other guards, and reads no Claude Code folder, file or variable.

## Affected users and systems

- People who run pi with the extension installed, and their agents.
- `smith-ctx-pi/scripts/branch-name-guard.mjs` (new), `tests/smith-ctx-pi/scripts/branch-name-guard.sh` (new), `smith-ctx-pi/SKILL.md` and
  `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- The `EnterWorktree` part of the Claude Code hook has no pi counterpart.
- Installation and registration are not part of this change.
- Pi takes the working directory from `ctx.cwd`, not from the process.

## Open questions

None.

## Out of scope

- Installing or registering the extension.
- Calls that bypass the `bash` or file tools (`references/EXTENSIONS.md`,
  "What this does not cover").
