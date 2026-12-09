# Spec: the installed-copy check of the live evals

Authoritative code: `smith-ctx-claude/scripts/lib/eval-profile-rules.mjs`
(`namesAnInstalledCopy`), used by
`evals/smith-ctx-claude/scripts/enforce-clear.sh/auto-context-reset-conditions.live-eval.mjs`,
and `evals/smith-ctx-claude/scripts/enforce-clear.sh/auto-context-reset.live-eval.mjs`
(`removeMemoryFile`). The test is
`tests/smith-ctx-claude/scripts/lib/eval-profile-rules.sh`. The decision is
`adr/2026-12-06-printed-text-ignored.md`.

## §printed-name-is-not-a-change

**EARS**: When a command only prints the text `CLAUDE_CONFIG_DIR` through
`echo` or `printf`, `namesAnInstalledCopy` shall treat the default of
`${CLAUDE_CONFIG_DIR:-…}` as unused, as it does for a command that does not
mention the name at all.

**GWT**:
- Given the home folder `/Users/fixture` and the command
  `S="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/x"; ls "$S"; echo "CLAUDE_CONFIG_DIR=…"`
- When `namesAnInstalledCopy` runs on it
- Then it answers `false`

## §printed-text-still-names-the-copy

**EARS**: Where printed text itself names the installed copy, `namesAnInstalledCopy`
shall still answer true.

**GWT**:
- Given the command `echo CLAUDE_CONFIG_DIR; cat $HOME/.claude/x`
- When `namesAnInstalledCopy` runs on it
- Then it answers `true`

## §a-change-is-still-a-change

**EARS**: When a command sets, unsets or drops `CLAUDE_CONFIG_DIR` outside printed
text, `namesAnInstalledCopy` shall read the default as the installed copy.

**GWT**:
- Given the command `echo hi; CLAUDE_CONFIG_DIR= cat ${CLAUDE_CONFIG_DIR:-~/.claude}/x`
- When `namesAnInstalledCopy` runs on it
- Then it answers `true`

## §substitution-is-not-printed-text

**EARS**: Where the arguments of `echo` or `printf` hold a command substitution,
backticks or a process substitution, `namesAnInstalledCopy` shall read a change
of `CLAUDE_CONFIG_DIR` inside it as a change.

**GWT**:
- Given the command `echo "$(unset CLAUDE_CONFIG_DIR; cat "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/x")"`
- When `namesAnInstalledCopy` runs on it
- Then it answers `true`

## §cleanup-refuses-only-a-full-folder

**EARS**: When `removeMemoryFile` cannot remove an empty folder the run created,
it shall ignore the refusal code `ENOTEMPTY` and throw every other error.

**GWT**:
- Given a folder the run created that holds another file
- When `removeMemoryFile` runs
- Then the folder stays and no error is thrown; for any other error code the
  error reaches the caller

## §own-configuration-is-refused

**EARS**: When the folder for a live evaluation is the home folder, a folder
above it, the default profile or a folder inside the default profile, including
through a link, `evalConfigFolderIsUsable` shall answer `false`; for any other
folder it shall answer `true`.

**GWT**:
- Given the home folder `/Users/fixture` and the folder `/Users/fixture/.claude`
- When `evalConfigFolderIsUsable` runs on them
- Then it answers `false`, and it answers `true` for `/Users/fixture/.claude-smith-eval`

The cases of `tests/smith-ctx-claude/scripts/lib/eval-profile-rules.sh` that
carry it: "the home folder cannot be the eval profile", "a folder above the home
folder cannot be the eval profile", "the default profile cannot be the eval
profile", "a folder inside the default profile cannot be the eval profile", "a
link to the default profile cannot be the eval profile" and "a folder inside
the home folder can be the eval profile".

The first four scenarios run in `eval-profile-rules.test.sh`. The fourth runs
in the live eval itself, which needs a Claude Code login and runs only on
request; `plan.md` names how it is shown.
