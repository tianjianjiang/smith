# Intent: branch-guard for pi

## Problem

Claude Code runs `branch-guard` as a hook; in pi nothing stops an edit of a file while the repository sits on its default branch.

## Proposed outcome

- A pi extension judges `edit` and `write` calls through the core `smith-git/scripts/lib/branch-edit.mjs`
  (`docs/smith-git/scripts/lib/branch-edit.mjs/`) and
  blocks what the rule refuses, with the core's reason.
- The extension is its own file, shares only `smith-ctx-pi/scripts/lib/guard.mjs`
  with the other guards, and reads no Claude Code folder, file or variable.

## Affected users and systems

- People who run pi with the extension installed, and their agents.
- `smith-ctx-pi/scripts/branch-guard.mjs` (new), `tests/smith-ctx-pi/scripts/branch-guard.sh` (new), `smith-ctx-pi/SKILL.md` and
  `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- The pi reason names neither `EnterWorktree` nor an opt-out file: pi has no `EnterWorktree` tool, and an opt-out file would be a new path under a harness-neutral name that no rule has asked for. A relative path is read against `ctx.cwd`.
- Installation and registration are not part of this change.
- Pi takes the working directory from `ctx.cwd`, not from the process.

## Open questions

None.

## Out of scope

- Installing or registering the extension.
- Calls that bypass the `bash` or file tools (`references/EXTENSIONS.md`,
  "What this does not cover").
