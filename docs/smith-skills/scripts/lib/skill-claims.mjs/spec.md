# Spec: skill-claims.mjs core

> The why is in `intent.md`. The code is `smith-skills/scripts/lib/skill-claims.mjs`; the tests are the unchanged
> `tests/smith-ctx-claude/scripts/skill-claim-lint.sh` and the pi test of `smith-ctx-pi/scripts/skill-claim-lint.mjs`.

## §decision

**EARS**: When the module is given what it judges, it shall return `{ known, others, unloaded }` or `null`.

**GWT**:
- Given the message `using @smith-git (commit)` and an empty set of loaded skills
- When `judgeSkillClaims` runs
- Then it returns `known` holding `smith-git`.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/skill-claim-lint.sh`, unchanged, and a capture of the hook on a fixed list of inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-skills/scripts/lib/skill-claims.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` and `CLAUDE_PROJECT_DIR`.
