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
  `tests/smith-ctx-claude/scripts/external-write-guard.sh`, and the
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
  `ghApiPrTextAction` in `smith-guidance/scripts/lib/gh-command.mjs`
  already recognises for `attribution-guard.mjs`) is denied at once with the
  hint of `smith-style/scripts/attribution-signatures.json`, instead of
  asking for a preview. A fix was proposed and not approved.
- Whether the abandoned shfmt parser swap (an unpushed commit on the branch
  `fix/external-write-guard-pr-review`, in its own worktree) is kept or
  deleted. It is the only copy; this change does not touch it.
- Whether tokenizer tests that assert behaviour real shells lack stay
  (`git status ;; git branch`, `time -f`, `((git branch bad_name))` in
  `tests/smith-git/scripts/lib/git-command-tokenizer.sh`).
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

## 2026-12-09: the yes is taken in the host's own dialog

### Problem

The guard decides a write may run only when a reply by the user is found in
the session transcript after the payload was shown. Two things break that:

- A Claude Code session driven over stream-json (an Orca chat, an Agent SDK
  host) writes no `origin` on a typed turn, so no reply ever counts and every
  external write is denied.
- A turn without `origin` cannot simply be trusted: in the same sessions the
  mail of another agent, such as a worker's report, is a user turn with no
  `origin` and no `isMeta`, indistinguishable from typed text. The
  transcript fields the check reads are not documented and change between
  versions.

The check also ties the guard to one harness: another harness (pi) has no
such transcript.

### Proposed outcome

- A harness-neutral core decides from a tool call whether it is an external
  write, extracts its payload, and writes the preview of that payload.
- The user's yes is taken in the host's own confirmation dialog at the moment
  of the write, with the preview in the dialog. One thin adapter per harness
  turns the core's decision into that harness's dialog.
- Where the host answers dialogs automatically (Claude Code
  `bypassPermissions`, which Orca's full access sets) or has no way to ask,
  the guard refuses and requires the host's question tool; where the host
  denies that tool as well (`dontAsk`), the guard refuses and nothing can
  approve the write. Its answer is
  recorded as a one-time approval bound to the exact call. The option labels
  are dictated by the guard; the approval is the selected label, never a
  keyword.
- The transcript-reading reply check is retired.
- A pi adapter ships in a second layer of the same change.

### Affected users and systems

- Agents that write externally under Claude Code with the hook registered,
  in an interactive session, an Orca chat or an SDK host, and the people
  who answer the dialog.
- `smith-ctx-claude/scripts/external-write-guard.mjs` and the libraries it
  uses, their tests, and `smith-ctx-claude/references/HOOKS.md`.
- Hook registration: the new PostToolUse hook needs a registration that a
  separate change makes; this change states it in `HOOKS.md`.

### Constraints

- An external write needs its payload shown and an explicit yes
  (`smith-guidance/SKILL.md`, "External writes"); the rule text holds
  without hooks.
- The guard is never bypassed. Where the host cannot show a dialog, the
  guard refuses; it does not allow.
- The threat model is kept: a write made before the person confirmed. A
  forged yes or an evaded parser stays outside it.
- Harness-specific mechanics belong in that harness's family member skill.
- No erasing command: a consumed approval is renamed.
- No `settings.json` changes.

### Open questions

- A Claude Code run with `-p` has no dialog and no question tool, and the
  hook input does not say so. The host refuses the `ask`; whether a refusal
  that dictates a way forward is wanted there is not decided.

### Out of scope

- Registering the new PostToolUse hook in any profile (the automatic
  registration change does it).
- Other guards, and the `gh` reading gaps of the earlier section above.
- Rewording `smith-guidance/SKILL.md` "External writes": no sentence there
  names the transcript mechanism.

## 2026-12-16: a `gh api` write of pull request text is refused

### Problem

Pull request text (a title, a body, a review, a comment, a merge message)
has declared commands: `gh pr create|edit|comment|review|merge|revert`,
`gh issue comment` and `gh pr-review`, listed in
`smith-style/scripts/attribution-signatures.json`. The attribution guard
already refuses the same text written through `gh api`. The external-write
guard does not refuse it: it asks, showing the payload for comment and
review endpoints, and it does not see a pull request created, edited or
merged through `gh api` at all. A person is asked to approve a route that
the repository declares wrong, and an agent learns nothing about the
command to use.

### Proposed outcome

- A `gh api` write of pull request text for which a declared command exists
  is refused at once, in every permission mode and for every harness, with a
  reason that names the command to use.
- A `gh api` write for which no command is declared keeps asking, showing
  its payload.
- Reads and writes that are not pull request text are unchanged.

### Affected users and systems

- Agents that call `gh api` under Claude Code (hook) or pi (extension), and
  the people who answered a dialog for such a call.
- `smith-guidance/scripts/lib/` (core), `smith-ctx-claude/scripts/external-write-guard.mjs`,
  `smith-ctx-pi/scripts/external-write-guard.mjs`, their three tests, and
  the `external-write-guard` text of `smith-ctx-claude/references/HOOKS.md`
  and `smith-ctx-pi/references/EXTENSIONS.md`.

### Constraints

- The command named in a reason is declared in
  `smith-style/scripts/attribution-signatures.json`, with only flags that
  signature declares.
- No core file moves.
- A command the guard cannot read in full (opaque GraphQL source, a shell
  reading its commands from standard input) is not refused: it asks, as before.

### Open questions

- None.

### Out of scope

- Deleting a comment or review, editing a comment or review by its id,
  update and delete mutations of comments and reviews, and comments on
  commits or discussions: no command is declared, so they keep asking.
- The attribution guard and its hint.
- A `gh issue edit` command: none is declared; this change does not add one.

## 2026-12-18: a read-only command is not mistaken for a hidden `gh` write

### Problem

The guard asks "a `gh` command hidden from the guard" when a command mentions
`gh` and holds an ANSI-C quoted string, or when a shell reads its commands from
standard input. Both tests read the raw text of the command, not the shell's
reading of it. A read-only listing that held a regular expression ending in
`$` inside single quotes, followed by the closing quote, and the text `gh-pr`
inside a quoted argument, stopped a pi worker at the dialog "Not fully checked:
an ANSI-C quoted string". The same core serves the Claude Code hook, so Claude
Code asks too. Every such command waits for a person.

### Proposed outcome

- A dollar sign followed by a single quote counts as ANSI-C quoting only where
  the shell would read it so: outside single quotes and not escaped.
- A command counts as mentioning `gh` only when `gh` stands as a word, not as
  part of a longer name such as `gh-pr`.
- Every real case keeps its verdict: a real ANSI-C string and a shell reading
  standard input, in a command that mentions `gh`, still ask.

### Affected users and systems

- Agents and people using the Claude Code hook or the pi extension.
- `smith-guidance/scripts/lib/external-write.mjs` (core), and the two tests
  `tests/smith-ctx-claude/scripts/external-write-guard.sh` and
  `tests/smith-ctx-pi/scripts/external-write-guard.sh`.

### Constraints

- The accepted decisions
  [2026-12-06-ansi-c-ask](adr/2026-12-06-ansi-c-ask.md) and
  [2026-12-06-stdin-shell-ask](adr/2026-12-06-stdin-shell-ask.md) hold.
- Nothing the guard asks or denies may stop being asked or denied, except the
  two false triggers above.
- The shared tokenizer `smith-git/scripts/lib/git-command-tokenizer.mjs` is
  used and not changed; no new tokenizer.
- A command the tokenizer cannot split keeps asking when its text mentions
  `gh`.

### Open questions

- None.

### Out of scope

- Decoding ANSI-C escapes.
- A command word test for `gh`: a shell reading `echo "gh pr comment 1" | sh`
  has no `gh` command word, and `$'gh'` reads as the word `$gh`, so both would
  go silent, which the accepted decisions forbid.
- The test `smith-ctx-claude/scripts/test-inject-plan.sh`, which fails
  independently.
