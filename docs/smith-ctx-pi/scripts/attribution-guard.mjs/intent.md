# Intent: attribution-guard for pi

## Problem

Claude Code runs `attribution-guard` as a hook; in pi nothing stops a commit or pull request text, or a posted message, whose text lacks the `Assisted-by:` line of the session.

## Proposed outcome

- A pi extension judges `bash` and the tools that post text calls through the core `smith-style/scripts/lib/attribution-check.mjs`
  (`docs/smith-style/scripts/lib/attribution-check.mjs/`) and
  blocks what the rule refuses, with the core's reason.
- The extension is its own file, shares only `smith-ctx-pi/scripts/lib/guard.mjs`
  with the other guards, and reads no Claude Code folder, file or variable.

## Affected users and systems

- People who run pi with the extension installed, and their agents.
- `smith-ctx-pi/scripts/attribution-guard.mjs` (new), `tests/smith-ctx-pi/scripts/attribution-guard.sh` (new), `smith-ctx-pi/SKILL.md` and
  `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- The agent name of the line is `Pi`. The model comes from `ctx.model`, given to the model sources as `PI_MODEL` and `PI_PROVIDER`; the source `smith-ctx-pi/scripts/attribution-model-source.sh`, listed in `smith-style/scripts/attribution-model-sources.txt`, answers `Pi:«id»`.
- Installation and registration are not part of this change.
- Pi takes the working directory from `ctx.cwd`, not from the process.

## Open questions

None.

## Out of scope

- Installing or registering the extension.
- Calls that bypass the `bash` or file tools (`references/EXTENSIONS.md`,
  "What this does not cover").
