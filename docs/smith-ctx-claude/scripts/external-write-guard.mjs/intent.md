# Intent: external-write-guard gaps

Status: proposed on 2026-12-06.

## Problem

`smith-ctx-claude/scripts/external-write-guard.mjs` stops an external write
(a `gh` write on the Bash channel, an MCP write) until its payload was
previewed in chat and the user replied. Three things let a write through
unseen or leave the agent without a way forward:

- The deny reason says to show every field "one part per turn" but not that
  a part and the target it goes to belong in the same message. An agent that
  shows the text in one message and the target in another is denied again.
- A shell that reads its commands from standard input is not read:
  `echo "gh pr comment 1 --body hi" | sh` is silent, and `cat <<'EOF' | sh`
  with a `gh` write in the body is silent.
- Some ways to write the command are not read as `gh`: `timeout 5 gh …`,
  `exec gh …`, `rtk gh …`, `builtin exec gh …` and `noglob gh …` run `gh`
  behind a word the tokenizer does not unwrap; `$'gh' …` and a `gh` argument
  in ANSI-C quoting (`$'…'`) are not decoded. The fallback that runs when
  the hook itself fails tests the raw text for the word `gh`, so a quoted or
  escaped spelling slips past it.

A denial too many stops ordinary work; a denial too few lets a write through
unseen. Both matter.

## Proposed outcome

- The deny reason says that each text part and the target it is written to
  are shown together in one message.
- A shell that reads commands from standard input, in a command that
  mentions `gh`, is reported as one the guard cannot scan, so the guard asks.
- The wrappers `timeout`, `exec`, `builtin`, `noglob` and `rtk` are looked
  through, so a `gh` write behind them is checked like any other.
- A command that mentions `gh` and holds an ANSI-C quoted string is reported
  as one the guard cannot scan, so the guard asks.
- The fallback and the tokenizer-missing path recognise `gh` spelled with
  quotes, backslashes or `$`.

## Affected users and systems

- Agents that run Bash and MCP writes under Claude Code with this hook
  registered, and the people who read its deny and ask reasons.
- `smith-ctx-claude/scripts/external-write-guard.mjs`, its test
  `smith-ctx-claude/scripts/tests/external-write-guard.test.sh`, and the
  hook reference `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The shared tokenizer `smith-git/scripts/lib/git-command-tokenizer.mjs`
  stays as it is: other hooks read it.
- No new denial for a command that mentions no `gh`.
- Every new refusal is an `ask`, not a `deny`: the guard cannot tell whether
  the unread text writes.
- Tests come before the code (`smith-tests/SKILL.md`).

## Open questions

- Whether `smith-ctx-claude/scripts/coderabbit-status-check.mjs` and
  `smith-git/scripts/hooks/post-merge-pull-reminder.mjs` stay silent when a
  command nests too deeply to unwrap (`UNWRAP_DEPTH_EXCEEDED`). Both return
  `false` today. No ruling names the case.
- Whether a `gh api` call that writes pull request text (the case
  `ghApiPrTextAction` in `smith-ctx-claude/scripts/lib/gh-command.mjs`
  already recognises for `attribution-guard.mjs`) is denied at once with the
  hint of `smith-style/scripts/attribution-signatures.json`, instead of
  asking for a preview. A fix was proposed and not approved.
- Whether the abandoned shfmt parser swap (an unpushed commit on the branch
  `fix/external-write-guard-pr-review`, in its own worktree) is kept or
  deleted. It is the only copy; this change does not touch it.
- Whether tokenizer tests that assert behaviour real shells lack stay
  (`git status ;; git branch`, `time -f`, `((git branch bad_name))` in
  `smith-ctx-claude/scripts/tests/git-command-tokenizer.test.sh`).
- Whether a shfmt migration is wanted, with its threat model (accidental
  mistakes against evasion), the zsh against bash reading and where oracle
  fixtures come from.
- Where the pre-existing items left out of earlier work are tracked, and
  whether the earlier task may be closed.

## Out of scope

- A `gh` write read from a script file (`sh script.sh`, `sh < script.sh`):
  the text is not in the command. The guard stays silent unless the command
  also mentions `gh`.
- Decoding ANSI-C escapes: the guard asks instead. A decoder is a larger
  parser change; see `adr/2026-12-06-ansi-c-ask.md`.
- Items that are already done or whose premise is false: none found at
  `origin/main`; each item was re-checked against the code.
