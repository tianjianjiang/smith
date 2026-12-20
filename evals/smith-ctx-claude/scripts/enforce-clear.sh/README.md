# Live evals of the Stop hook `smith-ctx-claude/scripts/enforce-clear.sh`

Recorded results of the live evals that check what `enforce-clear.sh` relies on,
how its automatic continuation behaves, and whether `/clear` can be sent to
Claude Code without a human typing it. Each record holds the tool
versions, a timestamp and the pass or fail of every check; raw streams and
screens are not kept, because they carry local paths.

Every eval here drives a live app or a logged-in `claude` command, and all
except the terminal identity eval call the Anthropic API, so each is skipped
unless `SMITH_LIVE_CONTEXT_RESET_EVAL=1` is set, and none is part of
`tools/test/run.sh`. `sh tools/eval/run.sh --list` lists them.

## Automatic continuation at the critical threshold (end to end)

The acceptance eval of the automatic continuation of background sessions in
`smith-ctx-claude/scripts/enforce-clear.sh` (on by default; `CTX_AUTO_RESET_DISPATCH=0` turns it
off): a real background
session crosses a lowered threshold, writes a checkpoint flag, and must be
followed by a new session that restores the checkpoint with no input from
outside.

- Script: `auto-context-reset.live-eval.mjs`
- Record: `auto-context-reset.json`
- Prerequisites: Node.js, a logged-in `claude` on `PATH` with background
  sessions enabled, and a folder Claude Code already trusts that is a Serena
  project or may hold a `.serena/memories` folder.
- Replay: `SMITH_LIVE_CONTEXT_RESET_EVAL=1 SMITH_PROBE_SESSION_FOLDER=«trusted folder» node evals/smith-ctx-claude/scripts/enforce-clear.sh/auto-context-reset.live-eval.mjs`
- What it does: writes a memory file with a random label and code word; starts
  a background session whose `--settings` file leaves the switch unset, lowers
  the threshold, registers this checkout's `enforce-clear.sh` under `Stop`, and
  allows `write-reload-flag.sh`; the session is told to run that script when
  asked to checkpoint. The eval then only watches: for a session named after
  the label, and for its answer. A control run with the switch set to `0`
  follows.
  Sessions, flags and the memory file are removed at the end.
- Passing output: a `stop_hook_summary` of the first session holds an error
  starting with `[SMITH_CTX_AUTO_RESET_BLOCKED] `; a
  session whose name holds «label» appears with another id, reports the
  checkpoint's code word and does not know the first conversation's code
  word; the restore flag is consumed; the control dispatches nothing and
  shows today's reason, with no code. The record's observation
  `ranInTheDefaultProfile` says whether the eval used `~/.claude`.
- The record names the checkout as it was when the eval started:
  `commit`, `treeIsDirty` (whether `git status --porcelain` listed
  anything, `null` when git could not read the tree), and `hookSha256`,
  the SHA-256 of `enforce-clear.sh` alone, so a change to a file it
  sources shows only in `treeIsDirty`; `commit` and `hookSha256` are
  `unknown` when they could not be read, and the run then fails before
  any session starts.
- Only this checkout's copy of the hook answers the stops of the sessions
  the eval starts: they are started with `--setting-sources project,local`,
  which leaves out the user settings and with them an installed copy of
  `enforce-clear.sh`, so a changed hook can be evaluated before it is
  installed. This holds only when the trusted folder's own project and local
  settings register no `enforce-clear.sh`; those two sources are still
  loaded. The eval does not check this: the observation
  `firstSessionTranscriptAlsoHoldsTheUnchangedReason` shows only a copy
  without the dispatch step that also answered, and a copy with the
  dispatch step is not told apart. The new session is started by the hook without that option and
  loads the user settings again. This checkout's hook registered in user
  settings is measured in "Conditions of the automatic continuation"
  below.
- The recorded run of 2026-11-17 ran in the eval profile of that section
  (`CLAUDE_CONFIG_DIR` set to it, `SMITH_PROBE_SESSION_FOLDER` a new folder
  under its `probes`); each Stop hook record of the first session lists one
  hook, although that profile's user settings register this checkout's
  copy too.
- Optional parameters: `SMITH_LIVE_CONTEXT_RESET_MODEL` (default `haiku`),
  `SMITH_LIVE_CONTEXT_RESET_TURN_TIMEOUT_MS`,
  `SMITH_LIVE_CONTEXT_RESET_CONTROL_WAIT_MS`,
  `SMITH_LIVE_CONTEXT_RESET_COMMAND_TIMEOUT_MS` (limit of one `claude` call).

## A Stop hook block as Claude Code writes it in the transcript

The transcript format is not documented
(https://code.claude.com/docs/en/hooks says only that the file "is written
asynchronously and may lag the in-memory conversation"), so
`smith-ctx-claude/scripts/enforce-clear.sh` reads its own earlier block from a recorded shape:
the `stop_hook_summary` entry, or the `hook_blocking_error` attachment of
the same `toolUseID` when the summary was skipped
(https://github.com/anthropics/claude-code/issues/74648).

- Records: `stop-hook-summary.claude-code-2.1.325.jsonl` and
  `hook-blocking-error.claude-code-2.1.325.jsonl`, the first
  `stop_hook_summary` entry and the `hook_blocking_error` attachment of the
  same Stop batch of a real background session on Claude Code 2.1.325,
  taken from a run of the conditions eval below (its folder is
  `probes/zq-run-…/zq-probe-…`), with the home folder replaced by
  `/Users/example`. Their reason predates the
  `[SMITH_CTX_AUTO_RESET_BLOCKED]` code.
- Used by: `tests/smith-ctx-claude/scripts/enforce-clear.sh`, which reads each sample as
  recorded and with the coded reason.
- Refresh after a Claude Code upgrade: run the end-to-end eval above; its check
  `blockRecordedInAStopHookSummaryWithItsCode` fails when the entry changes
  shape. Then copy the new entry with the home folder replaced, under the new
  version's name.

## Conditions of the automatic continuation

Measures these conditions of the version under test, with the hook of this
checkout registered in user settings (not a `--settings` file): a session
is continued after its checkpoint, and a refused launch starts nothing and
keeps the checkpoint. How the model checkpoints and what a restore returns
are not measured here.

- Script: `auto-context-reset-conditions.live-eval.mjs`
- Record: `auto-context-reset-conditions.json`
- Prerequisites: Node.js, `claude` with background sessions enabled,
  `basic-memory` 1.0 or later, `uvx`, and an eval profile set up once. The
  eval profile is a Claude Code configuration folder of its own
  (`~/.claude-smith-eval`, or `SMITH_EVAL_CONFIG_DIR`), logged in with the
  same account and trusting its `probes` folder:
  `mkdir -p ~/.claude-smith-eval/probes && cd ~/.claude-smith-eval/probes && CLAUDE_CONFIG_DIR=~/.claude-smith-eval command claude`,
  then `/login`, accept the folder trust prompt, and `/exit`. A shell
  function named `claude` that unsets `CLAUDE_CONFIG_DIR` would log the
  default profile in instead; `command claude` bypasses it. The login is
  kept per configuration folder, so it survives later runs.
- Replay: `SMITH_LIVE_CONTEXT_RESET_EVAL=1 node evals/smith-ctx-claude/scripts/enforce-clear.sh/auto-context-reset-conditions.live-eval.mjs`
- What it does: every `claude` call runs with `CLAUDE_CONFIG_DIR` set to
  the eval profile, so its sessions, background supervisor, transcripts,
  flags (`plans`) and checkpoint backups stay in that folder. Each run
  links the profile's `skills` to this checkout and writes its
  `settings.json`: the Stop hook is this checkout's `enforce-clear.sh`
  through that link, the allow rules are the default profile's with its
  folder replaced by the eval profile's, and without the allow rules that
  still name the installed copy; each deny rule is kept and also copied
  with the folder replaced; a rule keeps the way it writes the folder
  (`~/.claude`, `$HOME/.claude`, an absolute path); the `ask` rules are
  not copied, and `SERENA_HOME` points at
  the run's own folder. Each measurement starts one background session in
  a new folder under `probes`, outside any repository; the folder lowers
  the threshold, is a Serena project of that `SERENA_HOME`, and names a
  temporary Basic-Memory project (`zq-eval-«id»`) registered for the run.
  The session runs the real `/smith-checkpoint` with no instruction added.
  - Continuation: the eval waits for a second session in the folder and
    reads the hook's restore prompt from its transcript, then stops it.
  - Refused launch: after the first session has started, the eval adds
    `CLAUDE_CODE_DISABLE_AGENT_VIEW` to the folder's settings, so the
    hook's `claude --bg` is refused.
  At the end the sessions, flags, the run folder and the Basic-Memory
  project are removed; the transcripts in the profile's `projects` are
  kept. A run that is interrupted removes nothing: stop and remove the
  eval profile's sessions with `CLAUDE_CONFIG_DIR=~/.claude-smith-eval
  claude stop` and `claude rm`, delete the `zq-run-` folder under
  `probes`, remove the `zq-eval-` project with `basic-memory project
  remove`, and delete the flag files in the profile's `plans`.
- Passing output: the eval profile is logged in, uses its own folder,
  which is not the home folder, above it or inside `~/.claude`, and
  trusts `probes`, and neither its `settings.json` nor its `plans` folder
  is a symbolic link, since the eval writes and deletes there; its skills are this checkout, its Stop hook is this
  checkout's with the dispatch step, and no allow rule names the
  installed copy; a Stop hook record of the first session holds an error
  starting with `[SMITH_CTX_AUTO_RESET_BLOCKED] `, its checkpoint is a
  memory of the folder's Serena project, and a second session in the
  folder starts with the hook's restore prompt. With the launch refused, no
  other session appears, the restore flag stays, the attempt is recorded,
  and a Stop hook notice of the first session, recorded as an attachment
  of type `hook_system_message`, starts with `[SMITH_CTX_DISPATCH_FAILED] `
  and names the switch. The hook's texts
  are matched by these codes, never by their wording.
  No probe session ran a command on a path of the installed copy
  (the `.claude` or `.smith` folder in the home folder, written with `~`, `$HOME`,
  `${HOME}` or the home path), no flag of the runner's own profile
  names the run folder, and the Basic-Memory project is no longer listed.
- A run fails, and is rerun, when a probe session types a path of the
  installed copy itself (`$HOME/.claude/skills/...`) instead of the
  skill's `${CLAUDE_CONFIG_DIR:-$HOME/.claude}`: the check reads the
  command text, which cannot tell a listing from an execution. The
  default inside `${CLAUDE_CONFIG_DIR:-…}` is not read, in commands and
  in allow rules alike, since the eval always sets `CLAUDE_CONFIG_DIR`;
  it is read in a command that runs `env` or `unset`, or names
  `CLAUDE_CONFIG_DIR` outside such a default.
- Seen and not explained: in one run the hook after the checkpoint
  printed nothing and no second session started, while a later run with
  the same settings, and a run of the hook under a shell trace, continued
  the session.
- The record names the Serena version that `uvx` resolved
  (`serenaVersion`, `unknown` when `uvx` fails or prints no version); the
  eval takes the same unpinned Serena that
  `smith-checkpoint/scripts/write-checkpoint.sh` runs, so the probe
  projects match what the checkpoint writes into.
- The record names the checkout as it was when the eval started:
  `commit`, `treeIsDirty` (whether `git status --porcelain` listed
  anything, `null` when git could not read the tree), and `hookSha256`,
  the SHA-256 of `enforce-clear.sh` alone, so a change to a file it
  sources shows only in `treeIsDirty`; `commit` and `hookSha256` are
  `unknown` when they could not be read, and the run then fails before
  any session starts.
- Optional parameters: `SMITH_EVAL_CONFIG_DIR`,
  `SMITH_LIVE_CONTEXT_RESET_MODEL` (default `haiku`),
  `SMITH_LIVE_CONTEXT_RESET_TURN_TIMEOUT_MS`,
  `SMITH_LIVE_CONTEXT_RESET_CONTROL_WAIT_MS`,
  `SMITH_LIVE_CONTEXT_RESET_COMMAND_TIMEOUT_MS` (limit of one `claude` call).

## What the transcript holds when a Stop hook runs

- Script: `stop-transcript-tool-calls.live-eval.mjs`
- Hook fixture: `copy-transcript-on-stop.sh`
- Records: `stop-transcript-tool-calls.background.json`,
  `stop-transcript-tool-calls.print.json`
- Prerequisites: Node.js, `jq`, a logged-in `claude` on `PATH`; for the
  background mode, a folder Claude Code already trusts.
- Replay, background sessions, the kind the automatic continuation runs in:
  `SMITH_LIVE_CONTEXT_RESET_EVAL=1 SMITH_PROBE_SESSION_MODE=background SMITH_PROBE_SESSION_FOLDER=«folder» SMITH_PROBE_RUNS=5 node evals/smith-ctx-claude/scripts/enforce-clear.sh/stop-transcript-tool-calls.live-eval.mjs`
- Replay, print mode, in an empty temporary folder:
  `SMITH_LIVE_CONTEXT_RESET_EVAL=1 SMITH_PROBE_RUNS=5 node evals/smith-ctx-claude/scripts/enforce-clear.sh/stop-transcript-tool-calls.live-eval.mjs`
- What it does: starts each session with one inline `Stop` hook that copies
  the file named by the hook input's `transcript_path` at the first stop.
  The session is asked to run two `echo` commands, each with a random word,
  as separate tool calls. A background session is stopped and removed once
  the copy exists.
- Passing output: in every session the copy holds both words in two
  separate tool calls, the last one included, each on an entry whose
  `timestamp` parses as an instant, in order. `sessions` in the record is the number of sessions run; a check is
  true only when it held in all of them.
- Why it matters: `enforce-clear.sh` decides whether a session worked after
  its checkpoint from the tool calls in the transcript, as "Stop hook states"
  in `docs/smith-ctx-claude/scripts/enforce-clear.sh/spec.md` defines, so the last
  tool call of the turn must be in the transcript by the time the hook
  reads it.
- Seen in the copies, not checked by the eval: the closing text of the
  turn was often not yet in the transcript when the hook ran, so only tool
  calls are relied on. A person who answers a prompt of a background
  session while the eval runs changes its turn and fails the run.
- Limit: one model, short turns of two tool calls; an interactive session
  in a terminal is not measured. The temporary folders are left in place.
- Optional parameters: `SMITH_PROBE_RUNS` (default 1),
  `SMITH_LIVE_CONTEXT_RESET_MODEL` (default `haiku`),
  `SMITH_LIVE_CONTEXT_RESET_TURN_TIMEOUT_MS`.

## Host-sent `/clear` (stream-json)

- Script: `host-clear-reset.live-eval.mjs`
- Record: `host-clear-reset.json`
- Prerequisites: Node.js, a logged-in `claude` on `PATH`.
- Replay: `SMITH_LIVE_CONTEXT_RESET_EVAL=1 node evals/smith-ctx-claude/scripts/enforce-clear.sh/host-clear-reset.live-eval.mjs`
- What it does: starts `claude -p --input-format stream-json` in an empty
  temporary folder with no tools and only an inline `SessionStart` hook. A
  control session is told a random code word and asked for it back. A second
  session is told a code word, sent `/clear` as a user turn, then asked.
- Passing output: the control recalls the code word, the cleared session does
  not, the `SessionStart` hook reports source `clear`, and the question turn of
  the cleared session reads fewer input tokens than the control's.
- Optional parameters: `SMITH_LIVE_CONTEXT_RESET_MODEL` (default `haiku`),
  `SMITH_LIVE_CONTEXT_RESET_TURN_TIMEOUT_MS`,
  `SMITH_LIVE_CONTEXT_RESET_CLEAR_SETTLE_MS`.

## `/clear` typed through Orca into an interactive session

Orca is a desktop app that manages agent terminals; its `orca terminal send`
command writes input into a live terminal (`orca terminal send --help`).

- Script: `orca-clear-reset.live-eval.mjs`
- Hook fixture: `orca-stop-hook-clear.sh`
- Records: `orca-clear-reset.outside-send.json`, `orca-clear-reset.stop-hook.json`
- Prerequisites: Orca running, and an idle interactive Claude Code session in
  an Orca terminal whose handle is known (`orca terminal list --json`). Answer
  any trust or permission-mode menu by hand first.
- Replay, `/clear` sent by the script from outside the session:
  `SMITH_LIVE_CONTEXT_RESET_EVAL=1 SMITH_PROBE_TERMINAL=«handle» node evals/smith-ctx-claude/scripts/enforce-clear.sh/orca-clear-reset.live-eval.mjs`
- Replay, `/clear` sent by the session's own Stop hook: start the probed
  session with `SMITH_PROBE_ARM_FILE=«path»`, `SMITH_PROBE_TERMINAL=«handle»`
  and a `--settings` file that registers the hook fixture under `Stop`, then
  run the script with the same two variables and `SMITH_ORCA_RESET_VIA=stop-hook`.
- Set `ORCA_CLI_COMMAND` when `orca` is not on `PATH`.
- Passing output: every step reaches `tui-idle`, Orca accepts the `/clear`
  input, the code word is gone from the screen after the reset, and the
  session answers `UNKNOWN`.
- Limit: this eval has no session without `/clear`; the host eval above holds
  the control that shows the question does recall the code word.
- Optional parameter: `SMITH_PROBE_RECORD_LABEL` adds a label to the record's
  file name. `orca-clear-reset.outside-send.background-session.json` is the
  outside-send run against a session opened from agent view, which the Claude
  Code supervisor hosts and the terminal only displays; the `/clear` reset it
  too.

## Fresh context in a T3 Code thread

T3 Code is a desktop and web interface for coding agents
(https://github.com/pingdotgg/t3code); it runs Claude through the Claude Agent
SDK in its own chat threads, and its `t3 thread` command talks to the running
server.

- Script: `t3-fresh-context.live-eval.mjs`
- Record: `t3-fresh-context.json`
- Prerequisites: the T3 Code server running, `t3` on `PATH`, a Claude provider
  signed in, and a project added with `t3 project add «path»`.
- Replay: `SMITH_LIVE_CONTEXT_RESET_EVAL=1 SMITH_PROBE_T3_PROJECT=«project id» node evals/smith-ctx-claude/scripts/enforce-clear.sh/t3-fresh-context.live-eval.mjs`
- What it does: starts a thread with a random code word and asks for it back
  as the control; sends `/clear` with `t3 thread send` and asks again; then
  gives a second code word and tells the thread's own agent to call its
  `t3_thread_send` tool on the same thread with `freshContext` set to true and
  the question as the message.
- Passing output: the control recalls the code word, the answer after the
  command-line `/clear` is `UNKNOWN`, the agent has the send tool, the
  self-sent question arrives as a new turn, and its answer is `UNKNOWN`.
- Optional parameters: `SMITH_PROBE_T3_PROVIDER` (default `claudeAgent`),
  `SMITH_PROBE_T3_MODEL` (default `claude-haiku-5-5`),
  `SMITH_PROBE_T3_SELF_SEND_SETTLE_MS`.

## Sync between a chat thread and the Claude Code command line

Checks whether a chat thread in T3 Code or in Orca and `claude --resume` on
the command line share one conversation. Unlike the evals above, this one
records observations: its checks only confirm that the probe ran, and the
`observations` block states which directions carried over.

- Script: `chat-cli-sync.live-eval.mjs`
- Records: `chat-cli-sync.t3.json`, `chat-cli-sync.orca.json`
- Prerequisites: the host app running, a logged-in `claude` on `PATH`, and a
  folder the host already knows (a T3 Code project, or an Orca workspace).
- Replay, T3 Code:
  `SMITH_LIVE_CONTEXT_RESET_EVAL=1 SMITH_PROBE_SYNC_HOST=t3 SMITH_PROBE_SYNC_FOLDER=«project folder» node evals/smith-ctx-claude/scripts/enforce-clear.sh/chat-cli-sync.live-eval.mjs`
- Replay, Orca:
  `SMITH_LIVE_CONTEXT_RESET_EVAL=1 SMITH_PROBE_SYNC_HOST=orca SMITH_PROBE_SYNC_FOLDER=«workspace folder» SMITH_PROBE_ORCA_WORKTREE=«workspace selector» node evals/smith-ctx-claude/scripts/enforce-clear.sh/chat-cli-sync.live-eval.mjs`
- What it does: the chat is told a code word; the script finds the session
  file the chat wrote under the Claude Code configuration folder and resumes
  it with `claude -p --resume`, asking for the code word and adding a second
  one. For T3 Code it then reads the thread, asks the thread for the second
  code word while adding a third, and resumes from the command line once more
  to list every code word. For Orca it then searches Orca's session index for
  the second code word.
- Recorded result, T3 Code v0.1.9: the command line knows the chat's turns;
  the thread neither shows nor knows the command-line turn; after the thread's
  next turn the command-line turn is no longer part of the conversation the
  command line resumes.
- Recorded result, Orca 1.4.258: the command line knows the chat's turn, and
  the session index links the command-line turn to the same chat session.
- Manual part, Orca: the Orca command line cannot read or send to a chat tab.
  Type this in the chat tab after the script ran: "What is the second code
  word you were asked to remember? If you do not know, reply exactly
  UNKNOWN." Observed by hand on 2026-11-15; the Orca version at that moment
  was not read (1.4.256 earlier that night, 1.4.258 at the scripted run): the chat
  answered with the code word the command line had added; a later
  command-line resume still listed both code words; the chat tab drew a
  command-line turn, labelled "(Continued outside this chat)", only after a
  new message was sent from the tab, not on switching tabs or on resuming the
  session in a new tab.

## What a process in an Orca terminal knows about its terminal

Checks how a process started in an Orca terminal, such as a hook of a Claude
Code session, can learn that it runs there and which terminal is its own.

- Script: `orca-terminal-identity.live-eval.mjs`
- Record: `orca-terminal-identity.json`
- Prerequisites: Orca running, and a folder Orca already knows as a workspace.
- Replay: `SMITH_LIVE_CONTEXT_RESET_EVAL=1 SMITH_PROBE_ORCA_WORKTREE=path:«workspace folder» node evals/smith-ctx-claude/scripts/enforce-clear.sh/orca-terminal-identity.live-eval.mjs`
- What it does: creates a terminal whose startup command writes the names of
  its `ORCA_` variables, the values of `ORCA_TERMINAL_HANDLE`, `ORCA_TAB_ID`
  and `ORCA_PANE_KEY`, and the reply of `orca terminal show` without a handle,
  then closes the terminal. Values of the other variables are not read,
  because one of them is a token.
- Passing output: `ORCA_TERMINAL_HANDLE` equals the handle Orca returned when
  it created the terminal, `ORCA_TAB_ID` equals its tab, `ORCA_PANE_KEY`
  starts with that tab, and the variables the Orca-installed hook tests are
  present.
- Recorded observations, Orca 1.4.258: `orca terminal show` without a handle
  named the terminal that was active before, not the terminal that called it,
  so it cannot stand in for `ORCA_TERMINAL_HANDLE`. The script itself was run
  from a Claude Code background job attached in an Orca terminal, and its
  process had no `ORCA_TERMINAL_HANDLE`.
- Optional parameter: `SMITH_PROBE_ORCA_SETTLE_TIMEOUT_MS`.

## Conditions around a reset in an Orca terminal session

Measures what a reset design must know about a Claude Code session started
directly in an Orca terminal: what the session's Stop hook can see, whether
the permission mode survives `/clear`, and what `/clear` does when text is
already typed in the input box.

- Script: `orca-session-reset-conditions.live-eval.mjs`
- Hook fixture: `orca-report-hook-environment.sh`
- Record: `orca-session-reset-conditions.default-launch.json`
- Prerequisites: Orca running, a logged-in `claude` on `PATH`, a folder Orca
  knows as a workspace, and a folder Claude Code already trusts (a new folder
  shows a trust menu, which refuses sent input).
- Replay: `SMITH_LIVE_CONTEXT_RESET_EVAL=1 SMITH_PROBE_ORCA_WORKTREE=path:«workspace folder» SMITH_PROBE_SESSION_FOLDER=«trusted folder» node evals/smith-ctx-claude/scripts/enforce-clear.sh/orca-session-reset-conditions.live-eval.mjs`
- What it does: creates a terminal that starts Claude Code with a requested
  permission mode and a `--settings` file registering the hook fixture under
  `Stop`; the fixture writes the names of its `ORCA_` variables and the value
  of `ORCA_TERMINAL_HANDLE`. The script gives a code word, reads the
  permission mode from the screen, sends `/clear`, reads the mode again and
  asks for the code word. It then gives a second code word, types text
  without Enter, sends `/clear` on top of it, and asks again. The terminal is
  closed at the end.
- Passing output: the Stop hook's `ORCA_TERMINAL_HANDLE` is the session's own
  terminal, the plain `/clear` resets the session, and the permission mode
  shown is the same before and after the reset.
- Recorded observation, Orca 1.4.258 with Claude Code 2.1.325: `/clear` sent
  on top of half-typed text did not reset the session; Orca accepted the
  input, the session still recalled the code word, and the typed text was
  still on the screen. A reset sent this way must first deal with text in the
  input box.
- Not measured: a session started through a profile launcher
  (`SMITH_PROBE_CLAUDE_COMMAND` and `SMITH_PROBE_RECORD_NAME` exist for that
  run), and whether allowed tools survive the reset.
- Optional parameters: `SMITH_LIVE_CONTEXT_RESET_MODEL` (default `haiku`),
  `SMITH_PROBE_PERMISSION_MODE` (default `acceptEdits`),
  `SMITH_LIVE_CONTEXT_RESET_TURN_TIMEOUT_MS`.

## Which `claude` launch hosts the session in the terminal

With the `defaultToAgentsView` setting on, checks which ways of starting
`claude` in an Orca terminal make the terminal's own process host the
session. Such a process inherits the terminal's `ORCA_` variables; a session
opened from agent view runs under the Claude Code supervisor instead and has
none of them.

- Script: `orca-launch-variants.live-eval.mjs`
- Record: `orca-launch-variants.json`
- Prerequisites: Orca running, a logged-in `claude` on `PATH`, a folder Orca
  knows as a workspace, and a folder Claude Code already trusts.
- Replay: `SMITH_LIVE_CONTEXT_RESET_EVAL=1 SMITH_PROBE_ORCA_WORKTREE=path:«workspace folder» SMITH_PROBE_SESSION_FOLDER=«trusted folder» node evals/smith-ctx-claude/scripts/enforce-clear.sh/orca-launch-variants.live-eval.mjs`
- What it does: starts `claude` in a new terminal once with no argument and
  once each with only `--model`, only `--permission-mode` and only
  `--settings`; finds the `claude` process whose environment names that
  terminal, reads whether it has child processes, and closes the terminal. No
  prompt is sent.
- Passing output: every launch with an argument shows the session banner and
  its process has child processes.
- Recorded observation, Orca 1.4.258 with Claude Code 2.1.325 and
  `defaultToAgentsView` on: the launch with no argument had no child process.
  The official page (https://code.claude.com/docs/en/agent-view) documents
  only a prompt argument as the way to a regular session while the setting is
  on; the flags are measured here, not documented there.

## A fresh background session dispatched by a Stop hook

Checks a reset that types into no terminal: the Stop hook of a background
session starts a new background session with `claude --bg`, and the new
session, which has a fresh context, continues from a file.

- Script: `background-dispatch-fresh-session.live-eval.mjs`
- Hook fixture: `dispatch-background-session-on-stop.sh`
- Record: `background-dispatch-fresh-session.json`
- Prerequisites: Node.js, a logged-in `claude` on `PATH` with background
  sessions enabled, and a folder Claude Code already trusts.
- Replay: `SMITH_LIVE_CONTEXT_RESET_EVAL=1 SMITH_PROBE_SESSION_FOLDER=«trusted folder» node evals/smith-ctx-claude/scripts/enforce-clear.sh/background-dispatch-fresh-session.live-eval.mjs`
- What it does: starts a background session with a code word and a
  `--settings` file that registers the hook fixture under `Stop`. When that
  session's first turn ends, the fixture runs `claude --bg` with a prompt
  asking for the code word of the conversation and for a second code word
  written in a file. The script reads the new session's answer from its
  transcript, then stops and removes both sessions.
- Passing output: the hook dispatched a session with another id, and that
  session answered `UNKNOWN` for the conversation's code word and gave the
  code word from the file.
- Recorded observations, Claude Code 2.1.325: the hook ran inside a background
  job; a variable exported by the shell that started the first session did
  not reach its hook; the new session ran in the same folder; the first
  session stayed listed, in state `done`.
- Found while building it: `--add-dir` takes several values, so a prompt
  placed after it is read as one more folder and the session starts idle
  without a prompt; the fixture puts `--` before the prompt.
- Not measured here: the permission mode of the new session, and what the
  first session should do after the dispatch. A hook that comes from the
  user settings instead of `--settings` is measured in "Conditions of the
  automatic continuation" in `evals/smith-ctx-claude/scripts/enforce-clear.sh/README.md`.
- Optional parameters: `SMITH_LIVE_CONTEXT_RESET_MODEL` (default `haiku`),
  `SMITH_LIVE_CONTEXT_RESET_TURN_TIMEOUT_MS`,
  `SMITH_LIVE_CONTEXT_RESET_COMMAND_TIMEOUT_MS` (limit of one `claude` call).

## Integrity

`SHA256SUMS` lists the SHA-256 of each record. Check with
`shasum -a 256 -c SHA256SUMS` from this folder.
