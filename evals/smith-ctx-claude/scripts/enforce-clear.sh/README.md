# Live evals of the Stop hook `smith-ctx-claude/scripts/enforce-clear.sh`

Recorded results of the live evals that check what `enforce-clear.sh` relies on
and how its automatic continuation behaves. Each record holds the tool
versions, a timestamp and the pass or fail of every check; raw streams and
screens are not kept, because they carry local paths.

Every eval here drives a logged-in `claude` command and calls the Anthropic
API, so each is skipped unless `SMITH_LIVE_CONTEXT_RESET_EVAL=1` is set, and
none is part of `tools/test/run.sh`. `sh tools/eval/run.sh --list` lists them.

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
  in `smith-ctx-claude/references/auto-context-reset/spec.md` defines, so the last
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

## Integrity

`SHA256SUMS` lists the SHA-256 of each record. Check with
`shasum -a 256 -c SHA256SUMS` from this folder.
