# Spec: heredoc-guard for Claude Code

> The why is in `intent.md`; the decision is in
> `docs/smith-git/scripts/lib/incomplete-heredocs.mjs/adr/`. The code is
> `smith-ctx-claude/scripts/heredoc-guard.mjs`; the test is
> `tests/smith-ctx-claude/scripts/heredoc-guard.sh`, over the table
> `tools/test/fixtures/smith-git/scripts/lib/incomplete-heredocs/commands.tsv`.

## §deny

**EARS**: When a `PreToolUse` input for the tool `Bash` holds a command that
the core judges, the hook shall print a `permissionDecision` of `deny` with the
core's reason and exit 0.

**GWT**:
- Given `cat > f.md <<EOF`, a newline and `EOF` as the command
- When the hook runs
- Then it prints `"permissionDecision":"deny"` and a reason that names the
  empty heredoc and the fix.

## §allow

**EARS**: The hook shall print nothing for a command the core passes, for
another tool, and for input without a command string.

**GWT**:
- Given every `allow` case of the table, a `Write` call, and `Bash` with no
  command or a number
- When the hook runs
- Then it prints nothing and exits 0.

## §unreadable-input

**EARS**: When the input is not a JSON object, the hook shall exit with status
1 and a note on standard error, and deny nothing.

**GWT**:
- Given `null` and `not json`
- When the hook runs
- Then the status is 1, standard error starts `hook input unreadable`, and
  nothing is printed.
