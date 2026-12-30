# Hooks Reference — smith-ctx-claude

Detailed behavior for the guard/advisory hooks whose scripts live under
`smith-ctx-claude/scripts/`. `smith-ctx-claude/hooks.json` is the registry of
every hook the plugin registers; the owner of a hook is the skill that holds its
script, and each hook has a row in the overview of its owner's reference.
"Registration" says how the hooks register and "Verification" is the manual
checklist. `smith-git/references/HOOKS.md`, `smith-standards/references/HOOKS.md`
and `smith-serena/references/HOOKS.md` cover hooks owned by those skills. Every
hook fails open on a parse or tool error unless noted otherwise, and each ships a
self-check under `tests/`, at the path of its script; the exception is
`on-plan-exit.sh`, whose checks are in
`tests/smith-ctx-claude/scripts/inject-plan.sh`.

## Overview

| Hook | Event (matcher) | Blocks / Advisory |
|---|---|---|
| `external-write-guard.mjs` | PreToolUse (`mcp__.*`, `Bash`) | Puts the external writes it matches to the host's own confirmation dialog with the payload in it, or denies where the host answers dialogs by itself (see its section) |
| `external-write-approval.mjs` | PostToolUse (`AskUserQuestion`) | Records the one-time approval of an external write from the label the user selected (see the `external-write-guard` section) |
| `askuserquestion-arity.mjs` | PreToolUse (`AskUserQuestion`) | Blocks a multi-question call |
| `volatile-artifact-guard.mjs` | Stop / SubagentStop / SessionEnd | Advisory: lists files written under volatile paths |
| `branch-rename-open-pr.mjs` | PreToolUse (`Bash`) | Blocks renaming a branch with an open PR |
| `coined-shorthand-lint.mjs` | PreToolUse (`Edit\|Write\|NotebookEdit`) | Advisory: flags meaningless coined index codes |
| `review-orchestration-guard.mjs` | PreToolUse (`Agent\|Task`) | Advisory: prefer the toolkit orchestrator |
| `subagent-contract-guard.mjs` | PreToolUse (`Agent\|Task`) | Blocks a subagent spawn missing the read-only contract or its personal-data sentence |
| `personal-data-guard.mjs` | PreToolUse (`*`) | Blocks any tool call that carries the user's personal data |
| `skill-read-substitution-guard.mjs` | PreToolUse (`Read`) | Advisory: Read of a `SKILL.md` should be a Skill-tool invocation instead |
| `skill-claim-lint.mjs` | Stop | Blocks, once, the end of a turn whose last message claims a skill of this repository that is not loaded in the session; advisory when every unloaded claimed name is some other name |
| `skill-load-gate.mjs` | PreToolUse (`Bash\|Edit\|Write\|Agent\|Task\|WebFetch\|WebSearch\|ExitPlanMode\|mcp__.*`) | Blocks a governed action while the skill that governs it is not loaded in the session |
| `gh-stack-guard.mjs` | PreToolUse (`Bash`) | Asks before a hand-rolled stack rebase (`git rebase --onto`, raw-SHA force-push, `.git/gh-stack` edit); advisory on `gh pr create --base` |
| `rtk-find-symlink-guard.mjs` | PreToolUse (`Bash`) | Advisory: `find -L`/`rtk find -L` bug workaround (rtk < 0.46.0) |
| `coderabbit-status-check.mjs` | PostToolUse (`Bash`) | Advisory: validate CodeRabbit `--agent` output before trusting it |
| `skill-lint.mjs --hook` | PostToolUse (`Edit\|Write\|mcp__(plugin_serena_)?serena__.*`) | After a write to a `SKILL.md`: reports broken frontmatter, a description with no when-to-use clause, an unclosed fence or point-in-time content for the agent to fix |
| `exit-plan-mode-guard.mjs` | PreToolUse (`ExitPlanMode`) | Blocks `ExitPlanMode` without a prior plain-text elaboration turn |
| `stack-merge-guard.mjs` | PreToolUse (`Bash`) | Asks before `gh pr merge --delete-branch` orphans an open child PR |
| `amend-shared-commit-guard.mjs` | PreToolUse (`Bash`) | Asks before `git commit --amend` rewrites a parent branch's tip |
| `erase-guard.mjs` | PreToolUse (`Bash`) | Denies a command that erases files (`rm`, `unlink`, `shred`, `truncate`, `find -delete`, `git clean -f`, `git rm -f`, `git reset --hard`, `git checkout --`, `git checkout HEAD «path»`, `git restore` unless it only unstages, `git stash drop`, `git stash clear`, `claude rm` with a discarding flag) and names the move or `/usr/bin/trash` instead |
| `heredoc-guard.mjs` | PreToolUse (`Bash`) | Denies a heredoc with an empty body or a terminator that never appears; a complete heredoc passes |
| `attribution-model-stamp.sh` | PreToolUse (`Bash`) | Refreshes the model-id file the Claude model source reads for `Assisted-by:` trailers |
| `attribution-guard.sh` | PreToolUse (`Bash\|mcp__.*`) | Blocks a commit, pull-request text or Slack draft the agent writes unless it matches a declared write signature and its text passes the attribution rule |
| `inject-plan.sh` | UserPromptSubmit | Loads the plan, detects flags, blocks an ambiguous bare resume |
| `context-warning.sh` | UserPromptSubmit | Advisory: warns above the context threshold |
| `enforce-clear.sh` | Stop | Allows, blocks or dispatches a continuation as the session's checkpoint state answers; blocks at high context whether or not tasks are pending |
| `on-plan-exit.sh` | PostToolUse (`ExitPlanMode`) | Creates the reload flag for auto-load after `/clear` |
| `on-session-clear.sh` | SessionStart (`clear`) | Restores this session's checkpoint flag and reports the rest |
| `on-session-compact.sh` | SessionStart (`compact`) | Advisory: reminds this session of its own pending checkpoint flag; never consumes it |
| `always-loaded.mjs «file»` | SessionStart (`startup`, `clear`, `compact`), SubagentStart (all but `Explore`, `Plan`, `web-fetch` and `fork`) | Adds `AGENTS.md` and each skill its "Always loaded" line names to the context, one handler per file because one hook output is capped at 10,000 characters (https://code.claude.com/docs/en/hooks) |
| `mark-session-restart.sh` | SessionStart (`clear`, `compact`) | Records that a restart happened, and which one |
| `tool-output-hygiene.mjs` | PostToolUse (all tools) | Advisory: reminds to summarize when a tool output passes 5K tokens |

## external-write-guard

**external-write-guard** (`smith-ctx-claude/scripts/external-write-guard.mjs`)
— PreToolUse guard (matchers `mcp__.*` and `Bash`) that puts the external
writes listed below, and only those, to the user in the host's own
confirmation dialog, with the payload in the dialog, at the moment of the
write. It is the Claude Code adapter of a harness-neutral core under
`smith-guidance/scripts/lib/` (`external-write.mjs` decides whether a call is
an external write and what its payload is, `write-preview.mjs` writes the
preview, `write-approval.mjs` keeps the one-time approvals); the adapter
turns the core's decision into a hook decision. The guard reads no
transcript to find a reply: a user turn that says yes, with or without
`origin`, and a message of another agent (a teammate, a worker's report)
never lets a write run without the dialog. Threat model: it stops an agent
that writes before the person confirmed, by haste or a mistaken belief that
it has a yes; it does not stop an agent that sets out to forge a yes or
evade the parser (a pre-filled AskUserQuestion answer, a wrapper script, a
`gh` alias), which permissions, sandboxing and model behavior have to cover.
The guard also looks through the wrappers `timeout`, `exec`, `builtin`, `noglob` and `rtk`, which the shared tokenizer does not unwrap; a `gh` word spelled with quotes, backslashes or `$` counts as a mention of `gh` when the tokenizer is missing or the hook fails. A write read from a script file (`sh script.sh`) stays unseen.
Decision per matched call:

| Situation | Decision |
| --- | --- |
| A `gh api` write of pull request text for which a `gh` command is declared (below) | `deny`, in every mode and from a subagent, before any other row: the reason names the declared command; no approval question is offered |
| Called from a subagent (`agent_id` set) | `deny`: return the draft to the main thread |
| `permission_mode` is `dontAsk` (the host denies `AskUserQuestion` too, so nothing can approve the call) | `deny`: the reason says the write cannot be confirmed in this mode |
| An approval for this exact call and payload exists (below) | `allow`, and the approval is consumed |
| `permission_mode` is `bypassPermissions` (the host answers dialogs by itself) | `deny`, with the dictated `AskUserQuestion` form (below); `deny` naming the error when the approval store cannot be read |
| Any other mode | `ask`: the reason is the preview, which the host shows in its dialog; the same fallback when the guard fails is `deny` in `bypassPermissions` and `dontAsk` |
| A single-step `gh pr-review comments reply` with one inline body of exactly `fixed in «SHA»` and no extra positional argument, the SHA a commit in the working repository, no `GH_REPO`/`GH_HOST`, `--hostname` or host-qualified `-R`, a `/smith-ship` or `/smith-review` command the user typed in this session (a turn with `origin.kind` `human`; a `Skill` call by the assistant, or a turn without `origin`, does not count), and a `--thread-id` whose comments GitHub reports as all `Bot`-authored (one `gh api graphql` lookup; any failure counts as not) | none (mechanics, `@smith-guidance`) |

The preview is the reason text: `External write: «subject»`, a line
`Not fully checked: «cause»` when the payload cannot be read in full (a body
from stdin, `--input` or an unreadable file, a body, file path or target
built by shell expansion, a body file read by a command with other steps, a
short flag with letters or a value attached (`-cb`, `-bTEXT`, `-XPOST`,
whose parsing the guard does not replicate), a `gh` flag outside the guard's
known list (`KNOWN_GH_WRITE_FLAGS`), `GH_REPO`/`GH_HOST` set on the command
line, a GraphQL query built by shell expansion, an MCP tool or field without
a declared signature, a shell that reads its commands from standard input
(`… | sh`, `bash <<EOF`, `bash -s`) or an ANSI-C string (`$'…'`) in a
command that mentions `gh`, a command nested too deeply to unwrap, or the
hook failing after it matched the call), one line per payload part
(`Target: «flag and value»`, `Action: «verdict or method»`, `Text: «the whole
text»`), a line `Call: «the exact call as JSON, keys sorted»` and a line
`Payload: «the resolved text parts as a JSON list»`. A text is shown as
written, with its line breaks and indentation (a text of several lines
follows `Text:` on its own lines, ended by `(end of text)`), and is never
cut, since the person has to see all of it; the content of a body file is
the text that the file holds when the guard reads it. Where the cause is
shown, the person decides on the call itself.

**Where the host answers dialogs by itself.** In Claude Code
`bypassPermissions` the host answers an `ask` without the person, so the guard denies instead. The deny reason dictates one
`AskUserQuestion` call: one question whose text is exactly the preview block
of the reason, with the `Call:` and `Payload:` lines, and exactly two options
labelled `Approve once` and `Do not run`. The labels are dictated because a
keyword match missed the approval when the agent chose its own labels; the
approval is the selected label, never a word. The PostToolUse hook
`smith-ctx-claude/scripts/external-write-approval.mjs` reads `tool_input`
and `tool_response.answers` of that call and records an approval only for a
question that holds exactly one valid `Call:` line and one valid `Payload:`
line and whose single selected label is `Approve once`. The host may return
that label followed by ` — ` and the option's description: the answer also
counts when it is exactly that, with the whole description of the same
question's `Approve once` option, and any other text after the label does not.
A question without exactly one option labelled `Approve once` records nothing.
The approval is keyed
by the hash of the call and of the payload in those two lines (`cwd`,
`tool_name`, `tool_input`, keys sorted, and every resolved text part,
including the content of a body file) and bound to the session id; the next
PreToolUse call with the same fields and the same resolved payload renames it
to `.used` and proceeds, once. A call that differs in any field, a body file
that changed after the question, another session, or a second identical call
goes back to the deny. The store is
`smith-external-write-approvals/«session»/` under the OS temp folder, created
with mode 0700; nothing erases a used approval. When the store cannot be read
or created, `bypassPermissions` denies with the error named, never `ask`,
since the host would answer it. The same approval also lets a call through
in a mode that asks, so one approval is not asked twice.

`dontAsk` denies `AskUserQuestion` itself (`permission-modes.md` of the
Claude Code documentation, "Allow only pre-approved tools with dontAsk
mode"), so no question can complete there: the guard denies the call and
dictates nothing; the way forward is a mode that shows a dialog. A `-p` run
has no dialog and no question tool, and the hook input does not say that the
run is `-p`: the host refuses the `ask`, and the write does not run.

**Registration**: `smith-ctx-claude/hooks.json` registers a PostToolUse entry
on `AskUserQuestion` for `external-write-approval.mjs`, beside the PreToolUse
entries of `external-write-guard.mjs`.

Without it nothing records an approval: in the modes that show a dialog
(`default`, `acceptEdits`, `plan`, `auto`) the guard still asks and the
write proceeds on the person's answer; in `bypassPermissions` every external
write is denied, since the dictated question cannot approve it; in `dontAsk`
every external write is denied as before.

Payload leaves (`smith-guidance/scripts/lib/write-payload.mjs`): an MCP write is checked
against its declared signature in `smith-guidance/scripts/lib/write-signatures.mjs`,
which gives every field of the tool's input schema one role: `content`
(published text, shown in the preview), `target` (where it is
published, shown too),
`reference` (content the call points to but does not carry, such as a
template, cover image or uploaded file; a Notion `icon` or a Confluence
`body.value` counts as one when its value is a URL) or `structural`
(publishes nothing, such as `cloudId` or `allow_async`). A tool with no declared
signature, a field the signature does not declare, or a `reference`
field with a value cannot be checked, so the guard asks, as it did for
every MCP write before; the preview then says so. Inside a content or target field the leaves are
every string, every number (an ID included: `transitionId`, `sprintId`,
a nested `priority.id`), the key name of every `true` flag
(`allow_deleting_content`), and the key name of every value that clears
a field (`null`, `false`, an empty string or list), reference fields
included, so clearing a Jira description, a Notion property or a cover is
shown too, and the action, such as a
`command` of `replace_content`, is shown too; `old_str` is a locator,
except that it counts when its `new_str` is empty, since that text is
deleted, and the empty `new_str` then needs no line of its own. When a tool's input schema changes, its signature must be
updated, or the new field makes the guard ask. On the Bash channel, the
`--body`/`-b`, `--comment`/`-c` (close or reopen) and `gh api` field
values plus the contents of `--body-file`/`-F` and `@file` fields, with
the target as target leaves: the PR or issue number, `-R`/`--repo`, `--hostname`, the
`gh api` endpoint, and `--pr`/`--thread-id` plus any positional argument
after `reply` for `gh pr-review`, or `--pr`, `--review-id`, `--path`,
`--line` and `--start-line` plus any positional argument after `review`. The action is a content leaf too: the
review verdict (`approve`, `request-changes`, `comment`, or the
`gh pr-review --event` value), `delete-branch`
on close, and the `gh api` HTTP method (`POST`, `PATCH`, `DELETE`). A
body file must be a regular file (not a link or FIFO); a background
process that rewrites it after the check is not detected. A `gh api` endpoint ending in `graphql`
(a bare name, a path or a full URL) is GraphQL. A `gh api` write of
pull request text is denied at once, with the declared command named, when
the core knows one (commands of `smith-style/scripts/attribution-signatures.json`):
POST `pulls` (`gh pr create`); PATCH `pulls/«n»` (`gh pr edit`); PUT
`pulls/«n»/merge` (`gh pr merge`); POST `pulls/«n»/reviews` (`gh pr review`,
`gh pr-review review --submit`); POST `pulls/«n»/comments` (`gh pr-review
review --add-comment`, `gh pr-review comments reply`); POST
`issues/«n»/comments` (`gh pr comment`, `gh issue comment`); PATCH
`issues/«n»` (`gh pr edit`; the reason adds that no command is declared for
editing an issue); and the GraphQL mutations `createPullRequest`,
`updatePullRequest`, `mergePullRequest`, `enablePullRequestAutoMerge`,
`revertPullRequest`, `addComment`, `addPullRequestReview`,
`submitPullRequestReview`, `addPullRequestReviewComment`,
`addPullRequestReviewThread` and `addPullRequestReviewThreadReply`. The core
returns them in a `denials` field and `deniedReason` of
`write-preview.mjs` words the reason, for this hook and for the pi
adapter alike. Every other `gh api` write keeps the dialog: a DELETE, a
PATCH by comment or review id, a GraphQL update or delete of a comment or
review, a discussion comment, a mutation that mixes a listed and an
unlisted name, a document that names a listed mutation but is not read in
full (several operations, a fragment spread, an unclosed selection set),
a query source the guard cannot read (`--input`,
`query=@file`, expansion) and a comment on a commit. A write
whose leaves are all targets counts as a write with no text. Every
positional argument after the subcommand, skipping the values of body
and global flags, is a target leaf, so the value of an allowed flag the
guard does not parse as taking one (`--reason`, `--duplicate-of`) must be
shown too rather than hiding the PR or issue number. Shell values are literal
only when the whole command has no `$`, backtick, unquoted glob or brace, or
leading `~` outside single quotes; otherwise a value holding one is
opaque. A `$(cat <<'EOF' … EOF)` body with a quoted delimiter is read as
literal text unless the delimiter line also appears inside it. A
command whose subcommand or endpoint itself comes from expansion is not
recognised as a write at all, the same command-substitution limitation
described below. Shell redirections (`2>&1`, `> out.txt`, `2>/dev/null`,
`&> log`) are not part of the write: they do not split the command and
are not target leaves. Whitespace in a text part is collapsed in its line; the `Call:` line keeps the text as it is. The guard does not
track whether an approved payload was already posted: that one yes
covers one write is `@smith-guidance`'s rule, not the hook's check. On the **MCP channel**: those write tools: Jira/Confluence
create·edit·transition·comment, both the older names and the current
`addOrEditJiraIssueComment` and `create`/`updateConfluenceContent`;
`executeWrite`/`executeDestructive`, whose operation is opaque to the hook;
Notion create·update·move·duplicate·delete·restore and
send-message-to-session;
non-draft Slack sends, schedules, canvases, lists, file shares and new
channels. The list is not exhaustive: reactions and resolving a discussion
stay unmatched because they publish no words and need only the user's
instruction for that action; an unmatched write that publishes words still
needs the user's yes in the host's dialog or in chat (`smith-ctx-claude/SKILL.md`). Read/search/fetch
tools and every `*_draft` variant fall through untouched. A tool is matched
by its tool part, the text after the server name in `mcp__«server»__«tool»`,
whatever the server is named (the plugin names of Claude Code, a server the
user named, and the names pi derives from its configuration all match), so a
call can gain a dialog and never lose one; the declared signatures are keyed
by the tool part too. The write set is a pre-compiled `const` in
`smith-guidance/scripts/lib/external-write.mjs` (its single source of truth). On
the **Bash channel** (reusing `unwrappedCommandSegments` from
`smith-git/scripts/lib/git-command-tokenizer.mjs`, which layers `eval`/`sh -c`/`bash -c`
(separate option flags before `-c`, e.g. `bash -e -c "..."`, AND clustered
single-dash short flags ending in `c`, e.g. `bash -ec "..."`/`sh -xc "..."`,
are both recognized, not just the bare `-c` form)/`command`-prefix
(including POSIX `command -p`)/`sudo`/`nice`/`time`/`nohup`/`env`-prefix
(including a leading `VAR=value` before the real command for `env`, and each
wrapper's own common value-taking flags — `sudo -u`/`-g`/`-h`/`-p`/
`--chdir`, `nice -n`, `time -f`/`--format`, `env -u`/`--chdir` — so the
flag's value is never misread as the real command; `env -S`/`--split-string`
is a special case, since its value is itself a shell-word-split
mini-command-line, not an opaque value to skip — its whitespace-separated
words become the real command and arguments, e.g. `env -S "git commit
--amend"` correctly resolves to `git commit --amend`)/bare subshell-paren (`` (cmd) ``/`` ( cmd ) ``, including combined
with another wrapper like `` (sudo cmd) `` or nested like `` ((cmd)) ``,
recursively — each stripped paren layer consumes one level of the same
depth budget as `eval`/`sh -c`, so a deeply-nested subshell fails closed the
same way)/absolute-path unwrapping — ALL of the above compose freely with
each other, in any order and any depth (e.g. `sudo sh -c '...'`, a wrapper
followed by a shell, is fully unwrapped, not just the reverse `sh -c 'sudo
...'`), each layer consuming one level of the shared depth budget. A
subshell containing a `;`/`&&`/`||`-joined compound command (e.g. `(cd /tmp
&& git commit --amend)`) is recognized as ONE balanced, quote-aware group at
the string level BEFORE tokenization (not by naively splitting on those
characters first and gluing the parens back on afterward), so its inner
content is re-processed as its own independent command list — `cd /tmp` and
`git commit --amend` both surface as their own detected segments, and
whatever follows the closing paren (e.g. `&& echo done`) is still processed
too. This inner re-processing works on the ORIGINAL raw string content, not
a rejoin of already-dequoted tokens, so a quoted multi-word argument inside
the parens (e.g. a commit message containing text that looks like a flag)
survives as the single token it always was — unlike `eval`/`sh -c`, which DO
rejoin already-split tokens with plain spaces before re-parsing, faithfully
reproducing real bash's own loss of quote boundaries when `eval` is given
multiple pre-split arguments (verified against real bash; this asymmetry
between paren-handling and `eval`/`sh -c` is intentional, not an
inconsistency — parens don't re-tokenize their content in real bash the way
`eval` does, so this hook doesn't either). Clustered short flags are split
at
whichever character in the cluster is the first value-taking one (e.g.
`gh pr merge -dR owner/repo` splits into `-d` and `-R owner/repo`, not one
opaque `-dR` token), recursively up to 7 levels deep (an 8th nested wrap hits
the depth limit and fails closed — see below), on top of the existing
quote/escape-aware `commandSegments` tokenization, and normalizes flag
position and attached/assignment forms — `-Xvalue`, `-X=value`,
`--flag=value` — before matching; a command nested deeper than the unwrap
limit fails CLOSED — treated as an external write requiring `ask` — rather
than silently falling through unrecognized, since giving up on unwrapping
is not evidence the command is safe. **Known gaps**: each wrapper's
value-taking flags are modeled against its common/likely usage, not its full
flag surface — `sudo`'s `-r`/`--role`/`-t`/`--type` (SELinux), and a bare
`sudo VAR=value` (unlike `env`, `sudo` does not treat a leading
`VAR=value` as an environment assignment by convention), are not recognized
as consuming a value, so in those specific cases the value could be misread
as the real command, silently missing the wrapped command underneath.
`env -S`'s word-splitting only handles plain whitespace separation, not its
documented backslash escape sequences or `${VAR}` substitution — an `-S`
value relying on either of those is not evaluated the way real `env` would
evaluate it, so the resulting "command" could differ from what real `env`
would actually run; this is a narrow, shebang-line-oriented feature
(`#!/usr/bin/env -S ...`), not common in interactive/agentic use):
`gh pr comment`/`gh issue comment`
(always), `gh pr review` when a submit flag is present (`-a/--approve`,
`-c/--comment`, `-r/--request-changes`, including a clustered short form like
`-ab` or `-abTEXT` whose leading letters hold one of them), `gh pr close`/`gh
pr reopen`/`gh issue close`/`gh issue reopen` when `--comment` or a short
flag cluster containing `c` (`-c`, `-dc`, `-cVALUE`) is present, `gh pr-review
comments reply` (this repo's own documented review-thread-reply path,
`@smith-gh-pr` "Posting Review Findings" — detected by the literal `reply`
token appearing anywhere in the command, not by its position, so a
documented-valid reordering like `gh pr-review comments --pr 1 reply ...`
is still caught; `gh pr-review threads resolve`/`list` are not flagged —
they publish no words (resolve / read), same allowlist principle as
`resolveReviewThread` below), `gh pr-review review` with `--add-comment` (an
inline comment, published with the review) or `--submit` (`--start` opens a
pending review and publishes nothing, so it is not flagged),
`gh api` against an endpoint matching `/comments` or `/reviews` (with or without a
trailing query string) when the request is a write (explicit
`-X`/`--method` `POST/PUT/PATCH/DELETE`, or an implied `POST` from
`-f`/`-F`/`--raw-field`/`--field`/`--input` not overridden by an explicit
`--method GET` — verified
against real `gh api` traffic via `GH_DEBUG=api`, not inferred from
`gh api --help`'s silence on `--input`: an earlier draft of this guard
wrongly excluded `--input` on that inference and a review round caught it),
and `gh api graphql`/`gh api /graphql` whose query text names a
comment/review/discussion write mutation from a fixed allowlist verified
against GitHub's live GraphQL schema (`gh api graphql -f query='{ __type(name:
"Mutation") { fields { name isDeprecated } } }'`) — every name in that
allowlist is a real, explicit `const`, not an inferred pattern; anything not
listed (including `resolveReviewThread`/`unresolveReviewThread`, which
publish no words, and non-comment mutations)
falls through unflagged by construction, not by semantic judgment. A global
flag like `-R`/`--repo` may appear anywhere in the command (before or after
the resource/subcommand) without defeating detection. A single Bash call
chaining more than one detected write (e.g. `gh pr comment ... &&
gh pr review ... --approve`) still triggers only one `ask` prompt — Claude
Code intercepts the whole tool call, not each `gh` invocation separately —
but the prompt names every write found across the whole command, not just
the first, so approving it is an informed decision about all of them.

**Known limitations** (verified, not assumed — each checked against real
`gh`/shell behavior before being accepted as out of scope): true shell
**command substitution and variable expansion** (`` gh $(echo pr) comment ``,
`` X=comment; gh pr $X ``) cannot be resolved by a static hook without
actually executing the untrusted substituted text, which the hook itself
must not do — permanent, not a tracked-fixable gap. `gh api graphql`/`gh
api /graphql` with the query sourced from a file (`-f`/`-F query=@file`) or
a raw `--input file` body is flagged unconditionally, not scanned for a
mutation name — the file content is opaque to the hook, so there is nothing
for the mutation-name allowlist to match against, and "can't tell" is
treated the same as the unwrap-depth-exceeded case above: `ask`, not
silently pass. This means an opaque-sourced GraphQL *read* also prompts
(a safe-direction false positive, not a bypass). PR/issue *creation* (`gh pr create`,
`gh issue create`) and *edit* (`gh pr edit --body`, `gh issue edit --body`,
`gh api -X PATCH .../issues/{n}` without a `/comments` or `/reviews` path
segment) are both out of scope here — a separate, narrower future guard is
planned for blocking `gh pr create --draft` before local review reaches
convergence (CodeRabbit skips draft PRs); PR/issue *edit* coverage is not
yet planned as its own item and should be before relying on this guard for
PR/issue body edits. Other `gh` resources that can carry human-authored
content — `gh release create/edit --notes`, `gh gist create/edit`, `gh repo
edit --description` and similar — are NOT audited or covered here; this
guard's scope is PR/issue comment, review, reply, and close/reopen comment
only. `git push` remains uncovered here; it still needs the user's explicit
instruction, and the commit messages and branch name it publishes are payload:
the commit messages are shown before they are published, and the branch name
before the push unless the user chose it (`@smith-gh-pr` PR Creation Workflow step 4,
`@smith-guidance` Safety Rules). `smith-git/scripts/lib/git-command-tokenizer.mjs` is loaded via a `dynamic import()`
inside the Bash-channel path only, not statically at the top of the file —
a missing or malformed copy of that shared file therefore can't disable the
MCP channel (which has no file dependency of its own) and, on the Bash
channel specifically, fails CLOSED (`ask`), not open, for every Bash
command that contains the word `gh` (reads such as `gh pr view` included),
whether the tokenizer fails to load or throws while splitting the command;
a command without `gh` passes silently. The test suite runs the guard from
a copy without the tokenizer to check both sides, and that an MCP write
still gets the dialog.

## askuserquestion-arity

**askuserquestion-arity** (`smith-ctx-claude/scripts/askuserquestion-arity.mjs`)
— PreToolUse guard (matcher `AskUserQuestion`) that blocks a call carrying
more than one question object: one item per turn. Note this also blocks
legitimate multi-question clarification; skip registering it if you want the
tool's native 1–4-question behaviour.

## volatile-artifact-guard

**volatile-artifact-guard** (`smith-ctx-claude/scripts/volatile-artifact-guard.mjs`, over the
core `smith-removal/scripts/lib/volatile-paths.mjs`; the pi adapter is
`smith-ctx-pi/scripts/volatile-artifact-guard.mjs`)
— Stop/SubagentStop/SessionEnd guard that streams the transcript and, if the
session wrote files under volatile prefixes (`/tmp`, `~/Downloads`,
`$CLAUDE_JOB_DIR/tmp`), prints an **advisory** `systemMessage` listing them so
nothing durable is stranded before exit. Advisory only — it never blocks.

## branch-rename-open-pr

**branch-rename-open-pr** (`smith-ctx-claude/scripts/branch-rename-open-pr.mjs`,
the Claude Code adapter of the core `smith-git/scripts/lib/branch-rename.mjs`;
the pi adapter is `smith-ctx-pi/scripts/branch-rename-open-pr.mjs`) — PreToolUse guard (matcher `Bash`) that blocks a `git branch -m`/`-M`/`--move`
rename of a branch whose head still has an open PR (renaming closes the PR
unrecoverably). If `gh` cannot verify PR state (error or timeout) it
escalates to a permission prompt rather than silently allowing — because the
action it guards is unrecoverable; when `gh` is not installed it allows
(the check is not applicable).

## coined-shorthand-lint

**coined-shorthand-lint** (`smith-ctx-claude/scripts/coined-shorthand-lint.mjs`, over the
core `smith-standards/scripts/lib/coined-shorthand.mjs`; the pi adapter is
`smith-ctx-pi/scripts/coined-shorthand-lint.mjs`)
— PreToolUse guard (matcher `Edit|Write|NotebookEdit`) that emits an
**advisory** when an edit introduces a cluster of meaningless coined labels
matching `[A-Z][0-9]{1,2}` (e.g. `T1`, `S5`) — the internal index codes
`smith-standards` says to replace with a term the field or the team already uses. Fires at
`minDistinctTokens` distinct labels (default 2) so an incidental single use is
not flagged; genuinely-standard tokens go in
`smith-standards/coined-shorthand-config.json`'s allowlist. Advisory only,
never blocks (a script cannot tell a meaningless code from a meaningful one).

## skill-lint

**skill-lint** (`smith-ctx-claude/scripts/skill-lint.mjs`, over the core
`smith-skills/scripts/lib/skill-lint.mjs`; the pi adapter is
`smith-ctx-pi/scripts/skill-lint.mjs`) checks skill files
against the rule that a `SKILL.md` holds no point-in-time content (decision
ADR-004 in `docs/smith-ctx-claude/design.md`) and the rule that its
frontmatter `description` says when to use the skill (decision ADR-003): a
description passes when it holds "use when", "use whenever", "use before",
"use first" or "use for", in any letter case. It runs two ways:

- As a command, `node smith-ctx-claude/scripts/skill-lint.mjs [file ...]`
  lints the given files or, when none is given, the `SKILL.md` of the
  repository root and of each directory directly under it (`--root
  <directory>`, given alone, names another root). It prints one
  `path:line: rule: text` line per finding, then a summary line with the
  number of files checked and of findings. It exits non-zero on any finding
  and when it found no skill file to check. The test runner calls it this
  way, so the suite fails while a skill file in the checkout breaks a rule.
- As a hook, `skill-lint.mjs --hook` is a PostToolUse guard (matcher
  `Edit|Write|mcp__(plugin_serena_)?serena__.*`). The write has already happened;
  the hook lints the written `SKILL.md` and answers `decision: "block"` with
  the findings, which the agent then has to fix; a failure to list or read what was
  written is answered with a block as well. It acts on `Edit`, `Write`
  and Serena's writing tools only, so reading a skill file never triggers
  it. A relative path is resolved against the session's working directory
  for `Edit` and `Write` and against Serena's project root for a Serena
  tool (the session's working directory when that root cannot be found). Serena's `replace_in_files`, which names a directory or nothing,
  has every `SKILL.md` in that directory and one level below it linted.
  Other files, documents under `references/` included, are never linted.
  Input that does not parse and a path that no longer exists give no
  answer. Not covered: a skill file more than one level below the
  directory `replace_in_files` names, a file it selects by glob alone, and
  a write through a path whose last segment is not exactly `SKILL.md`.

Registered user-globally, the hook applies to a `SKILL.md` of any
repository or plugin on the machine, the `name` equals directory rule
included.

Rules, each reported under its name:

- `frontmatter`: the file opens with a `---` block that closes, its `name`
  equals the directory name, and its `description` is not empty. Only
  top-level keys are read, as plain or quoted text on the key's line or as
  text on the indented lines below it, not as full YAML.
- `fence`: a code fence that is never closed, which would hide every line
  after it from the other rules.
- `unreadable`: the file could not be read.
- `date`: a calendar date or a year and month written with hyphens, as
  `YYYY-MM-DD` and `YYYY-MM`.
- `reference`: a pull-request or issue number written with its word or in
  brackets, a cross-repository `owner/repo#number`, a `pull/` or `issues/`
  URL path, the word commit followed by a hash, or a ticket key of two to ten
  capital letters, a hyphen and two or more digits (`ADR`, `ISO`, `UTF`,
  `SHA`, `RFC` and `GPT` are not ticket prefixes). A bare `#123` or a bare hash is not
  matched.
- `status`: wording tied to work in progress ("as of", "awaiting review",
  "not yet merged").
- `history`: wording that recounts an incident or how a rule came about
  ("a prior version of this file", "incident history", a leading
  "Correction:").

Fenced code blocks, inline code spans and `«placeholder»` text are skipped,
so a date format given as an example passes. Every content rule matches a
fixed list of patterns; a date, a reference or an account written another
way is left to review. A line gets one finding, named after the first rule
it breaks.

## review-orchestration-guard

**review-orchestration-guard** (`smith-ctx-claude/scripts/review-orchestration-guard.mjs`)
— PreToolUse guard (matcher `Agent|Task`) that emits an **advisory** when a
subagent is spawned whose `subagent_type` starts with an orchestrated-toolkit
prefix (default `pr-review-toolkit:`, in
`smith-ctx-claude/review-orchestration-config.json`): invoke the toolkit's
orchestrator (`/review-pr`, or `/smith-review` which marshals it) so its full
applicable agent set runs, instead of hand-picking individual agents. Advisory
only (a one-off targeted spawn is legitimate).

## subagent-contract-guard

**subagent-contract-guard** (`smith-ctx-claude/scripts/subagent-contract-guard.mjs`)
— PreToolUse guard (matcher `Agent|Task`) that **blocks** a subagent spawn
whose prompt does not carry the canonical read-only contract from
`smith-subagents/SKILL.md` ("Contract template"), and prints that block in
the refusal so pasting it is the cheapest way forward. The text it prints is
read from that section at run time; the text it enforces is the constant
`REQUIRED_CONTRACT` in `smith-ctx-claude/scripts/lib/contract-template.mjs`.
What it reads is the INSTALLED copy — the path resolves next to the running
script: the plugin cache with a GitHub install, the checkout with a checkout
install, never the worktree you are sitting in. Editing the block on a branch
changes nothing until it is merged and installed.

Why it blocks rather than advises: the rule was documented-only, and that
failed every time it was measured. Most of the contract's clauses are also
stated, in other words, in the CRITICAL bullets above the template — so a
writer working from memory reproduces those. Two are not reproduced. One
("restate the exact values you observed; do not summarize them away") has no
counterpart in that section at all; the nearest bullet assigns restating to
the MAIN THREAD, not to the subagent. The other ("if a step seems to need a
mutation, describe it for the main thread instead of doing it") has a
counterpart that is strictly narrower — it covers mutation of *shared
artifacts* only — which leaves room to argue that some particular write is
not covered. Re-derivation therefore does not fail at random: it loses the
same ground every time, and no further prose closes that.

The prompt may carry the block either plain or still in the `>` blockquote
form it has in `SKILL.md` — quote markers are stripped before matching, so the
form you get by copying the source is the form that works. Matching ignores
case and re-wrapping, and requires the whole block in one unbroken run.

Exempt: plugin-namespaced subagent types (`plugin:agent`, e.g.
`pr-review-toolkit:code-reviewer`), which ship their own definitions, plus
the types listed in `smith-ctx-claude/subagent-contract-config.json`, which
holds the same kind of case — built-in helpers a command spawns for you. The
read-only contract was not written for either. That list is the only source;
the guard carries no
hardcoded fallback, so emptying it removes every name-based exemption.
Read-only-sounding built-ins are deliberately NOT on it: `Explore` and `Plan`
are granted Bash and the write-capable `mcp__` tools, and `fork` inherits the
full grant, so the contract still has something to withhold from all three.

A bounded editor spawn declares itself by opening a line with `EDITOR ROLE`,
capitalised — leading list, heading or emphasis markup is tolerated, and up to
three spaces of indent, but not four, which is a code block. It is a
DECLARATION, not a content check: any line that begins with those words claims
the exemption, so do not paste examples of the declaration into an ordinary
prompt. A mid-line mention does not count, nor does a `>`-quoted line — quote
markers are stripped for contract matching only, never for the declaration.

The contract's closing personal-data sentence (`PERSONAL_DATA_SENTENCE` in
`scripts/lib/contract-template.mjs`) is checked first and on its own, on every
spawn that carries prompt text. The editor declaration, the exemptions and the
per-checkout opt-out below waive the read-only clauses only, never this
sentence: a spawn without it is blocked and recorded `blocked`, and the
refusal prints the sentence to paste. Every subagent holds the user's identity
in its context, and the prompt passed in the spawn is the main thread's even
when the subagent's definition is not, so there is always somewhere to paste
it. The sentence is an instruction: `personal-data-guard` backs only the part
of it that a spelled-out string in a tool call can show.

A payload with no `tool_input` keys at all is a malformed call and passes
through untouched. One that carries fields but no usable `prompt` string is
recorded as unchecked and names the fields it did see, because that is exactly
what an upstream rename of the payload's shape would look like. Per-checkout
opt-out: `touch <checkout>/.claude/subagent-contract-guard.disabled`. It
waives a check that WOULD have applied, so it outranks the editor declaration
— a waived self-declaration is recorded `unenforced` — but not the exemptions,
which are non-applicability rather than a bypass: the read-only contract was
never meant for them. It does not rescue a spawn the guard blocks for want of a
writable ledger; only a writable path, a different `CLAUDE_CONFIG_DIR`, or
unregistering the hook does. A missing or malformed config file is not
silently equivalent to an empty one: it removes every name-based exemption AND
says so.

Every spawn the guard sees is appended to a ledger at
`${CLAUDE_CONFIG_DIR:-$HOME/.claude}/plans/.spawn-ledger-<checkout-key>`, one
JSON object per line, tagged with the branch it was spawned on.
`smith-ctx-claude/scripts/spawn-ledger-report.mjs` reads it and prints the
verdict `/smith-preflight` quotes, which is what turns `subagent-contract`
from an attested check into a machine one that survives `/clear`.

Read that verdict for what it measures. `PASS` means no spawn reached the tool
unaccounted for — it counts spawns the guard excused (`exempt`, `editor-role`)
and spawns it refused (`blocked`) alongside spawns that carried the contract,
because all four are accounted for. It is not a claim that every subagent
honoured the contract, which no hook can verify. And it covers the
`Agent`/`Task` tool channel only: a skill the harness runs in a subagent of
its own, an agent the `Workflow` tool spawns, or a cloud review agent never
raises that event and so never reaches the ledger.

A spawn allowed without being checked (the opt-out, an unreadable contract
source, a non-text prompt, or the guard itself crashing) is recorded as
`unenforced` and FAILs — never a silent pass. So does a ledger line the
reporter cannot parse, a verdict it does not recognise, and a ledger file that
exists but cannot be read: a record that cannot be read cannot support a
`PASS`. The branch tag narrows only the ACCOUNTED-FOR records: a record that
cannot be shown to have been checked is never filtered away by branch, so no
branch name, missing branch, or detached HEAD can hide one. Over-counting is
the safe direction, and the verdict says so. An accounted-for record that
carries no branch is counted on every branch as well.

Every advisory the guard has for one spawn is written as a single JSON object.
Claude Code treats two objects on stdout as a parse failure and would lose
both (per https://code.claude.com/docs/en/hooks, retrieved 2026-09-28).

Two limits worth knowing. The ledger is keyed by the checkout's path, so it
outlives the checkout: delete a worktree and recreate one at the same path and
branch, and the new one inherits the old one's records. And a record filed
under a raw working directory — which happens only when git was unavailable at
spawn time — is found again only by a report run from that same directory.

That FAIL does not clear. The ledger is append-only and the unchecked spawn
really did run, so a later correct spawn does not erase it; the guard says so
at the time and names the ledger path. When the cause was damage rather than a
real unchecked spawn, inspecting and pruning that file is a legitimate repair
— it is a local audit trail under `plans/`, not a tamper-evident log — but do
it deliberately and say so, because deleting the file entirely downgrades the
verdict to `SKIP:no-ledger`, which is softer than the truth.

When a spawn can be neither checked nor recorded, the guard blocks it rather
than let it run with no trace anywhere. The one exception is the opt-out: that
is your explicit instruction to stand down, so a spawn that carries the
personal-data sentence fails open with an advisory instead.

## personal-data-guard

**personal-data-guard** (`smith-ctx-claude/scripts/personal-data-guard.mjs`,
the Claude Code adapter of the core `smith-guidance/scripts/lib/personal-data.mjs`;
the pi adapter is `smith-ctx-pi/scripts/personal-data-guard.mjs`)
— PreToolUse guard (matcher `*`) that **blocks** a tool call whose input
spells out one of the user's protected strings. It runs for the main thread
and for every subagent alike: hooks from `settings.json` fire inside
subagents (per https://code.claude.com/docs/en/hooks, retrieved 2026-09-27).

Why it exists: on 2026-09-27 two research subagents each put the user's email
address into the query string of a request to an open-access lookup service
that requires an `email` parameter. The address came from the identity context
every subagent is given; the instruction not to pass it on was prose, and
prose did not hold.

It is a guard against carelessness, not against intent. It catches an agent
that writes the string down as it holds it, which is what happened. An agent
set on sending the data can encode it, split it, or have a program read it,
and no reading of tool input stops that.

**The one rule.** The whole of `tool_input`, keys and values at any depth, except
a public signature in written text (below), is turned into text,
percent-decoded once, lower-cased, and also read with `+` as a space. If that
text contains a protected string the call is blocked. The match is plain
containment.

The line is WHO put the data there, not whether the call reaches the network.
`git commit -m "fix"` passes: git attaches the identity from its own config
and the tool input never holds it. `git commit --author="Name <address>"`
typed by the agent is blocked.

Protected strings are every value of git's `user.email` and `user.name` that
git reads from the session's working directory, at any scope and not only the
one that wins, and the strings in the
`protectedIdentifiers` array of
`${CLAUDE_CONFIG_DIR:-$HOME/.claude}/personal-data-guard.json` (override the
path with `SMITH_PERSONAL_DATA_GUARD_CONFIG`). Nothing personal lives in this
repository. Each profile reads its own file, and the file is the user's to
fill in.

```json
{ "protectedIdentifiers": ["«another address»", "«name»", "«phone»"] }
```

An entry shorter than four characters, or one that is part of the home
directory path, is skipped: a surname that also appears in `/Users/«login»/`
would otherwise block nearly every call. Each string is matched whole, so
list every form you want protected; a given name alone does not match a full
name.

There is no override: no allowlist and no per-checkout opt-out marker, because
a subagent could create the marker. The refusal never prints the matched
string.

The user's public signature is not personal data. It is git's name together
with the GitHub no-reply address, `«git user.name» <«git user.email»>`, as git
has both in force in the session's working directory, with an address that ends
in `@users.noreply.github.com`. The guard leaves the whole signature out of
what it judges in the text that `Write` (`content`) or `Edit` (`new_string`)
writes, in any file and anywhere in a line. Directly after a letter or a digit
it does not count, and a longer protected string that only overlaps it still
blocks. The name alone, the address alone and everything else in the call are
judged as always, the path and the old text of an edit included. To edit the
text beside a signature, leave the signature out of `old_string`.

On a call it lets through, the guard says so when the config file exists but
cannot be used or lists something that is not a string, when git could not be
read, when entries were skipped, when no protected string is in force, and
when the guard itself failed. A missing config file, stdin that does not
parse, and a payload without `tool_input` are silent.

Not covered: anything that does not spell the string out in the tool input.
That includes an encoded or split string, a command substitution such as
`$(git config user.email)`, a program that reads the identity itself, and any
read of the identity or of the config file. To keep an agent out of the config
file, add `permissions.deny` rules for it in `settings.json`. The hooks
documentation says tool events of a subagent fire the same configured hooks
as in the main conversation (https://code.claude.com/docs/en/hooks); firing
for agents started inside a `Workflow` run is not documented there and was
not observed.

Known false positive: an edit whose own text, old or new, contains a
protected string that is not part of a public signature in the new text.

Cost: one `node` process and one `git config` read per tool call.

## skill-read-substitution-guard

**skill-read-substitution-guard** (`smith-ctx-claude/scripts/skill-read-substitution-guard.mjs`)
— PreToolUse guard (matcher `Read`) that emits an **advisory** when a
`SKILL.md` under a skills root (markers in
`smith-ctx-claude/skill-read-config.json`) is Read: to USE a skill, invoke it
via the Skill tool (which loads and runs it); Read the `SKILL.md` directly only
to quote or edit it. Advisory only.

## skill-claim-lint

**skill-claim-lint** (`smith-ctx-claude/scripts/skill-claim-lint.mjs`, over the
core `smith-skills/scripts/lib/skill-claims.mjs`; the pi adapter is
`smith-ctx-pi/scripts/skill-claim-lint.mjs`) — Stop
guard that **blocks** the end of a turn whose last message says `using @X`
for a skill of this repository that is not loaded in the session
(mentioning or reading a skill is not using it). It reads every name of a
grouped claim (`using @X, @Y`, also with a reason after each name, `using
@X (why), @Y (why)`; a name inside a reason is not a claim), a plugin skill by its whole name
(`@plugin:skill`). The refusal names only the skills of this
repository; when no unloaded claimed name is such a skill, the unloaded
names (a plugin skill, a placeholder) get an advisory instead, and `@scope/package` is not read as a claim at all, nor is a
claim inside a code span, a code block or quotation marks (double or
single, straight or curly), nor one negated by the words before it (`not
using`, `not currently using`, `no longer using`, `without using`; `not
only using` is still a claim). A skill name alone in a code span after
`using` (``using `@smith-git` ``) is still read as a claim.
"Loaded in the session" is what `scripts/lib/skills-invoked.mjs` returns:
a Skill tool call by the main thread whose result is not an error, or a
skill body the harness delivered (after a slash command or a Skill call),
anywhere in the transcript, plus the skills listed under `alwaysLoaded` in
`skill-gate.json`. When `stop_hook_active` is true the turn is already
continuing after a refusal and the hook stays silent, so it refuses a
claim once and cannot loop. A transcript it cannot read lets the turn
end; with a `skill-gate.json` it cannot read, a claim of an always-loaded
skill is refused once.

## skill-load-gate

**skill-load-gate** (`smith-ctx-claude/scripts/skill-load-gate.mjs`, the Claude
Code adapter of the core `smith-guidance/scripts/lib/skill-gate.mjs`; the pi
adapter is `smith-ctx-pi/scripts/skill-load-gate.mjs`) —
PreToolUse guard that **denies** a governed action while the skill that
governs it is not loaded in the session. The table is
`smith-guidance/skill-gate.json`: one rule per governed action, naming
its skill and how to recognise it.

- A `tool` rule is a regular expression on the tool name; with `path`, the
  tool's target file (`file_path` or `relative_path`) must match as well.
- A `command` rule matches a Bash command segment by program and
  subcommand, after `unwrappedCommandSegments` of
  `smith-git/scripts/lib/git-command-tokenizer.mjs` has split the command
  and removed wrappers such as `sh -c`, `sudo` and `env`; with `argument`,
  one token of the segment must match as well. The program is found at
  the start of a simple command, after shell keywords and command prefixes
  (`if git push`, `then git push`, `timeout 60 git push`, `rtk git push`,
  `>/dev/null git push`, `TOKEN=$(gh auth token) gh pr create`, and a
  wrapper after one of these, as in `then env X=1 git commit` or
  `{ command git push; }`),
  inside a command or process substitution (`out=$(git push)`, `<(git
  push)`), also one inside the string of `sh -c` or `eval`, and with a
  redirection attached to a word (`git push>/dev/null`).
- Governed actions: `git commit` and `git push` (`smith-git`); `git push`
  and `gh pr create` (alias `new`) once more (`smith-ship`), so a plan or
  hand-written step list that skips `/smith-ship` meets its preflight and
  review order before the push; `gh pr
  create` (alias `new`), `gh pr edit`, `gh pr review`, `gh pr comment`,
  `gh issue comment` and a `gh api` call on a comments or reviews path
  (`smith-gh-pr`); a Slack message, draft or scheduled message
  (`smith-slack`); the Jira issue create and edit tools and `gh issue
  create` (alias `new`) and `gh issue edit` (`smith-tickets`); a subagent spawn
  (`smith-subagents`); `WebFetch` and `WebSearch` (`smith-research`); a
  write to a `SKILL.md` with `Edit`, `Write` or one of Serena's
  single-file write tools, the file name matched without regard to case
  (`smith-skills`); `ExitPlanMode` (`smith-mode-plan-claude`).
- A command wrapped too deeply for the tokenizer to unwrap gets an `ask`,
  as the other Bash guards do.
- The refusal names the action and the skill and says to load it with the
  Skill tool and run the action again.

**Known limitations**: the gate reads a command with patterns, not with a
shell parser. It covers the ordinary ways of writing a governed action; a
form not listed above as recognised is not governed, and the list below
names the ones that were found. A tool call inside a subagent is let through,
because the hook input then carries `agent_id` while `transcript_path` is
the main session's, which says nothing about what the subagent loaded; the
spawn itself is governed. The transcript is written with a delay, so a
Skill call and its governed action sent in the same message can be
refused once; the action passes when sent again. A transcript or table
that cannot be read lets the action through. `gh api` on a comments or
reviews path is governed for reads too. A skill loaded before a
compaction still counts as loaded. The command is read with a stack of
contexts (parentheses, `$(…)`, `<(…)`, `>(…)`, zsh's `=(…)`, `${…}`,
backticks, double and single quotes, with backslash escapes and `$'…'`).
Bash and zsh disagree on an apostrophe in `${…}` inside double quotes
or a here-document body (bash reads it as a quote, zsh as a letter), so
the command is scanned under both readings and refused if either finds a
governed action; the text of a `${…}` is left out of the words around
it, and only its substitutions are scanned;
the body of each subshell and command substitution is scanned on its own
and is left out of the text around it, where an emptied word keeps its
place (a backtick body is unescaped first, so nested backticks are read),
and the string of `sh -c` or `eval` is scanned again whether it is in
single or double quotes, after other options, a flag cluster holding `c`
(`-lc`, `-cx`) or `--`. In a command context, the body of a here-document (a `<<`,
not a here-string `<<<`; its delimiter is the whole word without quotes
or backslashes; the body runs from the next line to the delimiter line,
and a document whose delimiter line never comes is not set aside) and a
comment (a `#` that starts a word, so not one right after an escaped
character or the end of a substitution, to the end of its line) are set aside
before the scan, so neither hides the commands after it nor is read as a
command. The shell still runs a `$(…)` or backtick substitution in the
body of a document whose delimiter has no quote or backslash, so each one
there is scanned on its own; the rest of that body stays text. Not governed: the lines between an arithmetic shift by a
variable name (`$((x<<EOF))`) and a later line equal to that name, which
are read as a here-document body, a `case` arm inside a `$(…)` that is
an argument of another command or sits in double quotes (the pattern's
`)` ends that context early, so the arm is read as an argument or as
text), a `SKILL.md`
written through Bash or Serena's `replace_in_files`, a GraphQL
mutation through `gh api graphql`, a pull request or issue created,
edited or closed through `gh api` or `gh pr close --comment`, a command
run by the Monitor tool, `gh pr merge`, a shell or `gh` alias,
a subcommand held in a variable (`git $action`), a program, a prefix
word or its value held in a variable or a `${…}` (`$x git push`,
`${SUDO:+sudo} git push`, `timeout $T git push`), a shell function, the
arm of a one-line `case`, a prefix that takes an option value (`timeout
-s KILL 60 git push`), a command a shell reads
from its input (`echo 'git push' | sh`), a prefix word the gate does not
know, and the Jira comment, transition and generic write tools. Of
those, `external-write-guard` asks before `transitionJiraIssue` and
`addCommentToJiraIssue` only; it does not match
`addOrEditJiraIssueComment` or `executeWrite`.

## gh-stack-guard

**gh-stack-guard** (`smith-ctx-claude/scripts/gh-stack-guard.mjs`, the Claude
Code adapter of the core `smith-gh-pr/scripts/lib/gh-stack.mjs`; the pi adapter
is `smith-ctx-pi/scripts/gh-stack-guard.mjs`)
— PreToolUse guard (matcher `Bash`) that fires only while the native `gh
stack` extension (markers in `smith-gh-pr/gh-stack-config.json`) is
installed (`gh extension list`). Two tiers:

- **Asks** (`permissionDecision: ask`) on a hand-rolled stacked-PR rebase:
  `git rebase --onto` in any segment (including `git checkout --detach <sha>
  && git rebase -q --onto ...`), a `git push --force-with-lease=<branch>:<sha>
  ... <sha>:refs/heads/<branch>` raw-SHA refspec push, or any token naming a
  `.git/gh-stack` / `.git/worktrees/<name>/gh-stack` tracking file. The reason
  text carries the recovery: `gh stack checkout <stack#|PR#>` when `gh stack
  view` says "not part of a stack", then `gh stack sync`, `gh stack rebase
  --continue` / `--abort` for conflicts. Escalated from advisory after the
  2026-09-11 incident, where the advisory-tier text was known to the model
  and the cascade was hand-rolled anyway (twelve rebases, a false conflict
  from a stale tracking-file trunk head, and a `[cyber]` model fallback).
- **Advisory** on `gh pr create` with a non-default `--base`: prefer `gh stack
  submit` / `gh stack link`.

A plain `git push --force-with-lease origin <branch>` (branch name, no SHA) and
every `gh stack` subcommand stay silent.

## rtk-find-symlink-guard

**rtk-find-symlink-guard** (`smith-ctx-claude/scripts/rtk-find-symlink-guard.mjs`,
using shared helpers from `smith-git/scripts/lib/git-command-tokenizer.mjs`)
— PreToolUse guard (matcher `Bash`) that emits an **advisory** when a command
invokes `find ... -L ...` or `rtk find ... -L ...`. Verified directly
against rtk 0.45.0 (before the upstream fix): `rtk find` doesn't recognize `-L`, prints
`rtk find: unknown flag '-L', ignored` to stderr, and exits 0 — but when
`-L` precedes the search path (the idiomatic order, e.g. `-L . -type f`)
it also drops that path and silently scans the current directory instead,
so the result set isn't just missing a symlinked subtree, it can come from
the wrong location entirely. Fixed upstream in rtk 0.46.0 by
https://github.com/rtk-ai/rtk/pull/3603 (commit d3f31dd, merged 2026-08-26),
which forwards `-H`/`-L`/`-P` to native find (`src/cmds/system/find_cmd.rs:90`
at v0.49.0); verified 2026-09-24 that v0.49.0 returns the symlinked file.
The guard therefore reads `rtk --version` and stays silent at 0.46.0 or
later, advising only on older or unparseable versions. Same bug class as
github.com/rtk-ai/rtk#2821 (closed 2026-09-19 as fixed in v0.46.0) —
an unrecognized flag is warned on stderr, but the broader/wrong query
still runs at exit 0; that report's own repro used `-newermt`, not `-L`,
but it's the identical code path, and the `-L` case itself is covered by
pull request 3603 above. Points to `test -f`
for a plain existence check or `rtk proxy find ... -L ...` (per `RTK.md`,
`rtk proxy <cmd>` executes the raw command "without filtering," i.e. real
GNU/BSD find semantics, not rtk's own filtering) for unfiltered
native-find output — `rtk proxy find` itself is correctly never flagged,
since it already is the documented workaround. A `-L` that is itself the
*value* of a preceding value-taking find predicate (`-name`, `-newer`,
`-perm`, etc. — see `VALUE_TAKING_FIND_PREDICATES` in the script) is
correctly NOT flagged — e.g. `find . -name "-L"` (searching for a file
literally named `-L`) or `find . -newer -L` (comparing against a file
named `L`) stay silent. Only fires when `rtk --help` lists a `gain`
subcommand — `RTK.md` names `rtk gain` itself as the collision check
("If `rtk gain` fails, you may have reachingforthejack/rtk (Rust Type
Kit) installed instead"), but actually RUNNING `rtk gain` as a presence
probe has a real side effect: verified directly (`rtk gain` three times
in a row) that it increments its own reported `Total commands` count on
every invocation, so a probe run silently pollutes the user's own
token-savings history. `--help` listing the documented `gain` subcommand
is the same identity signal without that side effect (verified
side-effect-free the same way) and without the `--version` output-shape
ambiguity a same-shaped clap-based collision tool could also satisfy. A bare
`find -L` is otherwise perfectly safe (real find). A bare `-L` occurring
after `-exec`/`-execdir`/`-ok`/`-okdir` is not treated as the outer find's
own flag, since it usually belongs to the wrapped sub-command — but that
sub-command's own argument list (up to its `;`/`+` terminator) IS checked
for being itself a `find`/`rtk find` invocation with its own `-L`, so
`find . -exec rtk find -L {} \;` is still flagged (the sub-command's `-L`
belongs to the nested `rtk find`, not the outer one, and the advisory's
`'... ... -L'` wording names whichever invocation the `-L` actually sits
on — the nested `rtk find`, not the outer bare `find`, which has no `-L`
and would otherwise be blamed incorrectly). When a sub-command turns out
NOT to be risky, the scan resumes past its terminator rather than
abandoning the rest of the outer tokens, so a command with more than one
`-exec`/`-execdir`/`-ok`/`-okdir` block still has every block checked —
`find . -type f -exec true {} + -exec rtk find {} -L +` is flagged from
the second block even though the first is benign. This is also true for
a wrapped form like `find . -exec sudo rtk find -L {} +`, since the
sub-command's own tokens are re-run through `unwrappedCommandSegments`
(the same sudo/env/nohup/command unwrapping top-level segments get)
rather than checked as raw tokens. Re-joining already-dequoted tokens
with a plain space to do that re-run loses the original quote
boundaries, so a quoted sub-command argument that happens to contain the
literal substring `-L` as its own space-separated word (e.g. `-exec find
-iname "report -L final.txt" {} \;`) can misfire as a false positive —
accepted as a narrow, low-stakes trade-off of reusing the shared
tokenizer rather than hand-rolling a second one, not attempted here. The
sub-command's token span also ends at the first bare `;`/`+` token even
when that token is itself one of the sub-command's own arguments rather
than the real `-exec` terminator, which can under-warn if a genuinely
risky nested invocation's `-L` sits after it — same narrow-edge-case
trade-off, not attempted here. A `-L` placed on the OUTER find after a
benign (non-risky) sub-command's terminator IS still caught, since the
scan resumes from there rather than stopping at the first
`-exec`/`-execdir`/`-ok`/`-okdir` block — verified: `find . -exec
someprog {} + -L` is flagged.
**Known limitation**: an explicit `rtk find -L` nested inside `xargs` (e.g.
`xargs -I{} rtk find -L {} -type f`) or the shared tokenizer's own
documented command-substitution limitation (see `external-write-guard`
above) is not unwrapped, so it stays silent — the shared tokenizer has no
xargs-unwrapping at all, and this would be a shared-lib enhancement
benefiting every guard, not something to add ad hoc here. A deliberately
obfuscated command name (`f\ind -L .`, which bash still resolves to and
runs as `find`) also bypasses the cheap `FIND_HINT` pre-filter — this
guard detects ordinary usage, not adversarial evasion, matching every
other advisory-only guard in this file that inherits the shared
tokenizer's own disclosed limitations rather than hardening against
deliberate obfuscation; not attempted here. This does NOT
extend to `gfind` (Homebrew findutils' binary name): verified directly via
`rtk hook claude` that rtk's own transparent-rewrite hook rewrites bare
`find` but leaves `gfind` untouched, so `gfind -L` runs real GNU find
unaffected by rtk's `-L` handling — deliberately not flagged, and flagging
it would be a false positive, not a fix. `-L` is one instance of a broader
class rtk-ai/rtk#2821 documents (any unrecognized find flag gets the same
warn-then-run-a-different-query treatment, e.g. `-newermt`) — this guard
intentionally targets `-L` only; generalizing to arbitrary unrecognized
flags is a natural follow-up, not attempted here. Advisory only, never
blocks.

## coderabbit-status-check

**coderabbit-status-check** (`smith-ctx-claude/scripts/coderabbit-status-check.mjs`,
the Claude Code adapter of the core `smith-gh-pr/scripts/lib/coderabbit-status.mjs`; the pi
adapter is `smith-ctx-pi/scripts/coderabbit-status-check.mjs`)
— PostToolUse guard (matcher `Bash`) that emits an **advisory** after a
`coderabbit review --agent` or `cr review --agent` runs, reminding the session
to validate the output before treating it as a valid review. The advisory
names the required checks: `"status":"review_completed"` must be present AND
`reviewedFiles` must be a non-empty array. A rate-limit refusal
(`"errorType":"rate_limit"`) exits 0 and prints `"findings":0`, which reads
exactly like a clean pass but is NOT a review — likewise
`"status":"review_skipped"` with `"findings":0`. Fires only on `--agent`
invocations (the structured-output form agent workflows use); non-agent
`coderabbit review` stays silent because its human-readable output is not
mistakable the same way. Does NOT fire for `--help`/`-h`/`--version`/`-V`.
Advisory only, never blocks (a PostToolUse hook cannot block a command that
already ran). Owner rule: `@smith-gh-pr` "CodeRabbit fails OPEN".

## exit-plan-mode-guard

**exit-plan-mode-guard** (`smith-ctx-claude/scripts/exit-plan-mode-guard.mjs`,
using shared helpers from `smith-git/scripts/lib/transcript-turns.mjs`)
— PreToolUse guard (matcher `ExitPlanMode`) enforcing
`smith-mode-plan-claude/SKILL.md` §Explain Before ExitPlanMode: the plan
explanation must be sent as its own turn (plain text, no tool call)
before `ExitPlanMode` is called in a later, separate turn — never bundled
into the same message, where the approval modal hides it. An earlier
version of this guard also tried to read `last_assistant_message` to
specifically detect that bundling, but per the official hooks docs
(code.claude.com/docs/en/hooks) that field is populated only on
`Stop`/`SubagentStop`, never `PreToolUse`, so that branch was silently
dead code and has been removed.

Claude Code writes one JSONL line per content block, not one line per
logical turn — verified against live transcripts (18 sessions, 6,323
assistant lines): text and `tool_use` never share a content array, only a
`message.id`. A naive per-line scan for "an assistant message with both a
substantial text block and a `tool_use` block" therefore never matches
anything real (confirmed: 0 of 1,427 real mixed-content turns bundled
both in one array), silently defeating the guard's whole purpose — this
was caught and fixed before merge. `readTranscriptTurns` in the shared
lib groups consecutive same-`message.id` lines into one logical turn
first; only that grouped turn is checked for a `tool_use` block or
summed for text length. Blocks unless scanning `transcript_path` finds a
turn, since the last qualifying reset point, that is text-only (no
`tool_use` block anywhere in the group) with at least 80 characters of
combined text — text bundled into a turn that also contains a `tool_use`
block (`ExitPlanMode` or otherwise) never qualifies, matching the actual
transcript shape rather than an array that never occurs.

The window resets to "not found" on: a genuine new top-level user
message (real human input, not an `isMeta` system-reminder injection,
not a `tool_result` continuation, via the shared `isGenuineNewUserTurn`
helper); or a prior `ExitPlanMode`
tool-call attempt, so a rejected attempt always requires fresh
elaboration before the retry rather than carrying the original stale
elaboration through. The docs warn `transcript_path` "may not yet
include the current turn's most recent messages when a hook fires," so
the reset from an `ExitPlanMode` tool-call turn must never be applied to
the current invocation's own call, which may or may not already be in the
file. The `PreToolUse` payload carries `tool_use_id`, and it is the same
identifier as the `id` on the matching `tool_use` block in the transcript
(verified 2026-09-04 by capturing a real payload and matching it against
the transcript line it came from), so the guard identifies its own call
exactly rather than inferring it from position: an `ExitPlanMode` turn
resets the window when its id differs from `tool_use_id`, and is skipped
when it matches. A retry therefore still sees the earlier attempt's reset
even when the retry's own line has not been flushed yet. One case
overrides the identity check: a turn that bundles at least 80 characters
of its own text directly into the `ExitPlanMode` call resets immediately
whether or not it is the current call, because that is the
same-message-bundling threat and it is visible in the turn's own content
regardless of flush timing. When `tool_use_id` is absent from the payload,
the guard falls back to the older behaviour of deferring the reset to the
next transcript event, so a clean call still cannot self-block. All of
these cases are covered by dedicated tests. Sidechain (subagent) transcript events are skipped
entirely — a subagent's own text-only response can never satisfy the
main thread's elaboration requirement. Fails open on a missing/unreadable
transcript, distinguishing (stderr-only, never blocking either way) an
expected missing-file case from an unexpected internal error, so a future
logic bug is less likely to masquerade as intended fail-open silence.
Hook input that is unreadable or not a JSON object ends the hook with
status 1, a non-blocking error, as it does for every guard that reads its
input through `readHookInput`
(`docs/smith-git/scripts/lib/hook-utils.mjs/spec.md`).

**Approval detection by model classification** (added 2026-09-04):
The reported failure mode is a plan the user approves in chat rather than
through the `ExitPlanMode` dialog: the transcript then reads elaboration →
`ExitPlanMode` attempt → user "approve", and because the attempt itself
resets the window, every retry blocks no matter what the user types. The
guard therefore short-circuits: when the elaboration scan already passes it
allows the call and spends nothing, and only on the path where it would
otherwise block does it ask a model whether the last genuine user message
approves the plan. Classification runs as `claude -p --model haiku` over
that one message, with `--setting-sources ''`, `--strict-mcp-config`, an
empty MCP config, `--tools ''`, a replacement `--system-prompt`, and
`os.tmpdir()` as the working directory, so the child loads no user
settings, no hooks, no MCP servers, no tools and no project memory; the
child also carries `SMITH_APPROVAL_CLASSIFIER=1`, on which the guard
returns immediately, as a second barrier against re-entry. Verified
2026-09-04: a child launched with `--setting-sources user` does fire
user `UserPromptSubmit` hooks and one launched with `--setting-sources ''`
does not; the lean invocation costs 3.0-3.3 seconds, paid only on the
would-block path.

`SMITH_APPROVAL_CLASSIFIER_BIN`, `SMITH_APPROVAL_CLASSIFIER_MODEL` and
`SMITH_APPROVAL_CLASSIFIER_TIMEOUT_MS` override the binary, the model and
the 30-second timeout; the tests use the binary override to substitute
fixed-verdict stubs. A classifier that errors, times out, exits non-zero or
answers anything other than `approval` or `elaboration` falls back to the
elaboration requirement with a stderr note, never a silent allow; the note
for a failed child carries the start of its stderr, so an older CLI that
rejects `--tools` names the flag. A plain `elaboration` answer blocks
without a note. An unreachable model therefore costs one extra
elaboration turn rather than disabling the guard. A user
turn whose text is a local-command echo (`<local-command-stdout>`,
`<command-name>`) is not treated as the last user message.

`--tools ''` is what makes terse approvals pass. Without it the child
carries Claude Code's default tool set, and on Haiku 5.5 (what `haiku`
resolves to on the Anthropic API) the zero-shot classifier rejected short
go-aheads: measured 2026-10-16, "go" and "ok" 0/5, "approve the plan" 3/5,
and 100/150 on fifteen held-out replies such as "sure" and "looks right".
Removing the tools alone took the same zero-shot prompt to 328/330 over
tuning and held-out replies; `--effort low` alone (65/75 held-out) and
`--no-session-persistence` alone (67/75) did not help, and prompt rewording
on its own plateaued near 91% held-out. The system prompt also states that
a short go-ahead in any language is an approval and carries few-shot
examples ("go", "ok", "yes", "lgtm", "好", "可以" as approval; a
conditional go-ahead and a question as elaboration); with the examples and
`--tools ''` together it measured 330/330 with no false approval. Haiku
4.5, which `haiku` resolves to on Bedrock and which a profile can pin with
`ANTHROPIC_DEFAULT_HAIKU_MODEL`, measured 165/165 with and without the
flag. The mechanism is not established; a likely reading is that with
tools present an imperative reply reads as a task for the classifier.

The stubbed tests cannot see the model, so
`evals/smith-ctx-claude/scripts/exit-plan-mode-guard.mjs/exit-plan-mode-guard.classifier-eval.sh`
runs the real guard end to end against the real classifier, five runs per
case
(`SMITH_LIVE_CLASSIFIER_EVAL_RUNS`), and fails if any run misclassifies or
the classifier is unavailable. Six of its twelve approval cases are the
prompt's own examples and two of its six elaboration cases paraphrase
the prompt's elaboration examples, so only the remaining ten cases are
unseen phrasings. It needs the `claude` CLI and network, so it is
skipped unless `SMITH_LIVE_CLASSIFIER_EVAL=1` and is not part of
`tools/test/run.sh`.

An earlier attempt at this (pull request #250, superseded) classified every
incoming message from a `UserPromptSubmit` hook using a keyword regex and a
20-character length cap, and passed the verdict through a state file. That
is heuristic detection, which the design discussion had explicitly rejected;
it also could not fix the reported case, because the state file only decided
whether a user turn resets the window and the `ExitPlanMode` attempt had
already reset it.

**Known limitations**: the 80-character
floor and whole-window scan are a structural proxy for "was this
explained," not a semantic one — a long but low-content message (e.g. a
wall of pasted code) satisfies it, the threshold itself is untuned, and
the scan does not check that the elaboration is topically about the plan
actually being submitted (any qualifying prior turn's text since the
last reset point counts).
`readTranscriptTurns`/`readTranscriptEvents` scan the transcript from the
start on every `ExitPlanMode` call rather than backward from EOF —
accepted as a low-priority inefficiency given how rarely `ExitPlanMode`
fires per session, not attempted here.

## stack-merge-guard

**stack-merge-guard** (`smith-ctx-claude/scripts/stack-merge-guard.mjs`, the
Claude Code adapter of the core `smith-gh-pr/scripts/lib/stack-merge.mjs`; the
pi adapter is `smith-ctx-pi/scripts/stack-merge-guard.mjs`)
— PreToolUse guard (matcher `Bash`) that asks for confirmation on `gh pr merge
--delete-branch` (or `-d`, including clustered short forms like `-sd`, and a
boolean short flag clustered BEFORE a value-taking one like `-dt subject` —
`gh`'s own short-flag clustering consumes everything after the first
value-taking character as that flag's value, so `-d` is only a real,
independent flag when it appears at or before that point; verified against
the installed `gh` CLI, e.g. `-dt "text" <pr>` parses past flags. A cluster
with `d` AFTER a value-taking char, like `-td`, is correctly NOT detected —
the `d` there is consumed as `-t`'s value, not a separate flag) when
another open PR has the branch being deleted as its base — deleting it leaves
that child PR pointing at a deleted branch. Real incident this closes:
`#86`->`#87` (2026-06-15). Resolves the PR's head branch via
`gh pr view --json headRefName` (falling back to the current branch when no
positional target is given) and searches for open children via `gh pr list
--base <headRefName> --state open`. Falls back to `ask` (never silently
allows) when either `gh` call errors or times out, or when a shell-wrapped command
nests deeper than the shared tokenizer's unwrap limit, OR when an unexpected
internal error occurs anywhere in the check itself — an unverified merge
could just as easily be the dangerous case as the safe one, and an
uncaught exception exits non-zero-but-not-2, which this repo's hooks treat
as "does not block" rather than "ask," so leaving any part of the check
outside a catch would silently defeat the guard on a future regression. A
`-R`/`--repo` flag is recognized whether it appears BEFORE the `pr merge`
subcommand (a global `gh` flag, e.g. `gh -R owner/repo pr merge ...` — the
subcommand position itself is resolved by walking past recognized global
flags rather than a naive first-match search, so a value that happens to
read `pr`, e.g. `-R pr/pr`, can't be mistaken for the subcommand either) or
AFTER it (a per-command flag, which takes precedence over a global one if
both are present), and forwarded to the hook's own `gh pr view`/`gh pr list`
verification calls either way, so cross-repo merges are checked against the
actual target repo rather than the hook's own `cwd`. An explicit
`--delete-branch=false`/`=0`/`=f`/`=F`/`=False`/`=FALSE` is recognized as
the flag NOT being set, matching every spelling Go's `strconv.ParseBool`
(which `gh`'s flag parser uses) accepts as false, verified against the
installed `gh` CLI — so it does not trigger a spurious `ask` — and any
`--delete-branch=<value>` token (any value, not just a negation) is removed
from consideration before merge-target detection runs, so its split-off
value can never be misread as the PR number/branch (e.g. `gh pr merge
--delete-branch=true` with no other positional argument correctly falls
back to the current branch's PR, not a literal `"true"` target). When
`--delete-branch` appears more than once in any mix of forms (bare,
`=value`, or clustered), the LAST occurrence decides the final state — a
left-to-right scan, matching `gh`'s/pflag's own repeated-flag semantics —
rather than always trusting whichever attached `=value` occurrence happens
to appear first, verified against the installed `gh` CLI (a later flag
overriding an earlier one is standard pflag/cobra behavior for a repeated
flag). Suggests
retargeting the child PR (`gh pr edit <number> --base <new-base>`) or using
`gh stack` before merging. Value-taking short flags (`-A`/`-b`/`-F`/`-t`/`-R`)
are recognized in space-separated, `--long=value`, attached short
(`-Atext`), AND clustered form (e.g. `gh pr merge -dR owner/repo` splits
into `-d` and `-R owner/repo`, so the repo is still correctly forwarded and
`owner/repo` is never misread as the PR target — clustering is split at
whichever character is the first value-taking one, matching the same
left-to-right scan the delete-branch detector itself uses), verified against
the installed `gh` CLI. Every `gh pr merge`/`gh pr view`/`gh pr list` call
in the same hook invocation shares the PreToolUse 5-second subprocess
timeout with no retry. Inherits the shared tokenizer's command-substitution
limitation documented under `external-write-guard` above (`` gh $(echo pr)
merge ``) — permanent, not tracked-fixable.

## amend-shared-commit-guard

**amend-shared-commit-guard** (`smith-ctx-claude/scripts/amend-shared-commit-guard.mjs`,
the Claude Code adapter of the core `smith-git/scripts/lib/amend-shared.mjs`;
the pi adapter is `smith-ctx-pi/scripts/amend-shared-commit-guard.mjs`)
— PreToolUse guard (matcher `Bash`) that asks for confirmation on `git commit
--amend` when HEAD is also the tip of another local branch (`git branch
--points-at HEAD`) — meaning the current branch has no commit of its own yet,
so the commit being amended most likely belongs to a parent/base branch, not
this one. This is the general, git-native form of a stacked-branch near-miss: a
fresh child branch created off a parent's tip shares that tip until its first
commit, so an early `--amend` silently rewrites the parent's history instead
of creating the child's own commit. The same check also catches amending the
very first commit on a fresh branch off the default branch, since HEAD then
equals the default branch's tip too. A later `--no-amend` correctly
overrides an earlier `--amend` (and vice versa) — git respects last-flag-wins
for this pair, verified empirically (`git commit --amend --no-amend
--allow-empty` creates a new commit, not an amend). Both flags are matched
by any git-accepted unambiguous abbreviation (`--am`/`--amen`/`--amend`,
`--no-am`/`--no-ame`/.../`--no-amend`), not just the full spelling — `--a`
alone is genuinely ambiguous in git itself (errors with "could be
--allow-empty or --allow-empty-message") and is correctly NOT treated as
`--amend`; verified against the installed git CLI via `--dry-run`'s
amend-specific restore hint. Detection scans forward, skipping the value of
`git commit`'s own value-taking flags (`-m`/`-F`/`-C`/`-c`/`-A`/`--date`/
`-t`/`--fixup`/`--squash`) — so a commit message that literally contains the
text `--no-amend` is never misread as negating a real `--amend` elsewhere in
the same command (verified: `git commit --amend -m "--no-amend"` still asks
correctly), and the mirror case (a message reading `--amend` with no real
amend flag present) correctly stays silent rather than firing a spurious
ask. Falls back to `ask` (never silently allows)
on an unverifiable `git rev-parse`/`git branch --points-at` call, an
over-deep shell-wrapped command, or an unexpected internal error anywhere
in the check itself, same rationale as `stack-merge-guard`.
Skips detached `HEAD` (`git rev-parse --abbrev-ref HEAD` returns the literal
string `HEAD`) since there is no branch to protect. **Known limitation**: a
`git -C <other-repo> commit --amend` is evaluated against the hook's own
`cwd`, not the command's `-C` target, matching `branch-rename-open-pr`'s
existing precedent — not attempted here. Inherits the shared tokenizer's
command-substitution limitation documented under `external-write-guard`
above (`` X=$(git commit --amend) ``) — permanent, not tracked-fixable.

## erase-guard

**erase-guard** (`smith-ctx-claude/scripts/erase-guard.mjs`, the Claude
Code adapter of the harness-neutral core
`smith-removal/scripts/lib/erasing-commands.mjs`, which reads the command
through `smith-git/scripts/lib/shell-scan.mjs`; the pi adapter is
`smith-ctx-pi/scripts/erase-guard.mjs`) — PreToolUse
guard (matcher `Bash`) that enforces `smith-removal/SKILL.md` on the
agent's own commands. It denies, with a reason that names a move into a
`mktemp -d` folder or `/usr/bin/trash`:

- `rm`, `unlink` and `shred` as the command word, in any path form
  (`/bin/rm`, `"rm"`, `\rm`), after a command prefix (`sudo`, `env`,
  `xargs`, `command`, `nohup`, `time`, `timeout`, `exec`, `rtk proxy`) and
  its option values (`xargs -I {}`, `timeout -s KILL 5`, `env -u NAME`), in a
  chain, pipeline, subshell, brace group, loop or `if` branch, inside a
  command substitution or backticks, and inside `sh -c`, `bash -c` or
  `eval` strings;
- `find` with `-delete`, or with `-exec`, `-execdir`, `-ok` or `-okdir`
  running one of those programs, also after a command prefix
  (`-exec sudo rm`);
- `git clean` with `-f`, `--force`, `-i` or `--interactive`, and `git rm`
  with `-f` or `--force`, unless `-n` or `--dry-run` is given; a long
  option also counts in any abbreviation git accepts (`--forc`, `--dry`).
  The dry-run flag counts only when every other option is a known flag
  that takes no value, since a value-taking or negating option can
  swallow or undo it (`git clean -en -f` and
  `git clean --exclude -n -f` delete); such a dry run is denied too;
- `git reset --hard`; `git checkout` with a path after `--`, with `.` or
  with `-f` or `--force`, and `git checkout HEAD «path»` with or without
  `--`; `git restore`, unless it is given `--staged` (`-S`) without
  `--worktree` (`-W`), which only unstages; `git stash drop` and
  `git stash clear`; `truncate`.
  A branch switch, `git checkout HEAD` alone, a soft or mixed reset,
  `git restore --staged` and the other `git stash`
  subcommands stay allowed, and an option that takes a value before the
  subcommand (`git -C «dir» reset --hard`) does not hide the form. The
  reason for these git forms says to commit or stash first and to apply a
  stash entry, not to move a path;
- `claude rm` with `--discard-unpushed` or `--force-remove-worktree`;
- a command wrapped too deeply to scan whose text names one of those words.

It matches the command word, so the forms the owner ruled rebuildable stay
allowed: `rmdir` (an empty folder), `docker rm`, `docker run --rm`, `git rm`
without `-f` (git refuses to remove a file that differs from the committed
one), `git rm --cached` even with `-f` (it only unstages) when every other
option is a known flag that takes no value, `claude rm`
without its discarding flags, and words such as `rm` that
appear only as an argument, in a quoted string, a comment or a
here-document body. smith's own cleanup steps (`git branch -D` after a
squash merge, `git worktree remove`, `gh pr merge --delete-branch`,
`git push origin --delete`) are not erasing commands to this hook. It
denies rather than asks, because an approval prompt mid-build blocks
parallel sessions (`smith-sdlc/SKILL.md` Stage 3). Every other input
passes silently. An internal error also passes, as with the other guards,
but the hook says on standard error that the command was not checked.

**Known limitations**: a command cannot show whether what it erases exists
elsewhere, so the hook judges the command's name, not the file. It cannot
see a command whose name is in a variable (`$RM notes.txt`), a script it
runs (`sh cleanup.sh`, `sh <<EOF` with `rm` in the body, `echo "rm x" | sh`),
a command another program runs (`ssh host rm x`, `watch rm x`,
`fd -x rm`, `parallel rm ::: a b`, `gfind . -delete`, `doas rm x`,
`busybox rm x`, `stdbuf -o0 rm x`), an erasing
call inside another interpreter (`node -e`, `python -c`), or `git clean`
without `-f` under `git -c clean.requireForce=false` or the matching
`GIT_CONFIG_*` variables, or a git alias (`git -c alias.x="clean -fdx" x`).
Its note on an internal error goes to standard error only, with exit
code 0 and no decision, so the command runs as if this hook were not
registered. It allows a redirect that empties a file (`: > notes.txt`) and a
`mv` across file systems, which copies and then erases the source. It
over-denies a
`find` whose arguments hold the word `-delete` anywhere, such as
`find . -name -delete`. A `command -v rm` or `command -V rm` that starts a
simple command or a subshell, alone or after `&&`, `||`, `;` or `|`, is
denied, because the shared tokenizer
(`smith-git/scripts/lib/git-command-tokenizer.mjs`) unwraps the `command`
builtin before the hook sees it; the same lookup after `if`, `then`, `do`,
`while`, `!` or `{` is allowed, and the denial names `type «name»` or
`which «name»` for a lookup. Tracked code is
guarded separately by `smith-ctx-claude/scripts/tests/erasing-calls.test.sh`,
which fails on any erasing call in a tracked script that
`smith-ctx-claude/scripts/tests/erasing-calls.allowlist` does not cover,
including a tracked `git restore` or `git checkout HEAD «path»` call. Each
allowlist entry marks its line `mention` (text, not a call) or
`rebuildable` (undoable under the rule of `smith-removal/SKILL.md`) and
says why.
Test: `tests/smith-ctx-claude/scripts/erase-guard.sh`, with every
denied and allowed form in `tests/fixtures/erase-guard/commands.tsv`.

## heredoc-guard

**heredoc-guard** (`smith-ctx-claude/scripts/heredoc-guard.mjs`, the Claude
Code adapter of the harness-neutral core
`smith-git/scripts/lib/incomplete-heredocs.mjs`, which reads the command
through `smith-git/scripts/lib/shell-scan.mjs`; the pi adapter is
`smith-ctx-pi/scripts/heredoc-guard.mjs`) — PreToolUse guard (matcher
`Bash`). It denies a heredoc whose body holds no text (nothing, or blank
lines) or whose terminator line never appears, with a reason that names the
delimiter and the fix: write the body, or write the file with the file tool.
It denies nothing else: a complete heredoc, a here-string `<<<`, a `<<` in
quotes or a comment, and a shift in arithmetic (`$((1<<2))`) pass. A hook
failure is written to standard error and denies nothing.

**Why a complete heredoc is allowed.** The Bash tool runs each command in a
separate process (https://code.claude.com/docs/en/tools-reference, "The Bash
tool runs each command in a separate process", fetched 2026-12-18); that
page does not say how the command reaches the shell. The check that a
complete heredoc runs: in an empty `mktemp -d` folder, `claude -p
--setting-sources project --model haiku --allowedTools Bash`, with a prompt
that asks to run `cat <<'X'`, `heredoc-ok` and `X` (on three lines) once. It
printed `heredoc-ok` and exited 0, with Claude Code 2.1.347 on 2026-12-18. An
empty heredoc succeeds the same way and writes nothing, which is what the hook
denies. An unterminated one is not a hang when the command is one argument
and stdin is closed: bash warns that the here-document is delimited by end of
file and takes the rest of the command as its body
(`tests/smith-git/scripts/lib/incomplete-heredocs.sh`, "§shell").

Test: `tests/smith-ctx-claude/scripts/heredoc-guard.sh`, with every case in
`tools/test/fixtures/smith-git/scripts/lib/incomplete-heredocs/commands.tsv`.

## attribution-model-stamp

**attribution-model-stamp** (`smith-ctx-claude/scripts/attribution-model-stamp.sh`)
— PreToolUse hook (matcher `Bash`) for the deterministic `Assisted-by:`
attribution mechanism. It is target-agnostic and **never inspects or rewrites the
tool's arguments**: on each Bash call it reads the newest assistant
`.message.model` from the session transcript and, when the id matches
`ATTRIBUTION_MODEL_ID_FORMAT`, refreshes a session-keyed model file
(`${CLAUDE_CONFIG_DIR:-$HOME/.claude}/plans/.assisted-model-<session_id>`), so the
Claude model source (`smith-ctx-claude/scripts/attribution-model-source.sh`) has a
fresh, correct model id. A malformed id
leaves the previous file in place, so bad state is never written. The key is the
hook's `session_id`, which a Bash command sees as `CLAUDE_CODE_SESSION_ID`: "For
Bash, PowerShell, and hooks this matches the `session_id` field in the hook JSON
input and is updated on `/clear`" (https://code.claude.com/docs/en/env-vars;
added in Claude Code 2.1.132). It picks up a mid-session `/model` switch from the next turn's Bash calls
onward (the model id has no environment variable — `ANTHROPIC_MODEL` goes stale on
switch; the switching turn's own commit can still read the prior model, since the
new model's assistant line may not be flushed yet) and always exits 0 (fail-open);
it emits no permission decision and never blocks a Bash call. Needs `jq`.

`smith-style/scripts/attribution.sh` (the single source of truth, `@smith-style`
"Assisted-by attribution") asks each model source listed in
`smith-style/scripts/attribution-model-sources.txt`; the Claude source reads that
file and answers `Claude:<model>`; the pi source `smith-ctx-pi/scripts/attribution-model-source.sh`
reads `PI_MODEL` and answers `Pi:<model>`. The script prints `Assisted-by: Claude:<model>`
(or `Claude:<model>` with the `value` argument), or exits non-zero printing
nothing if no source knows the model — so a trailer is never guessed. Every target **pulls** it, so the line is never hand-typed:
- git commit, gh PR body, review or comment → write the body to a draft file with
  Write, append the trailer in a separate Bash call with
  `…/attribution.sh >> «file»`, show the file, then `git commit -F «file»` or
  `gh … --body-file «file»`, run as a command of its own, so the approved text
  is the text that ships. The draft path is absolute: an unquoted `~` is shell
  expansion and is blocked. A `$(…)` substitution cannot be used: the guards
  below block any message built by shell expansion, and inside a worktree
  Claude Code's isolation check refuses such a git or gh command first
  (https://code.claude.com/docs/en/worktrees, "Command shape"). Do not use the
  `trailer.assisted-by.cmd` config form: it appends a dangling empty
  `Assisted-by:` when the model is unknown.
- `gh pr-review` inline comments, thread replies and review submissions → the
  extension has no `--body-file`, so run `attribution.sh` in a Bash call first
  and end a single-quoted `--body '…'` with the line it printed, unchanged. The
  line is then typed into the command, but the guard compares it with the
  script's output character by character, so a drifted line is still blocked.
- Slack drafts → the `message` field is not a shell, so the composer runs
  `attribution.sh` and pastes its output as the last line. Jira, Confluence and
  Notion writes follow the same recipe but are not checked.

**The trailer is enforced, not just documented above.** One Claude Code
adapter, `smith-ctx-claude/scripts/attribution-guard.mjs` (run by
`attribution-guard.sh`; the pi adapter is `smith-ctx-pi/scripts/attribution-guard.mjs`,
over the same core `smith-style/scripts/lib/attribution-check.mjs`), applies the one rule in
`smith-style/scripts/lib/attribution.mjs` before the call. It first recognises
a covered write from the registry `smith-style/scripts/attribution-signatures.json`
(data, read by `smith-style/scripts/lib/attribution-signatures.mjs`): a git
`commit`, `merge`, `pull`, `revert` or `commit-tree`; a `gh pr
create|new|comment|merge|revert`, a `gh pr edit` or `gh pr review` that may
carry a body, a `gh pr|issue close|reopen` with a comment, a `gh issue
comment`, a `gh pr-review` write (`review --add-comment`, `review --submit`,
`comments reply`), a `gh api` write of pull request or comment text other than
a delete; and the Slack `slack_send_message_draft` tool. Anything else passes.
A covered write is allowed only when it matches one of the registry's
signatures exactly (its words, then only the flags, value flags and number of
positional arguments the signature declares, one flag of each required group, and
the payload flag exactly once) and the text read from the declared payload
passes the rule. A covered write that matches no signature is blocked with the
recipe: `-m`, the editor, a short flag cluster, `--fill`, a literal `--body`
where `--body-file` exists, a git global option other than `-C` and
`--no-pager`, a merge,
pull or revert with a message git generates, and every `gh api` text write.
A payload file must be named by an absolute path, not built by shell
expansion, be a regular file rather than a symlink, and be read by a command
that runs no other step, not even inside `sh -c`, `eval` or a subshell, and
expands nothing (a `$(…)` in another argument could rewrite the file before
git or gh reads it). A literal payload (`gh pr-review --body`, a close or
reopen `--comment`) in a command that expands anything, `$'…'` quoting
included, is blocked. Signatures without a
payload pass without a check: reused messages (`git commit --amend
--no-edit`, `-C`, `--fixup`, `--squash`), `git merge --ff-only`, `git pull
--ff-only|--rebase`, `git revert --no-commit`, `gh pr merge` without a body,
`gh pr review --approve` without a body, and `gh pr-review review --submit`
without a body. The adapter finds git and gh through `smith-git/scripts/lib/shell-scan.mjs`, the
scanner `skill-load-gate` also uses: inside `sh -c`, after `env`, `sudo`,
`timeout` or similar, and inside a command or process substitution. The
fence rule approximates CommonMark (https://spec.commonmark.org/0.31.2/): a
fence closes only on the same character at least as long, and an unclosed fence
hides nothing; unlike CommonMark, an opener indented by four or more spaces or
a backtick opener whose info string holds a backtick still opens a fence.

The rule asserts only that the script's line did not reach the text: no line
starts with `Assisted-by:` outside fenced code blocks, or a line that looks like
one (leading spaces, any dash between the two words, a full-width colon or
zero-width characters allowed) differs from what `attribution.sh` prints,
optionally followed by ` [«tool»]` entries. The expected line comes from
running `attribution.sh` itself with the hook's `session_id`, so the guard and
the script cannot disagree. With no model for the session, `attribution.sh`
prints nothing, so no line can come from the recipe and a write that carries
text is blocked. A
guard that fails internally exits 2 and blocks the call; `attribution-guard.sh`
turns any other non-zero exit of the node module (a failed import or an
unreadable registry) into 2 as well, except status 1 with the note
`hook input unreadable:` for input the reader rejects, which stays 1. The guard is a
safety net for an agent that follows the recipe but may drift, not a sandbox: a
script that runs git or gh, a gh or git alias (also one defined with `-c`
in the same command), git configuration set through environment variables
(`GIT_CONFIG_*`), and `git push` are not read. If
`node` is missing, `attribution-guard.sh` blocks any call whose command or tool
name contains `git`, `gh` or `slack_send_message_draft` anywhere, even in an
argument, instead of letting it through; it reads the call with `jq` when it
exists, and the whole hook input otherwise. A harness-level default
trailer (Claude Code's own `Co-Authored-By:`/"Generated with" text) does not satisfy
the guard; also set `attribution.commit`/`attribution.pr` to `""` in `settings.json`
so the harness stops appending a competing trailer in the first place — hardcoding
those settings to a literal `Assisted-by:` string instead is NOT an option: they take
only a static string with no model-name templating, which reintroduces the exact
staleness problem this mechanism exists to avoid.

Limitations: the commit made in the same turn as a `/model` switch can still
read the prior model, and each session leaves a small
`.assisted-model-<session_id>` file under `plans/`.

## Test runners

Each ships a self-check (fixture JSON → stdin, assert exit code + stdout):
`smith-ctx-claude` and `smith-standards` hooks under `tools/test/run.sh`.
`sh tools/test/run.sh` with no arguments runs only the
tests that changes since `origin/main` reach, through `run-affected.sh`
below; `--all` runs every file under `tests/` and every `*.test.sh` that git
lists, a test file given as an argument runs exactly that test, and a folder
given as an argument runs every `*.test.sh` in it. `--list` prints those
tests, one per line. A file under `tests/` is a test only at
`tests/«folder»/«name».sh` or `.mjs` with a subject, a file
`«folder»/«name».«extension»` of the checkout; any other file there makes
the run fail and names it before any test runs. The runner takes its tests from git
and, when git finds no repository and no folder above the tooling holds a
`.git`, from the folder of the tooling alone. It fails when git cannot name
the checkout for any other reason, when a folder that holds a test cannot be
read, or when the path of a test holds a line break. It ignores `GIT_DIR`,
`GIT_WORK_TREE` and `GIT_COMMON_DIR` from the environment, so a git hook
that sets them cannot hide the checkout.
`run.sh` runs the chosen tests at the same time, up to the CPU count or
`SMITH_TEST_JOBS`, prints each test's output in the order given, and names
a failing test by its path from the repository root, or by its full path
when it lies outside the repository. `--all` fails when it finds no test,
so adding a test means adding the file; with no arguments and no changed
file, the run says no test ran and passes. `tests/tools/test/run.sh` checks that
behaviour.

`sh tools/test/run-affected.sh «base-ref»` runs only
the tests a change reaches: it takes the files changed since the merge base
with `«base-ref»`, committed, staged, unstaged and untracked, and follows
each test's references by text patterns: shell paths after `$(dirname "$0")`
or a variable built from it, ESM and CommonJS specifiers with Node's
extension and `index` candidates, `import.meta.resolve` and
`new URL(…, import.meta.url)`, paths joined onto the module's own folder,
and symbolic links to their targets. A reference it cannot resolve to one
file, such as a folder, a glob or a variable in the path, becomes a
dependency on everything under that folder. The scan fails closed on its
own anchors: a use of `$0`, `${0…}`, `BASH_SOURCE`, `import.meta.url`,
`import.meta.filename`, `__dirname` or `__filename` that no pattern above
explains, an anchor wrapped in `dirname` or a parameter expansion, a
variable built from an anchor in any other way, and a `$0` inside a file pulled in with `.` or `source`, which names the
caller, and a reached script in a language other than shell or JavaScript
each become a dependency on the whole repository; a sourced file with no
extension is scanned as shell; `basename "$0"` and an `import.meta.url ===` guard of
a module's main entry are exempt. It adds the data files and globs that
`tools/test/hidden-reads.json` declares for a file, prints every chosen test with
the chain that reached it, and hands the list to `run.sh`. It runs
`run.sh --all` when the set cannot be known for certain: the runner,
the manifest or the `helpers` folder beside the tooling
changed; the tooling sits outside the repository; no test was found; the manifest is missing or malformed, lists a file that does not
exist or a glob that matches nothing, or declares a key no test reaches;
the selector itself fails; or git cannot
name the changes. A path built without any anchor, for example from
`git rev-parse --show-toplevel`, stays invisible to the scan.
`verify-self-containedness.sh` catches that: it runs each test in a clean
tree that holds only its computed and declared dependencies, and reports a
test that passes in the checkout but fails or prints a `SKIP` line only in
that tree as a missing dependency, and a test that skips in the checkout too
as `SKIPPED`, never as a pass. Hooks fail open, so a pass there is evidence,
not proof. `run-affected.sh` passes it every new or changed test, also when
the selection falls back to the full suite, and every test when
`select.mjs` or `hidden-reads.json` changed or git cannot name the changes;
the run fails when the check fails. A selector that fails makes the run fail
and say the check did not run, and outside a git checkout the run says the
check cannot run. When git refuses the checkout for any other reason, the
tests folders cannot be listed, so the run shows the refusal and fails
without running a test. A hidden read is caught when its test is written
instead of every test running twice on every check. `run-affected.test.sh`
checks both.

## Registration

The skills, the hooks and the always-loaded instructions reach Claude Code
through the plugin `smith` of this repository. `.claude-plugin/plugin.json` names `smith-ctx-claude/hooks.json`,
whose commands start at `${CLAUDE_PLUGIN_ROOT}`, and the skills come from the
links in `skills/`, one per skill folder (a skill kept only on one machine needs
its own link there, excluded from git). Installed from GitHub, the plugin runs
from its copy in the plugin cache and needs no checkout. Installed from a local
checkout, for work on smith itself, it runs from that checkout.

**Order.** `hooks.json` and the scripts it names are one commit, so an entry
never names a script that is absent from the copy it resolves to. With a
GitHub install, a merged change is live in the next session after
`claude plugin marketplace update smith` and `claude plugin update smith@smith`.
With a checkout install, a new hook is live once the checkout is
fast-forwarded to the merge: the hooks run from
the checkout and the next session reads its `hooks.json`, committed or not
(checked with Claude Code 2.1.347). For a checkout install Claude Code
also keeps a copy of the plugin in its plugin cache at the commit of the
install; `claude plugin update` replaces that copy and marks the old one for
removal, and no hook reads it.
Retire a hook by deleting its entry in the commit that deletes its script;
`tests/smith-ctx-claude/hooks.json.sh` fails on an entry whose script is
missing.

### Install once per profile

Type these in a terminal of that profile; for a profile other than the
default, set `CLAUDE_CONFIG_DIR` to its config folder first. A profile that
registered the hooks by hand removes those entries ("Remove earlier entries",
below) after the install and before its new session; any other profile starts
one new session at once.

```shell
claude plugin marketplace add tianjianjiang/smith
claude plugin install smith@smith
```

For work on smith itself, give the path of the checkout instead of
`tianjianjiang/smith`. A command in the guides of smith writes `«smith folder»` for
the folder the plugin runs from: `readFromFolder`, else `installPath`, of
`claude plugin list --json`. With a GitHub install that folder changes with
every update.

### Switch a profile from a checkout install to the GitHub install

In a terminal of that profile:

```shell
claude plugin uninstall smith@smith
claude plugin marketplace remove smith
claude plugin marketplace add tianjianjiang/smith
claude plugin install smith@smith
```

Then remove the line that imports smith's `AGENTS.md` from the profile's
`CLAUDE.md`, or the link of that file to `AGENTS.md`: the plugin delivers those
instructions, and with both they load twice. Start a new session: a resumed one
gets the instructions only after `/clear` or a compaction. `/hooks` lists the
`always-loaded.mjs` handlers under `SessionStart` and `SubagentStart`.

### Switch a profile that has the earlier plugin or the skills link

A profile that has only the skills link has no `smith-hooks` to rename: it
takes "Install once per profile" first, then continues here at step 2.

The plugin was called `smith-hooks`, and the marketplace carries
`"renames": {"smith-hooks": "smith"}`, so a profile needs no command, no install
and no uninstall: the first session after the checkout moves runs the same hooks
under `smith@smith` and rewrites the profile's settings by itself. In a terminal
of that profile (`CLAUDE_CONFIG_DIR` set first for a profile other than the
default):

1. Bring the primary checkout to the merge commit: `git pull --ff-only`. Then
   remove the line that imports smith's `AGENTS.md` from the profile's
   `CLAUDE.md`, or the link of that file to `AGENTS.md`: the plugin delivers
   those instructions, and with both they load twice.
2. Start a new session. Then `claude plugin list` shows `smith@smith` enabled
   and no `smith-hooks`, `claude plugin details smith@smith` lists the skills
   and the hook events, and `/hooks` lists each handler once. While the skills
   link of the profile exists, `/smith-ship` runs but `/smith:ship` is neither
   listed nor runnable, because both paths reach the same file (checked with
   Claude Code 2.1.357).
3. If the skills folder of the profile is a link (`test -L «config folder»/skills`),
   look at it with `ls -ld` and move the link, never its target, to the
   Trash: `/usr/bin/trash «config folder»/skills`. A link that points at the
   skills link of another profile is moved before the link it points at, so
   that none is left dangling. A skills folder that is a real folder is left
   alone and reported.
4. Start a new session, or run `/reload-plugins` in an open one with Claude
   Code 2.1.336 or later, since earlier versions can drop the hooks on a
   reload: `/skills` lists each skill as `smith:«name»`. Run the smoke test
   of the README.

To undo step 3, put the link back with `ln -s «checkout» «config folder»/skills`.
To undo the whole change, a plain revert leaves `smith@smith` "not found in
marketplace smith" and no hook runs, and a marketplace update does not help: the
reverted marketplace must carry `"renames": {"smith": "smith-hooks"}`, and a
profile whose skills link was removed needs the link back.

### Remove earlier entries

A profile that registered the hooks by hand keeps those entries, and a hook
registered both ways runs twice
(https://code.claude.com/docs/en/hooks, "runs once" covers settings files
only). Remove them once. Save this filter as `cleanup.jq`: it removes every
handler whose command names a smith script and every group that leaves empty,
and keeps all else.

```jq
.hooks |= (
  map_values(
    map(.hooks |= map(select((.command // "") | test("(^|[/ \"'])smith-[a-z-]+/scripts/") | not)))
    | map(select(.hooks | length > 0))
  )
  | with_entries(select(.value | length > 0))
)
```

In the profile's config folder, keep a backup, write the result beside the
file, read the difference, then move it into place:

```shell
cp settings.json settings.json.before-smith-hooks && jq -f «path of cleanup.jq» settings.json > settings.json.new
diff settings.json settings.json.new
```

Move it into place only when both commands above succeeded and the difference
shows only smith handlers removed:

```shell
mv settings.json.new settings.json
```

Then start a new session; `/hooks` lists each handler once, with the plugin's
name.

## Verification

**Verify each hook actually fires** (a silent exit-0 looks like "passed" —
don't assume registration worked just because the JSON parses). Hook
definitions load at session start, so start a new `claude` session first,
then:

1. **branch-guard** — on a repo's default branch, attempt an `Edit`/`Write`;
   confirm Claude Code blocks it citing branch-guard. Then create a
   branch/worktree and confirm the same edit proceeds normally.
2. **worktree-dirty-guard** — with uncommitted changes present, invoke
   `EnterWorktree`; confirm it's blocked citing the dirty checkout.
3. **external-write-guard** — trigger a payload-carrying MCP write (e.g. edit a
   Jira issue); confirm a permission prompt appears citing the external-write
   rule. If your settings already `allow` that MCP tool, the `ask` should
   still prompt per the "Resolved" note below; if it doesn't, that note's
   verified-from-docs claim doesn't hold on your install/version — report it.
   On the Bash channel: run `gh pr comment <n> --body "test"` and `gh pr
   review <n> --approve` against a scratch PR; confirm both prompt, then
   **deny** the prompt each time (a real comment/approval would otherwise post
   to the scratch PR). Confirm `gh pr view <n>` and `gh api graphql -f
   query='mutation { resolveReviewThread(input: {threadId: "PRRT_invalid"}) {
   thread { isResolved } } }'` do NOT prompt (the deliberately-invalid
   `threadId` makes the request itself fail harmlessly server-side — nothing
   real gets resolved — while still confirming the guard doesn't intercept
   it).
4. **askuserquestion-arity** — send a 2-question `AskUserQuestion`; confirm it
   is blocked. A single question proceeds.
5. **volatile-artifact-guard** — write a file under `/tmp`, then stop; confirm
   the advisory lists it.
6. **branch-rename-open-pr** — on a branch with an open PR, attempt
   `git branch -m`; confirm it is blocked.
7. **branch-name-guard** — attempt `git checkout -b feat/bad_name`; confirm
   it is blocked with a suggested fix (`feat/bad-name`). Attempt
   `git checkout -b wip/no-type-prefix`; confirm it is blocked (no
   suggestion offered — `wip` isn't a fixable typo of a known type). Then
   `git checkout -b feat/good-name`; confirm it proceeds.
8. **inline-comment-lint** — write a code file with 1+ full-line comments
   (any full-line comment triggers); confirm the advisory reminder appears. The
   write still proceeds (advisory only).
   Test suite: `tools/test/run.sh`
9. **coined-shorthand-lint** — write a file introducing two or more `[A-Z][0-9]`
    labels (e.g. `T1`, `T2`); confirm the advisory appears.
10. **review-orchestration-guard** — spawn a `pr-review-toolkit:*` subagent;
    confirm the advisory points you to `/review-pr` / `/smith-review`.
11. **skill-read-substitution-guard** — Read a `SKILL.md` under a skills root;
    confirm the advisory points you to the Skill tool.
12. **skill-claim-lint** — end a turn whose message says `using
    @smith-clarity` without loading that skill with the Skill tool; confirm
    the turn is refused once and continues. The hook does not refuse the
    continued turn a second time. A claim of a name that is no skill of
    this repository gets an advisory and no refusal.
13. **gh-stack-guard** — with the `gh stack` extension installed,
    run `gh pr create --base <a-non-default-branch>`; confirm the advisory points
    you to `gh stack`. Then run `git rebase --onto x y` as a Bash tool call;
    confirm a permission prompt whose reason names `gh stack checkout` and
    `gh stack sync`. Without the extension both stay silent.
14. **attribution-model-stamp** — run any Bash command, then confirm
    `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/plans/.assisted-model-*` holds the current
    model id, and that `smith-style/scripts/attribution.sh` prints
    `Assisted-by: Claude:<model>`. The Bash call is never blocked or altered.
15. **exit-plan-mode-guard** — in plan mode, call `ExitPlanMode` in the same
    message as the plan explanation (or with no prior elaboration turn at
    all); confirm it is blocked. Then send the explanation as its own
    plain-text turn first, and call `ExitPlanMode` with no accompanying
    text in a later turn; confirm it proceeds. If the call is rejected with
    feedback, confirm a bare retry (no fresh elaboration turn) is blocked,
    and that sending fresh elaboration before the retry proceeds.
16. **stack-merge-guard** — with an open PR whose base is a branch that has
    its own open PR, run `gh pr merge <the-base-PR> --delete-branch`; confirm
    it prompts naming the still-open child PR, then **deny** the prompt (a
    real merge would otherwise delete the base branch out from under the
    child). Confirm `gh pr merge <either-PR>` without `--delete-branch` does
    NOT prompt.
17. **amend-shared-commit-guard** — create a branch off another branch's tip
    with no commit of your own yet (`git switch -c scratch/probe`), then run
    `git commit --amend`; confirm it prompts naming the other branch, then
    **deny** the prompt (a real amend would otherwise rewrite the parent
    branch's commit). Make a real commit on `scratch/probe`, then run
    `git commit --amend --no-edit`; confirm it proceeds without prompting.
18. **rtk-find-symlink-guard** — with rtk older than 0.46.0 installed, run `find -L . -type f`
    (or `rtk find -L . -type f`); confirm the advisory appears pointing to
    `test -f` / `rtk proxy find`. Confirm `rtk proxy find -L . -type f` and a
    plain `find . -type f` (no `-L`) stay silent. With rtk 0.46.0 or later
    installed, confirm `find -L . -type f` also stays silent.
19. **subagent-contract-guard** — spawn a `general-purpose` subagent with a
    prompt that describes read-only investigation in your own words; confirm it
    is blocked and that the refusal contains the block to paste. Paste that
    block verbatim above your instructions and re-issue; confirm it proceeds.
    Then run
    `node "«smith folder»/smith-ctx-claude/scripts/spawn-ledger-report.mjs"`
    in the same checkout and confirm it reports `subagent-contract PASS` naming
    the current branch and the spawn counts — the refused attempt counts as
    accounted for. Confirm a spawn whose prompt OPENS A LINE with `EDITOR ROLE`
    and carries the personal-data sentence proceeds, that the same spawn
    without the sentence is blocked, and that a `pr-review-toolkit:*` spawn
    that carries the sentence is not blocked while one without it is (step
    10's orchestration advisory still fires on it — that is a different
    hook).
    Then run a `Workflow` call whose script lacks the contract sentence;
    confirm the guard neither blocks it nor adds a ledger line.
20. **post-merge-pull-reminder** — merge a real pull request with
    `gh pr merge <PR> --squash`; confirm the advisory appears reminding you to
    fast-forward-only pull the default branch. Confirm `gh pr merge <PR> --auto`,
    `gh pr merge <PR> --help`, and a non-merge command (`gh pr view <PR>`) stay
    silent.
21. **coderabbit-status-check** — run `coderabbit review --agent` or
    `cr review --agent`; confirm the advisory appears reminding you to check
    `"status":"review_completed"` and non-empty `reviewedFiles`. Confirm
    `coderabbit review` (no `--agent`), `coderabbit --help`, and
    `coderabbit auth status` stay silent.
22. **attribution-guard, commits** — attempt `git commit -m "x"` and confirm
    it blocks with the recipe; confirm that `git commit -F` naming an absolute
    draft the line was appended to with `attribution.sh >> «file»` lands, that
    a draft without the line, a relative draft path, `git add -A && git commit
    -F «file»`, a `git merge` with the generated message and a `git revert`
    without `--no-commit` are blocked, and that `git status`/`git log` stay
    silent.
23. **attribution-guard, pull-request text and Slack drafts** — attempt `gh pr
    create --body "x"` and confirm it blocks as literal text even with a
    correct line; attempt `gh pr-review comments reply --body 'x'` and a Slack
    draft with no `Assisted-by:` line and confirm both block with the recipe.
    Confirm that a `--body-file` draft the line was appended to with
    `attribution.sh >> «file»` is allowed, that `gh pr create --fill` and a
    `gh api` POST to a comments endpoint are blocked, that "on behalf of" in
    the body blocks even with a correct line present, and that `gh pr view`
    and other MCP tools stay silent.
24. **personal-data-guard** — yourself, not through an agent, pipe a payload
    that carries a string you listed in `personal-data-guard.json` into the
    hook, for example
    `{"tool_name":"Bash","tool_input":{"command":"echo «listed string»"}}`;
    confirm it exits 2 and that the refusal does not print the string.
    Confirm `git commit -m "x"` and a `curl` with no personal data are not
    blocked by this hook.
25. **worktree-path-guard** — launch the session inside a scratch repository
    that has a commit and no `.gitignore` rule covering `.claude/worktrees/`
    (with such a rule, read tools pass with a note and write tools are sent to
    the built-in `Edit`/`Write`). `EnterWorktree`, then call Serena
    `get_symbols_overview` with a path relative to the repository root;
    confirm it is blocked and the message names the same path under
    `.claude/worktrees/«name»/`. Re-issue with that path; confirm it proceeds.
    Confirm `list_memories` is not blocked.
26. **skill-load-gate** — in a new session that has loaded no skill, run
    `git commit --allow-empty -m probe` on a scratch branch; confirm it is
    refused and the refusal names `@smith-git`. Load `smith-git` with the
    Skill tool and run it again; confirm this hook no longer refuses it.
    Confirm `git status` is never refused.
27. **erase-guard** — in a scratch folder, run `rm probe.txt` as a Bash tool
    call; confirm it is denied and the reason names `/usr/bin/trash` and a
    move into a `mktemp -d` folder. Confirm `rmdir` of an empty folder and
    `/usr/bin/trash probe.txt` proceed.

**Note on `ask` vs another matching hook's decision.** Verified against the
raw current text of code.claude.com/docs/en/hooks (fetched directly, not
through a summarizing pass — an earlier summarized fetch fabricated a
"most restrictive: deny beats allow, both beat ask" claim that does not
appear anywhere on the page): "When multiple `PreToolUse` hooks return
different decisions, precedence is `deny > defer > ask > allow`." So a
plain `"allow"` from another hook matching the same tool call cannot
silently downgrade this guard's `"ask"`. A CodeRabbit finding on PR #170
claimed the opposite (another matching `PreToolUse` hook "can override or
drop this hook's permission decision, allowing the external write without
prompting") — checked against this verified precedence and found
inapplicable; no code or doc change made for that specific claim (same
checked-and-rejected precedent as the `isMeta` finding on PR #183).

**Resolved: a pre-existing `permissions.allow` grant does not skip this
guard.** Verified against the same raw doc fetch as above: "PreToolUse hooks
run before every tool call, whether or not it needs permission" — so a
standing `allow` for a matched tool in `$HOME/.claude/settings.json` cannot
cause the hook to be skipped; it still runs and its `"ask"` still applies.
Separately: "A hook's `\"ask\"` also forces a permission prompt in auto mode:
the classifier can still deny the tool call, but it can't approve the call
silently. Before v2.1.211, the classifier could approve a Bash command
running outside the sandbox without showing the prompt the hook requested
[...]; a hook `\"deny\"` was always honored" — that narrower pre-v2.1.211
exception is fixed upstream (this machine runs 2.1.245). Manually confirm
(step 3 above) on your own install/version regardless, since this is
verified from docs, not from an empirical test on a standing `allow` rule.
Separately, unrelated to `permissions.allow`: a `PermissionRequest` hook can
resolve a permission prompt "on behalf of the user" (confirmed in the docs)
— a different, real bypass vector from the multi-`PreToolUse`-hook claim
above, but no `PermissionRequest` hook is currently registered anywhere in
this repo or in any of this machine's Claude Code profiles, so there is
nothing to defend against yet; noted here rather than speculatively guarded
against.
