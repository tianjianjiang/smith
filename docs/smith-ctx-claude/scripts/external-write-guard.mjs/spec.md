# Spec: external-write-guard gaps

> The why is in `intent.md`; the decisions are in `adr/`. The code is
> `smith-ctx-claude/scripts/external-write-guard.mjs`; the tests are
> `smith-ctx-claude/scripts/tests/external-write-guard.test.sh`.
> The shared tokenizer is `smith-git/scripts/lib/git-command-tokenizer.mjs`.

## §reason-one-message

**EARS**: When the guard denies a write for a payload part not shown or not
answered, the reason shall say that each text part and the target it is
written to are shown in one message.

**GWT**:
- Given a `gh pr comment 9 --body "…"` whose body was never shown
- When the hook reads it
- Then it denies, and the reason contains `target` and `same message`.

## §stdin-shell

**EARS**: When a segment is a shell (`sh`, `bash`, `zsh`, `ksh`, `dash`)
that reads its commands from standard input (no `-c` string and no script
operand, or with `-s`) and the command mentions `gh`, the hook shall ask.

**GWT**:
- Given `echo "gh pr comment 1 --body hi" | sh`, or `bash <<'EOF'` with a
  `gh pr comment` line in the body, or `cat <<'EOF' | sh` with the same
- When the hook reads it
- Then it asks, and the reason says the command could not be fully scanned.

## §stdin-shell-spared

**EARS**: While a shell reading standard input is in a command that does not
mention `gh`, or a shell is given `-c` text or a script file, the hook shall
stay silent unless the text it reads holds a `gh` write.

**GWT**:
- Given `echo ls | sh`, `bash script.sh` and `sh -c 'gh pr view 1'`
- When the hook reads each
- Then it stays silent for each.

## §wrappers

**EARS**: When a segment starts with `timeout`, `exec`, `builtin`, `noglob`
or `rtk`, the hook shall read the command behind it as if the wrapper were
absent.

**GWT**:
- Given `timeout 5 gh pr comment 1 --body hi`, `exec gh …`, `rtk gh …`,
  `builtin exec gh …` and `noglob gh …`, each with a body never shown
- When the hook reads each
- Then it denies for the unshown body, as for the bare `gh` command.

## §wrappers-spared

**EARS**: While the command behind a wrapper is a read, the hook shall stay
silent.

**GWT**:
- Given `timeout 5 gh pr view 1` and `noglob ls`
- When the hook reads each
- Then it stays silent for each.

## §ansi-c

**EARS**: When a command mentions `gh` and holds an ANSI-C quoted string
(`$'…'`), the hook shall ask.

**GWT**:
- Given `$'gh' pr comment 1 --body hi`
- When the hook reads it
- Then it asks, and the reason says the command could not be fully scanned.

## §spelling-fallback

**EARS**: When the tokenizer is missing or the hook fails while reading a
Bash command, the hook shall ask if the command, with quotes, backslashes and
`$` removed, mentions `gh`.

**GWT**:
- Given the tokenizer file absent and the command `"g"h pr comment 1 --body hi`
  or `g\h pr view 1`
- When the hook reads it
- Then it asks.
