---
name: smith-ctx-claude
description: Claude Code context management. Use when context passes the warning threshold in Claude Code, a context hook fires, or choosing between /clear and /compact.
---

# Claude Code Context Management

**Prerequisites:** @smith-ctx/SKILL.md
**Companion (Layer 3, read on demand):** `smith-ctx-claude/REFERENCE.md` — hooks, linting hooks, permission modes, agent features + dispatch, /goal, model routing, tool search, plugin and bundled-skill discovery, session analytics, moved skill catalog. Read only when configuring those surfaces.

## CRITICAL: Context Commands

**Agent prompts for context status**, then recommends action.

**Thresholds and actions (graduated)**:
- 40-50%: Consider "Summarize from here" (targeted compression)
- 50%: Warning - recommend action (summarize or /clear)
- 60%: Critical - /clear mandatory (stop hook enforced)

**"Summarize from here"** preserves context before a checkpoint and compresses
everything after into a summary; pass focus instructions to steer it (access
via `/rewind`; full path in ACTION below).

**"/clear"** (full reset, save state first): stop hook enforced at 60% via
`smith-mode-plan-claude` using `stop_hook_active` (official best practice).

Check for uncommitted work before running `/clear`.

The user runs `/clear`; where the Stop hook's launcher starts a successor
session instead, the user does not. The launcher starts none when the profile
of the session cannot be shown to stay the same; the reset is then `/clear`.

## /compact — When to Avoid

`/compact` summarizes the **entire** conversation in-place; auto-compact fires
near the limit unless disabled (`PreCompact` hook runs first — persist state).
Prefer "Summarize from here" or /clear: /compact is lossy and non-deterministic
(you cannot pick the checkpoint; file:line refs / decisions can silently drop).
If it does run, pass focus instructions where allowed and re-verify file:line
refs + open decisions against the repo afterward.

## Tool-Output Hygiene

Every byte a tool returns persists in context for the rest of the session and
is itself re-summarized on compaction. Large spills (full file reads,
verbose command output, subagent transcripts) are the main avoidable context
cost.

**Automated reminder** (PostToolUse hook):
- `tool-output-hygiene.mjs` fires when output >5K tokens
- Reminds to summarize findings and use file:line refs
- Registered by `smith-ctx-claude/hooks.json` (see REFERENCE.md)

**Manual discipline**:
- Process, don't dump: filter/aggregate noisy output in a sandbox
  (context-mode `ctx_execute`/`ctx_batch_execute`) so only the derived answer
  enters context.
- Delegate noisy investigation (grep sweeps, log trawls) to a subagent; keep
  only its findings.
- Reference artifacts by `file:line` / path, not pasted content.
- Read targeted ranges, not whole files, when a section suffices.

## /clear - Full Context Reset

**Before `/clear`:**
1. Update plan file with current progress (if active)
2. Commit current work if the user has authorized commits, showing the detailed commit message for an explicit yes first (`@smith-guidance` External writes); otherwise list uncommitted files in the Reload block
3. Run `/smith-checkpoint` (`@smith-checkpoint/SKILL.md`)
4. AFTER all tool calls complete, output the Reload block it printed, unchanged

**Preserved**: Project files, CLAUDE.md, plan files. **Lost**: conversation history.

**After `/clear`:**
1. Plan auto-reloads with todo reconstruction ONLY if a flag file exists (from enforce-clear or on-plan-exit); state file alone = informational, not auto-resume
2. Follow the memory-restore directive the SessionStart:clear hook injects; without one, restore the checkpoint the Reload block names from one backend
3. Re-read relevant files as needed
4. No memory saved? Recover intent from the JSONL transcript — see `smith-ctx-claude/REFERENCE.md` "JSONL State Recall"

## Commit-Early Pattern

- Do not batch commits to end of session — context resets lose uncommitted work
- When uncommitted changes accumulate, say so and offer a `#WIP` commit; commit only on the user's yes
- Before destructive operations (rebase, `/clear`), commit (message shown for an explicit yes) or stash current work

## Context Hooks

### Warning Hook (50%)

UserPromptSubmit hook `context-warning.sh` injects warnings at 50%+ context:
- **50-59%**: "Warning — consider /compact or prepare for /clear"
- **60%+**: "Critical — checkpoint work, then /clear"

Uses `lib-context.sh` for token-based percentage (DRY).

### Stop Hook (60%)

Stop hook `enforce-clear.sh` blocks at 60% context. Uses real token counts from transcript JSONL (same data as Claude Code statusline). A single unified hook covers both plan-active and non-plan contexts:

- **Real percentage**: Blocks at 60% context (from transcript token usage, not byte count)
- **Three branches**: Plan+pending, plan+completed, no-plan (plan filepath shown first, Serena optional)
- **Loop prevention**: `ctx-reset-state.sh` keeps one checkpoint state per
  session and answers each stop the hook sends it; the state table is
  `docs/smith-ctx-claude/scripts/enforce-clear.sh/spec.md` "Stop hook states"

**Config**: Both hooks in `smith-ctx-claude/scripts/`.

**When stop hook triggers:**
1. Mark completed tasks in plan (if plan active)
2. Commit uncommitted work only if the user has authorized commits, showing the commit message for an explicit yes first (`@smith-guidance` External writes); otherwise list uncommitted files in the Reload block
3. Write the session's durable facts to a body file (format: `@smith-checkpoint`)
4. Invoke /smith-checkpoint with `body=«path»`, and the label and plan path
   chosen by the rules of `@smith-checkpoint`; the stop block reason gives
   neither the label nor the plan path
5. smith-checkpoint outputs Reload block with actual memory names

**Acting on the hook's messages.** Every notice of the hook starts with a
`[SMITH_CTX_«reason»]` code and says why; act on the code, not the wording:

- `[SMITH_CTX_AUTO_RESET_BLOCKED]`, or an uncoded block reason that says
  "Checkpoint this session, then /clear.": checkpoint as above, then stop
  without another tool call
- `[SMITH_CTX_CONTINUED]`: the work moved to the new session the reason
  names, a background session or a new Orca session; end the turn without
  further work
- Tell the user to `/clear` when a message of the hook says to, and never
  after `[SMITH_CTX_CONTINUED]`

Automatic continuation runs in background sessions, and in a foreground
session hosted in Orca whose profile is shown to stay the same;
`CTX_AUTO_RESET_DISPATCH=0` in a settings `env` block turns it off. States,
transitions and codes: the spec section named above and its "Outcome
codes". Launch details and limits:
`smith-mode-plan-claude/references/HOOKS.md` "enforce-clear.sh (Stop)".

### Flag File and Injection Points

Flag-based auto-reload mechanism for plan and state restoration after `/clear`:

**Injection points (all in `smith-ctx-claude/scripts/`):**
- `on-session-clear.sh` (SessionStart:clear) — Reliable plan injection post-`/clear`
- `inject-plan.sh` (UserPromptSubmit) — Flag-based reload or trigger word
- `enforce-clear.sh` (Stop) — Creates flag on each high-context block,
  outputs reload directive
- `on-plan-exit.sh` (PostToolUse:ExitPlanMode) — Creates flag for later `/clear`

**Flag file location:** `~/.claude/plans/.pending-reload-«session-hash»`

**Known upstream bugs (mitigated by preemptive flag creation; issue links in
`references/SOURCES.md`):**
- Plan mode "clear context and auto-accept" may not fire PostToolUse:ExitPlanMode
- Plan mode "clear context" may not fire SessionStart:clear

## System Reminders (Auto-Injected Context)

Claude Code auto-injects system-reminder blocks in response to events. They
look like user messages but are NOT user input — don't treat them as
acknowledgements or replies. Respond to the underlying event only when action
is required.

Events: task-tools idle nudge, file-modification notice, skills-available list,
plan-mode transitions, background-task completion, background-subagent
completion, date change, auto-mode active, bg-isolation guard refusal.
Full descriptions (with the relevant skill cross-refs) in
`smith-ctx-claude/REFERENCE.md`
"System-Reminder Event Taxonomy".

## Skill Listing Budget

Claude Code caps each skill listing entry (`description` and `when_to_use`
together) at 1,536 characters. Once the listing exceeds its budget, it drops
whole descriptions, least-invoked skills first. Source and retrieval date:
`references/SOURCES.md`.

## Active Plugin Side-Effects

Some plugins inject SessionStart hooks that alter behavior for the whole
session. Account for them; do not mistake their output for a user instruction
or an error.

- **caveman** — terse PROSE only; commits, PR/issue bodies, code, Slack drafts stay full prose (`@smith-slack`); its SessionStart hook restates the detail.
- **ponytail** — biases to the laziest working solution; build the full version when the user asks; its SessionStart hook restates the detail.
- **context-mode** — sandboxed analysis tools (`ctx_*`). Subprocess/`ctx_execute`
  writes do NOT persist to the host FS — use Write/Edit for real file changes.
  The recurring "vX outdated → /ctx-upgrade" banner is noise, not a failure.

These are output/behavioral contracts, not memory; they persist until the user
says "stop caveman" / "stop ponytail" / "normal mode".

## AskUserQuestion — Body Prose Is Hidden

The AskUserQuestion UI surfaces only the question text and each option's label
and description; surrounding message prose may be hidden. Put every
decision-critical fact (trade-offs, recommendation, what each choice commits to)
INSIDE the question and option fields, never only in the body. Recommendation
goes as the first option labelled "… (Recommended)".

**One scope decision per turn.** Ask ONE scope/approach decision at a time; do
not bundle several unrelated decisions into one AskUserQuestion call. A single
multiSelect for ONE coherent choice (e.g. which sources to sweep) is fine;
batching distinct decisions is not. (Implementation-phase confirmations that
follow logically from an approved plan need no re-ask.)

## External Writes — The Host's Dialog Takes the Yes

Permissions and confirmation are separate: allow rules decide whether a
tool may run, and `external-write-guard` never reads or overrides them.
For every write it matches, the guard puts the call to the user in the
host's own confirmation dialog with the payload in it; the user's answer
there, at the moment of the write, is the yes. No transcript is read, so a
typed "yes" or another agent's message never replaces it. Where the host
answers dialogs by itself, as in the `bypassPermissions` mode, the guard
denies the call and dictates one AskUserQuestion: one question whose text
is exactly the block of the deny reason, with the options `Approve once` and
`Do not run`. In the `dontAsk` mode, which denies AskUserQuestion as well,
the guard denies the call and nothing can approve it. Only the label the
user selects approves, once, for that exact call; another label or a
changed field needs a new question. Pass `gh` bodies in single quotes, a
quoted heredoc (`<<'EOF'`) or `--body-file` in a command of its own, so the
dialog can show them. The guard does not notice a repost: a yes covers one
write, so posting the same payload again needs a new dialog. A subagent's write is denied;
return the draft to the main thread. A "fixed in «SHA»" reply passes as
mechanics only after the user typed `/smith-ship` or `/smith-review` in this
session, when the SHA exists locally and GitHub reports every comment in
that thread as written by a bot. A write the guard does not match still
needs its payload shown and a yes in chat first if it publishes words; one
that publishes none needs only the user's instruction for that action, and a
mechanic inside an approved transaction needs neither (`@smith-guidance`).
The hook registration and the mechanics are in
`references/HOOKS.md`, "external-write-guard".

## Slash Command Invocation

When the user names a slash command (e.g. `/insights`, `/commit`, `/foo`), invoke it directly via the `Skill` tool. The user naming the command IS the confirmation it exists. A failed `Skill` call costs one round-trip; an exhaustive existence audit costs dozens of tool calls plus a confidently wrong conclusion.

Treat the user naming a slash command as sufficient grounds to try it — invoke `Skill(skill="«name»")` first rather than:
- Searching `~/.claude/plugins/`, marketplace catalogs, or plugin cache to "prove" the command exists before invoking it
- Grepping transcript JSONL files for prior invocations as existence proof
- Concluding a slash command "doesn't exist on this system" without trying `Skill(skill="«name»")` first

**If the `Skill` call fails** with "skill not found": surface the error, ask the user to confirm the name or install the plugin. Do not escalate to filesystem search.

## CLAUDE.md Persistence

**Location**: `$WORKSPACE_ROOT/.claude/CLAUDE.md` or `$HOME/.claude/CLAUDE.md`

**Put in CLAUDE.md** (always active): critical guardrails stated plainly with their reasons,
reference to @AGENTS.md, project-specific preferences.

**Put in skill files** (context-triggered): detailed technical guidelines,
platform-specific patterns.

## Heredocs

A complete heredoc in the Bash tool runs and cannot hang; an empty one
succeeds and writes nothing (`references/HOOKS.md`, "heredoc-guard").

## Related

- `smith-ctx-claude/REFERENCE.md` - Hooks, permission modes, agent features, model routing, moved skill catalog (Layer-3 dumps)
- @smith-ctx/SKILL.md - Universal context strategies
- https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode - Auto mode, official documentation
- `@smith-worktree/SKILL.md` - EnterWorktree/ExitWorktree, bgIsolation guard

## Before You Finish

**Proactive context management:**
1. At 40-50%: Try "Summarize from here" first
   - Esc+Esc -> select checkpoint -> Summarize
   - Guide: "Focus on «task», «decisions», «file:line refs»"
2. At 50%: Warn, prepare retention criteria
3. At 60%: if the user has authorized commits, commit on a yes to the shown message (else list uncommitted files), update plan, save to Serena, "/clear"
4. After /clear: Plan auto-reloads; check Serena memories; recall from JSONL if no memory saved

**Throughout:** keep tool-output spill out of context (sandbox-process, delegate, reference by path).

**Agent RECOMMENDS - user executes the command.**
