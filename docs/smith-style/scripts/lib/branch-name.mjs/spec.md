# Spec: branch-name.mjs core

> The why is in `intent.md`. The code is `smith-style/scripts/lib/branch-name.mjs`; the tests are the
> unchanged `tests/smith-git/scripts/hooks/branch-name-guard.sh` and the pi test of the extension named in
> `intent.md`.

## §verdict

**EARS**: When the module is given the command or call it judges, it shall
return `{ decision: "deny", reason, summary }` or `null`; `branchNameViolation(name)` gives the reason for one name.

**GWT**:
- Given the command `git switch -c Bad_Name`
- When `judgeBranchName` runs
- Then it returns `deny` whose reason names the pattern.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as
before the move.

**GWT**:
- Given `tests/smith-git/scripts/hooks/branch-name-guard.sh`, unchanged, and a capture of the hook on a fixed list of
  inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-style/scripts/lib/branch-name.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR`
  and `CLAUDE_PROJECT_DIR`.
