# Intent: amend-shared-commit-guard for pi

## Problem

Claude Code runs `amend-shared-commit-guard` as a hook; in pi nothing stops a `bash` command `git commit --amend` that would rewrite a commit another branch points at.

## Proposed outcome

- A pi extension judges `bash` calls through the core `smith-git/scripts/lib/amend-shared.mjs`
  (`docs/smith-git/scripts/lib/amend-shared.mjs/`) and
  puts what needs a yes to the user in pi's own dialog, and blocks what is refused or cannot be asked.
- The extension is its own file, shares only `smith-ctx-pi/scripts/lib/guard.mjs`
  with the other guards, and reads no Claude Code folder, file or variable.

## Affected users and systems

- People who run pi with the extension installed, and their agents.
- `smith-ctx-pi/scripts/amend-shared-commit-guard.mjs` (new), `tests/smith-ctx-pi/scripts/amend-shared-commit-guard.sh` (new), `smith-ctx-pi/SKILL.md` and
  `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- The check runs in `ctx.cwd`, not in the directory of the pi process.
- Installation and registration are not part of this change.
- Pi takes the working directory from `ctx.cwd`, not from the process.

## Open questions

None.

## Out of scope

- Installing or registering the extension.
- Calls that bypass the `bash` or file tools (`references/EXTENSIONS.md`,
  "What this does not cover").
