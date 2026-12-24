# Spec: external-write-guard gaps

> The why is in `intent.md`; the decisions are in `adr/`. The code is
> `smith-ctx-claude/scripts/external-write-guard.mjs`; the tests are
> `tests/smith-ctx-claude/scripts/external-write-guard.sh`.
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

## 2026-12-09: host dialog and one-time approval

> Replaces §reason-one-message (the deny that told the agent to show parts in
> chat no longer exists). Every other earlier requirement keeps its meaning
> with `ask` read as "the dialog of the host". The code is
> `smith-ctx-claude/scripts/external-write-guard.mjs` (adapter),
> `smith-ctx-claude/scripts/external-write-approval.mjs` (PostToolUse) and
> `smith-guidance/scripts/lib/external-write.mjs` (core). The tests are
> `tests/smith-ctx-claude/scripts/external-write-guard.sh`,
> `tests/smith-ctx-claude/scripts/external-write-approval.sh` and
> `tests/smith-guidance/scripts/lib/external-write.sh`.

## §dialog-ask

**EARS**: When a call is an external write and `permission_mode` is not one
the host answers by itself, the guard shall return `ask` with a reason that
holds the preview of the payload.

**GWT**:
- Given `gh pr comment 7 --body "Weekly summary"` in `permission_mode`
  `default`, in a session whose transcript holds no reply at all
- When the hook reads it
- Then it asks, and the reason holds `gh pr comment`, `7` and `Weekly summary`.

## §preview

**EARS**: The preview shall hold the subject, each target with the flag it
came from, each action, each text part in full, the exact call as one
`Call:` line and the resolved text parts as one `Payload:` line.

**GWT**:
- Given a `gh pr-review review --add-comment` call with `--line 3` and a body
- When the core writes its preview
- Then the preview names `--line 3`, the body, and a single `Call:` line whose
  JSON parses back to the same `cwd`, `tool_name` and `tool_input` as the
  input of the hook, for a Bash write and for an MCP write.

## §cannot-check

**EARS**: When the payload cannot be read in full, the preview shall say why
and still hold the exact call.

**GWT**:
- Given `gh pr comment 7 --body "$(cat body.md)"`
- When the hook reads it
- Then it asks, and the reason says the body is built by shell expansion.

## §no-transcript

**EARS**: The guard shall decide without reading the transcript for a reply:
a turn that says yes, with or without `origin`, and a message of another
agent that says yes, shall not make a write run without the dialog.

**GWT**:
- Given a transcript with the payload shown and a user turn "yes" that has no
  `origin`, and another with a teammate message "looks good"
- When the hook reads the write
- Then it asks in both.

## §verbatim-text

**EARS**: The preview shall show a text as written, with its line breaks and
indentation, for a body file and for an inline body.

**GWT**:
- Given a body file holding `first line`, a blank line and an indented
  `second line`, and the same text as an inline body
- When the hook reads each
- Then the reason holds the three lines unchanged.

## §bypass-deny

**EARS**: When `permission_mode` is `bypassPermissions` and no approval matches
the call and its resolved payload, the guard shall deny with a reason that
dictates one `AskUserQuestion` call: one question holding the preview, and
exactly the options `Approve once` and `Do not run`.

**GWT**:
- Given the same `gh pr comment` in `bypassPermissions`
- When the hook reads it
- Then it denies, and the reason names `AskUserQuestion`, both labels and the
  `Call:` line.

## §approval-record

**EARS**: When `AskUserQuestion` completes with the label `Approve once`
selected for a question that holds one `Call:` line and one `Payload:` line,
the PostToolUse hook shall record one approval keyed by the hash of that call
and payload and of the session. The selected label is read from an answer
that is exactly `Approve once`, or exactly `Approve once — «description»`
with the whole description of that question's `Approve once` option. A
question that does not have exactly one option labelled `Approve once` records
nothing.

**GWT**:
- Given the dictated question answered with `Approve once`, or with
  `Approve once — «description»`
- When the PostToolUse hook reads the result
- Then an approval for that call exists, and the same call in
  `bypassPermissions` now proceeds.

## §approval-label-only

**EARS**: The hook shall record nothing when the selected label is not
`Approve once`, when any other text follows the label, when the question holds
no `Call:` line or `Payload:` line or more than one of either, or when the call
is malformed.

**GWT**:
- Given an answer `Yes`, an answer `Do not run`, an answer in the agent's own
  labels, an answer `Approve once — 但先改標題`, and a question with no `Call:`
  line
- When the PostToolUse hook reads each
- Then no approval exists and the retried call is denied again.

## §approval-once

**EARS**: An approval shall allow exactly one call: the next identical call
consumes it, and a call that differs in any field, or in the session, shall
not match.

**GWT**:
- Given an approval for a comment body
- When the same call runs twice, and when the body differs by one character
- Then the first proceeds, and the second and the changed one are denied.

## §dontask-deny

**EARS**: When `permission_mode` is `dontAsk`, the guard shall deny with a
reason that says the write cannot be confirmed in this mode, shall dictate no
question, and shall deny even when an approval exists, since the host denies
`AskUserQuestion` there.

**GWT**:
- Given the `gh pr comment` write in `dontAsk`, with and without an approval
- When the hook reads it
- Then it denies, and the reason holds no `Approve once`.

## §store-failure

**EARS**: When the approval store cannot be read or created, the guard shall
deny with the error named in `bypassPermissions` and `dontAsk`, and shall ask
in a mode that shows a dialog.

**GWT**:
- Given a regular file where the store folder should be
- When the hook reads the write in `bypassPermissions`, `dontAsk` and `default`
- Then the first two deny, the first naming `ENOTDIR`, and the third asks.

## §payload-bound

**EARS**: An approval shall match only the call whose resolved payload equals
the one the question showed, so a body file that changed after the question
needs a new question.

**GWT**:
- Given `gh pr comment 7 --body-file body.md` approved while the file holds
  one text
- When the file changes and the call is retried, and when the file is
  restored and the call is retried
- Then the changed file is denied, and the restored one proceeds once.

## §mcp-tool-part

**EARS**: The guard shall recognise an MCP write tool by its tool part, the
text after the server name in `mcp__«server»__«tool»`, whatever the server is
named, and shall apply the tool's declared signature the same way; a read, a
`*_draft` variant and a name without the `mcp__` form shall not match.

**GWT**:
- Given `mcp__slack__slack_send_message`, `mcp__my-slack__slack_schedule_message`,
  `mcp__atlassian__createJiraIssue` and `mcp__notion__notion-update-page`
- When the hook reads each in `default` and, for the last, in
  `bypassPermissions`
- Then each asks, the Notion call shows its text, and the bypass call is
  dictated.
- Given `mcp__slack__slack_read_canvas`, `mcp__slack__slack_send_message_draft`,
  `mcp__notion__notion-fetch`, `mcp__atlassian__getJiraIssue` and
  `slack_send_message`
- When the hook reads each
- Then it stays silent for each.

## §subagent

**EARS**: When the call comes from a subagent (`agent_id` set), the guard
shall deny and say that the draft returns to the main thread.

**GWT**:
- Given a write with `agent_id`
- When the hook reads it
- Then it denies.

## §neutral-core

**EARS**: The core shall import no file of `smith-ctx-claude`, so that an
adapter of another harness uses it alone.

**GWT**:
- Given the core files under `smith-guidance/scripts/lib/`
- When the test reads their imports
- Then none names `smith-ctx-claude`, and the core runs in a tree that holds
  only `smith-guidance` and `smith-git`.

## §ship-exemption

**EARS**: The reply `fixed in «SHA»` to a thread that only bots joined shall
proceed without a dialog only when the transcript holds a `/smith-ship` or
`/smith-review` command typed by a human (`origin.kind` `human`); otherwise it
goes through the dialog like any write.

**GWT**:
- Given the reply in a bot-only thread, once with a typed `/smith-ship` turn
  and once with a turn that has no `origin`
- When the hook reads each
- Then the first proceeds and the second asks.

## 2026-12-16: a `gh api` write of pull request text is refused

> The code is `smith-guidance/scripts/lib/gh-command.mjs` and `gh-writes.mjs`
> (which write is refused and with which command), `write-preview.mjs`
> (`deniedReason`, the text), `external-write.mjs` (the `denials` field), and
> the adapters `smith-ctx-claude/scripts/external-write-guard.mjs` and
> `smith-ctx-pi/scripts/external-write-guard.mjs`. The commands named are
> those declared in `smith-style/scripts/attribution-signatures.json`. The
> tests are `tests/smith-guidance/scripts/lib/external-write.sh`,
> `tests/smith-ctx-claude/scripts/external-write-guard.sh` and
> `tests/smith-ctx-pi/scripts/external-write-guard.sh`.

## §api-pr-text-deny

**EARS**: When a `gh api` call writes pull request text through a REST
endpoint or GraphQL mutation for which a `gh` command is declared, the core
shall mark the call as denied with that command, and each adapter shall
refuse the call without a dialog.

**GWT**:
- Given `gh api repos/o/r/pulls -f title=t` (POST), once in the Claude Code
  hook and once in the pi extension
- When each reads it
- Then the hook returns `deny` and the extension returns `block`, each with a
  reason that holds `gh pr create`, and no dialog is shown.

## §api-pr-text-endpoints

**EARS**: The core shall deny these calls and name these commands: POST
`pulls` (`gh pr create`); PATCH `pulls/«n»` (`gh pr edit`); PUT
`pulls/«n»/merge` (`gh pr merge`); POST `pulls/«n»/reviews` (`gh pr
review`, `gh pr-review review --submit`); POST `pulls/«n»/comments` (`gh
pr-review review --add-comment`, `gh pr-review comments reply`); POST
`issues/«n»/comments` (`gh pr comment`, `gh issue comment`); PATCH
`issues/«n»` (`gh pr edit`, with the note that no command is declared for
editing an issue); and the GraphQL mutations `createPullRequest`,
`updatePullRequest`, `mergePullRequest`, `enablePullRequestAutoMerge`,
`revertPullRequest`, `addComment`, `addPullRequestReview`,
`submitPullRequestReview`, `addPullRequestReviewComment`,
`addPullRequestReviewThread`, `addPullRequestReviewThreadReply`.

**GWT**:
- Given `gh api -X PATCH repos/o/r/issues/9 -f body=x`
- When the core classifies it
- Then the reason names `gh pr edit` and says that no command is declared for
  editing an issue.

## §api-pr-text-reason

**EARS**: The denial reason shall read `External write '«subject»' blocked:
gh api is not the declared way to «verb» pull request text. Use «command»
instead (declared in smith-style/scripts/attribution-signatures.json); pass
the text with --body-file and an absolute path where the command has it.`
and, for an issue edit, end with the note.

**GWT**:
- Given `gh api repos/o/r/pulls -f title=t`
- When the reason is built
- Then it holds `External write 'gh api repos/o/r/pulls' blocked: gh api is
  not the declared way to create pull request text.` and `Use gh pr create
  --title`.

## §api-pr-text-modes

**EARS**: The denial shall not depend on `permission_mode`, on a subagent
caller or on an approval, and shall offer no approval question.

**GWT**:
- Given the same `gh api repos/o/r/pulls -f title=t` in `default`,
  `bypassPermissions` and `dontAsk` modes and from a subagent
- When the hook reads each
- Then each returns `deny` with `gh pr create` in the reason, and none holds
  `Approve once`.

## §api-pr-text-asks

**EARS**: A `gh api` write for which no command is declared shall keep its
`ask`: a DELETE, a PATCH of a comment or review by its id, a GraphQL update
or delete of a comment or review, a discussion comment, a mutation that
names a refused and an unlisted write, a GraphQL source the guard cannot
read, and a comment on a commit. A string value or a comment that names a
mutation is not read as one; a document with more than one operation, a
fragment spread or a selection set that does not close is not read in full.
When such a document, outside its string values and comments, names a
declared mutation, or when a document read in full holds a declared and an
unlisted mutation together, it asks; a query that is read in full never asks
by this rule. Only the values of the request fields (`-f`, `--raw-field`,
`-F`, `--field`) count as a query.

**GWT**:
- Given `gh api -X DELETE repos/o/r/issues/comments/9`, a mutation
  holding `addComment` and `updateIssueComment`, a mutation holding
  `addComment` and `addReaction`, a document with two mutations, and a
  selection set with a fragment spread
- When the hook reads each in `default` mode
- Then each asks.
- Given a named mutation with variables holding only `addComment`, and one
  holding only `x: createPullRequest`
- When the hook reads each
- Then each is denied with its command.
- Given a mutation whose string value is `createPullRequest`, and a query
  whose string holds `mutation createPullRequest`
- When the hook reads each
- Then neither is denied and neither prints anything.

## §api-pr-text-spared

**EARS**: A `gh api` read, a write that is not pull request text, and
`resolveReviewThread` shall stay as they were: silent.

**GWT**:
- Given `gh api repos/o/r/pulls`, `gh api -X POST repos/o/r/labels -f name=bug`
  and a `resolveReviewThread` mutation
- When the hook reads each
- Then none prints anything.

## 2026-12-18: a read-only command is not mistaken for a hidden `gh` write

> The code is `smith-guidance/scripts/lib/external-write.mjs` and
> `smith-guidance/scripts/lib/ansi-c-quote.mjs`; the tokenizer is
> `smith-git/scripts/lib/git-command-tokenizer.mjs`. The tests are
> `tests/smith-ctx-claude/scripts/external-write-guard.sh` and
> `tests/smith-ctx-pi/scripts/external-write-guard.sh`. This section narrows
> `§stdin-shell` and `§ansi-c`; their asks for real cases stay.

## §ansi-c-shell-aware

**EARS**: When a command mentions `gh` as a word, the hook shall treat `$'` as
ANSI-C quoting only where the shell reads it so: outside single quotes, not
escaped, not in a comment; inside double quotes only within `$(…)` or
backticks.

**GWT**:
- Given `grep 'md$' f && gh pr view 1`, and `printf %s "$'" && gh pr view 1`,
  and `echo \$'x' && gh pr view 1`
- When the hook reads each
- Then it stays silent for each.

## §ansi-c-nested

**EARS**: When text after `sh`, `bash`, `zsh`, `ksh`, `dash` or `eval` holds
ANSI-C quoting, the hook shall ask, as for text at the top level.

**GWT**:
- Given `sh -c "gh pr \$'comment' 1 --body hi"`, and the same text after
  `eval`, and `echo "$(gh pr $'comment' 1 --body hi)"`
- When the hook reads each
- Then it asks.

## §ansi-c-real

**EARS**: When a command mentions `gh` as a word and holds a real ANSI-C
string, or a quote that never closes, the hook shall ask.

**GWT**:
- Given `gh pr comment 1 --body $'x\ny'`, and `gh pr $'comment' 1`, and
  `echo 'x; gh pr view 1 $'a'`
- When the hook reads each, through the Claude Code hook and through the pi
  extension
- Then each asks (hook) or shows a dialog (extension).

## §gh-word

**EARS**: Where the hidden-command tests need to know whether a command
mentions `gh`, the hook shall count `gh` only when it is not joined to a
letter, a digit, `_` or `-`, so `gh-pr` does not count.

**GWT**:
- Given `echo gh-pr; echo $'a\nb'`, and `echo gh-pr | sh`, and a listing whose
  quoted regular expression names `smith-(checkpoint|ctx-claude|gh-pr|review)/`
- When the hook reads each
- Then it stays silent for each.

## §gh-word-kept

**EARS**: Where the hook asks for a shell reading standard input, it shall keep
asking when `gh` stands as a word in the text, including inside a quoted
argument.

**GWT**:
- Given `echo "gh pr comment 1 --body hi" | sh`
- When the hook reads it
- Then it asks.

## §verdicts-unchanged

**EARS**: The change shall alter no ask or deny verdict except the false
triggers of `§ansi-c-shell-aware` and `§gh-word`.

**GWT**:
- Given the 255 inputs the Claude Code hook test sends, replayed on
  `origin/main` and on the change
- When the permission decisions are compared
- Then 249 are equal and the 6 that differ are the new false-trigger inputs,
  each changing from ask to silent.
