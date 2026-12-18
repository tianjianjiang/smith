# Intent: a guard for an empty or unterminated heredoc

## Problem

Agents write files and feed scripts with a heredoc in the bash tool. The
error that has happened is an empty heredoc, for example `cat > f.md <<EOF`
followed directly by `EOF`, or `python3 - <<'X'` with an empty body: it
succeeds and writes nothing, so the agent goes on as if the file existed. 26
slips are recorded; none hung. In the bash tool of pi and of Claude Code the
command reaches the shell as one argument with stdin closed, so a complete
heredoc is safe there. A heredoc whose terminator never appears is the same
slip in another form: bash takes the rest of the command as the body.

## Proposed outcome

- One module, `smith-git/scripts/lib/incomplete-heredocs.mjs`, finds a
  heredoc with an empty body or a terminator that never appears and says what
  to do. It knows no harness: it takes a command string and returns a verdict.
- A pi extension and a Claude Code hook, both named `heredoc-guard`, block
  such a command with the reason of the module.
- A complete heredoc is never blocked.
- The skills of the two harnesses and of Orca say, each in one sentence, what
  holds for heredocs there.

## Affected users and systems

- People and agents who run pi or Claude Code with the guard installed.
- `smith-git/scripts/lib/incomplete-heredocs.mjs` (new),
  `smith-git/scripts/lib/shell-scan.mjs` (one new export),
  `smith-ctx-pi/scripts/heredoc-guard.mjs` (new),
  `smith-ctx-claude/scripts/heredoc-guard.mjs` (new), `smith-ctx-pi/SKILL.md`,
  `smith-ctx-claude/SKILL.md`, `smith-ctx-orca/SKILL.md`,
  `smith-ctx-pi/references/EXTENSIONS.md`, `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- No general skill names a heredoc rule or a harness.
- The shell is read by `smith-git/scripts/lib/shell-scan.mjs`; no second
  parser.
- Registering the hook and installing the extension are not part of this
  change.
- The guard judges the command text only; it runs nothing.

## Open questions

None.

## Out of scope

- A heredoc whose body is wrong in content.
- A heredoc inside the string of `bash -c '…'`.
- Commit messages and pull request bodies: they are written to a file and
  passed with `git commit -F` or `--body-file`, as the skills say.
- Edits to Orca's own text.
