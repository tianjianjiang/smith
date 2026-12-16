# Spec: erasing-commands core

> The why is in `intent.md`. The code is
> `smith-removal/scripts/lib/erasing-commands.mjs`; the tests are
> `tests/smith-removal/scripts/lib/erasing-commands.sh` and, unchanged,
> `tests/smith-ctx-claude/scripts/erase-guard.sh`. The cases are
> `tools/test/fixtures/smith-ctx-claude/scripts/erase-guard/commands.tsv`
> and `deeply-wrapped.tsv`.

## §verdict

**EARS**: When the module is given a command string, it shall return `null`
when the command erases nothing, and otherwise an object with `reason` (the
text a harness shows) and `erasures` (the labels of what the command erases,
for example `rm` or `git reset --hard`).

**GWT**:
- Given `rm -rf build`
- When `judgeErasure` runs
- Then it returns `erasures` holding `rm` and a `reason` that starts with
  `erase-guard: rm erases files` and names `/usr/bin/trash` and `mktemp -d`.

## §same-cases

**EARS**: The module shall give, for every case of `commands.tsv`, a
verdict that matches the case's expectation (`deny` returns an object whose
reason names the case's label when it has one, `allow` returns `null`).

**GWT**:
- Given each line of `commands.tsv`
- When the test runs the module on it
- Then every `deny` line returns an object and every `allow` line `null`.

## §too-deep

**EARS**: While a command is wrapped in shells too deeply to scan, the
module shall return a verdict that says so when the command names an erasing
word, and `null` when it names none.

**GWT**:
- Given each line of `deeply-wrapped.tsv`, wrapped ten shells deep
- When the module runs
- Then `deep-deny` lines return a reason containing `too deeply` and
  `deep-allow` lines return `null`.

## §not-a-command

**EARS**: When the argument is not a non-empty string, the module shall
return `null`.

**GWT**:
- Given `undefined`, `42` and an empty string
- When the module runs
- Then each returns `null`.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input
as before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/erase-guard.sh`, unchanged
- When it runs against the thin adapter
- Then it prints `PASS`, and a before and after capture of the hook on a
  fixed set of inputs is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given the module file
- When the test reads it
- Then it holds none of `smith-ctx-claude`, `permissionDecision`, `.claude`,
  `CLAUDE_CONFIG_DIR` and `CLAUDE_PROJECT_DIR`.
