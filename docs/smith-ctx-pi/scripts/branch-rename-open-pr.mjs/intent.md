# Intent: branch-rename-open-pr for pi

## Problem

Claude Code runs `branch-rename-open-pr` as a hook; in pi nothing stops a `bash` command that renames a branch with an open pull request.

## Proposed outcome

- A pi extension judges `bash` calls through the core `smith-git/scripts/lib/branch-rename.mjs`
  (`docs/smith-git/scripts/lib/branch-rename.mjs/`) and
  puts what needs a yes to the user in pi's own dialog, and blocks what is refused or cannot be asked.
- The extension is its own file, shares only `smith-ctx-pi/scripts/lib/guard.mjs`
  with the other guards, and reads no Claude Code folder, file or variable.

## Affected users and systems

- People who run pi with the extension installed, and their agents.
- `smith-ctx-pi/scripts/branch-rename-open-pr.mjs` (new), `tests/smith-ctx-pi/scripts/branch-rename-open-pr.sh` (new), `smith-ctx-pi/SKILL.md` and
  `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- When `gh` cannot tell, the call is put to the user in a dialog.
- Installation and registration are not part of this change.
- Pi takes the working directory from `ctx.cwd`, not from the process.

## Open questions

None.

## Out of scope

- Installing or registering the extension.
- Calls that bypass the `bash` or file tools (`references/EXTENSIONS.md`,
  "What this does not cover").
