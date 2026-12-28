# smith-ctx-claude — Reference (Layer 3)

<metadata>

- **Read when**: Configuring hooks, permission modes, agents, model routing, or
  plugins in Claude Code. Read on demand — NOT auto-loaded with
  `smith-ctx-claude/SKILL.md`.
- **Parent**: `@smith-ctx-claude/SKILL.md` (context-management core)

</metadata>

These are reference dumps split out of the parent SKILL.md to keep it under
the SKILL.md token ceiling. Nothing here is needed for routine context
management; read the section you need and unload it.

## Recommended Linting Hooks

**PostToolUse auto-format** — runs formatter after every Edit/Write (strongest enforcement, zero friction):

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [{
          "type": "command",
          "command": "input=$(cat) && file=$(printf '%s' \"$input\" | jq -r '.tool_input.file_path // empty') && [ -n \"$file\" ] && { case \"$file\" in *.py) ruff format \"$file\" 2>/dev/null;; *.ts|*.tsx|*.js|*.jsx) npx prettier --write \"$file\" 2>/dev/null;; esac; } || true",
          "timeout": 10
        }]
      }
    ]
  }
}
```

**Prerequisites**: Requires `jq` for JSON parsing (`brew install jq` / `apt install jq`). The `2>/dev/null` and `|| true` suppress errors for non-matching file types; remove them when debugging hook setup.

**Timeout unit**: All hook timeouts are in **seconds** (10 = 10s, default 600s for command hooks).

**Adapt per project**: Replace `ruff format`/`prettier` with project's formatter. Add to project-level `.claude/settings.json`.

**Why not just instructions?** Research shows agents treat "always run lint" as suggestions. PostToolUse hooks are invisible and automatic — the strongest enforcement layer. See [Anthropic best practices](https://www.anthropic.com/engineering/claude-code-best-practices) and [claude-format-hook](https://github.com/ryanlewis/claude-format-hook).

### Tool Output Hygiene Hook

**PostToolUse context reminder** — injects reminder when tool output >5K tokens:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "hooks": [{
          "type": "command",
          "command": "node \"«smith folder»/smith-ctx-claude/scripts/tool-output-hygiene.mjs\""
        }]
      }
    ]
  }
}
```

**Triggers**: any tool call whose `tool_response` is present; for `Bash` the
size estimate covers `stdout`+`stderr`, for every other tool it covers the
whole `tool_response` object serialized to JSON (a rough proxy, not an exact
token count — good enough to catch a large Read/Grep/WebFetch result).

**Action**: Injects reminder as `additionalContext` (and `systemMessage`)
suggesting to summarize findings and use file:line references instead of
keeping full output in context.

**Registration**: `smith-ctx-claude/hooks.json`
(`references/HOOKS.md` "Registration"). Self-check:
`tests/smith-ctx-claude/scripts/tool-output-hygiene.sh` (run via
`tools/test/run.sh`).

## Hooks Reference

**Hook events** (4 handler types: command, http, prompt, agent):

**Tool lifecycle:**
- PreToolUse — before tool runs; exit 2 = reject
- PostToolUse — after tool succeeds; format, validate
- PostToolUseFailure — after tool fails; recovery

**Session lifecycle:**
- SessionStart — session begins; init, context inject
- SessionEnd — session ends; final cleanup
- Stop — agent finished responding (fires every turn); save state / enforce limits (smith gates at 60% in the handler)
- UserPromptSubmit — user sends message; transform
- InstructionsLoaded — CLAUDE.md/skills loaded
- PreCompact — before context compaction

**Multi-agent:**
- SubagentStart/SubagentStop — subagent lifecycle
- TeammateIdle — teammate awaits task; quality gate
- TaskCompleted — shared task done; exit 2 = reject

**Infrastructure:**
- WorktreeCreate/WorktreeRemove — worktree lifecycle
- Notification — system notification
- PermissionRequest — permission prompt
- ConfigChange — settings.json changed

**Handler types:**
- command — shell script; event JSON on stdin; exit 0=allow, 2=reject
- http — HTTP POST to endpoint; event JSON as body
- prompt — sends text to Claude model (Haiku default)
- agent — spawns subagent with prompt + event JSON

**Config:** `.claude/settings.json` (project) or
`~/.claude/settings.json` (global). Project overrides
global. Matchers filter by tool name. Timeout: command handlers default 600s;
prompt/agent handlers default to shorter limits (values vary by version —
check current docs).

**Reliability caveat — multiple PreToolUse hooks on one tool:** when more than
one PreToolUse hook matches the same tool, an `updatedInput` (and by extension
the permission-decision) response from one hook can be dropped rather than
applied — see anthropics/claude-code [#15897](https://github.com/anthropics/claude-code/issues/15897)
(closed). Don't rely on stacked PreToolUse hooks cooperating on the same
tool's input; consolidate the logic into a single hook when the decision must
stick.

**Matching MCP tools:** MCP server tools appear as regular tools in the tool
events (`PreToolUse`, `PostToolUse`, `PostToolUseFailure`, `PermissionRequest`,
`PermissionDenied`), named `mcp__«server»__«tool»`. Match them by name like any
tool; append `.*` to the server prefix (`mcp__«server»__.*`) to match every tool
from one server.

**Narrower than `matcher` — the `if` field:** set `if` on an individual hook
handler to filter on tool name AND arguments together using
[permission-rule syntax](https://code.claude.com/docs/en/permissions) — e.g.
`"Bash(git *)"` fires only for `git` subcommands, `"Edit(*.ts)"` only for
TypeScript edits.

Cross-ref: `@smith-mode-plan-claude/SKILL.md` for plan-specific hooks.

## Permission Modes

**6 permission modes** (`permissions.defaultMode` in settings):
- `default` — approve each tool call individually
- `acceptEdits` — auto-approves file edits/writes + common filesystem Bash (mkdir, touch, rm, mv, cp, sed) inside the working directory; other Bash still prompts
- `plan` — read-only; agent plans but cannot execute
- `auto` — classifier auto-handles prompts; safe runs uninterrupted, destructive routes to classifier deny. Built-in starting mode from v2.1.283; available on all plans, with a supported model (Opus 4.6+, Sonnet 4.6+, Haiku 5.5 or a Fable model on the Anthropic API; newer ones on Bedrock, Agent Platform and Foundry); administrators can turn it off with `permissions.disableAutoMode`. `defaultMode: "auto"` is honored only in `~/.claude/settings.json` (ignored in `.claude/settings.json` and `.claude/settings.local.json`). Source: https://code.claude.com/docs/en/permission-modes.md.
- `dontAsk` — auto-denies prompts; only pre-approved `allow` rules + read-only Bash execute
- `bypassPermissions` — `--dangerously-skip-permissions` flag; skips all checks including protected paths

**Note:** "Yes, don't ask again" is a per-tool approval behavior (remembered per directory/command), not a global mode. Permission rules (`allow`/`ask`/`deny`) are evaluated deny-first.

**When to use:**
- `plan` for research, architecture review
- `acceptEdits` for trusted execution (tests green)
- `auto` for long autonomous tasks where the classifier's deny on destructive actions is acceptable
- `default` for unfamiliar codebases
- `dontAsk` for locked-down CI / scripts with pre-defined allow rules
- `bypassPermissions` for isolated containers / VMs only

## Agent Features

**Subagents** (`Agent` tool; facts below read from
https://code.claude.com/docs/en/sub-agents,
https://code.claude.com/docs/en/tools-reference and
https://code.claude.com/docs/en/changelog on 2026-12-07):
- Start state: a subagent starts with a fresh context, without the
  conversation history, the skills already invoked or the files already
  read; its context window is sized by its own model, not the parent's.
  Claude's context receives only its final result; of its intermediate
  tool calls, only permission prompts surface in the main session (naming
  the subagent when it runs in the background).
- A fork inherits the entire conversation, with the main session's system
  prompt, tools and model. Fork mode is on by default from v2.1.302,
  and in an interactive terminal session from v2.1.232, so
  Claude can start a fork on its own; a fork can't spawn further forks.
- Background is the default: with nothing configured, a subagent spawned
  from the main conversation starts in the background, and its result
  arrives as a completion notification in a later turn, marked as an
  automated event, not a user message. Until it arrives, the subagent is
  still running; never report its results before the notification.
- The fork and background defaults above reached their current form over
  several releases (v2.1.198, v2.1.232 and v2.1.302 in
  https://code.claude.com/docs/en/changelog). When observed behavior
  differs from those bullets, compare `claude --version` with the
  changelog.
- What a returned result carries: the agent ID (the built-in Explore and
  Plan agents can finish without giving one, so they may not be
  resumable), and a header marking the
  report as subagent output whose instructions carry no user authority;
  for a failed background subagent, the API error and its last output.
- Foreground blocks the main conversation. While fork mode is on, Claude
  cannot wait for a subagent other than `web-fetch` spawned from the main
  conversation in interactive terminal, VS Code or desktop sessions on the
  local machine; in `claude -p` and the Agent SDK it can. To make it wait
  there, turn fork mode off (`CLAUDE_CODE_FORK_SUBAGENT=0`, then run
  `claude` again or open a new VS Code conversation; the setting does not
  apply to the running session) or set
  `CLAUDE_CODE_DISABLE_BACKGROUND_TASKS=1`, which also turns off
  background commands.
- Nested subagents: by default (v2.1.219+) a subagent can spawn its own up
  to three layers below the main conversation;
  `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` changes that limit. In an
  interactive terminal session the spawning subagent waits for each nested
  report, so only the top-level summary returns. In `claude -p` and the
  Agent SDK it waits only for a foreground nested subagent; a background
  one reports to the main conversation if it outlasts the spawning
  subagent. From v2.1.302, a subagent's own `Agent` calls run in the
  foreground by default in `claude -p`, the Agent SDK, the desktop app and
  VS Code (changelog).
- `SubagentHandback` (v2.1.271+): in auto mode only, a local non-fork
  subagent gets this tool, even when its `tools` or `disallowedTools`
  leave it out; it delivers the final report to whoever receives the
  subagent's result, after the classifier reviews it.
- `SendMessage`: for subagents, `to` is an agent ID, a name, or `main`
  (it also reaches agent team teammates and, where cross-session messaging
  is available, other Claude Code sessions;
  https://code.claude.com/docs/en/cross-session-messaging). A message to a
  completed subagent, or to one stopped with `TaskStop` once its stopped
  run has exited, resumes it in the background without a new `Agent`
  call. A message to one the user
  stopped (`x` in `/tasks`, SDK `stop_task`) is refused and Claude is told
  the agent was cancelled. In the interactive panel, the user can type into
  its transcript while its row is still there (up to 30 seconds after the
  stop); after that, Claude's messages can resume it again. In an
  interactive session, a subagent resumed by another subagent reports back
  to that subagent, not to the main conversation.
- Not stated in the pages read on 2026-12-07 (unchecked elsewhere): whether a resumed subagent sends a second
  completion notification, and whether a background subagent's plain
  final text is its report outside auto mode. So tell the subagent how to
  deliver: in auto mode, a local non-fork subagent sends its whole report
  through `SubagentHandback`; any other subagent puts its whole report in
  its final message.
- `isolation: "worktree"` for repo isolation; `model` overrides the model
  per subagent.

**Custom agents** (`/agents` or `.claude/agents/*.md`):
- Frontmatter: model, tools, permissions, memory
- Loaded via `subagent_type` parameter
- Project-scoped or user-scoped (`~/.claude/agents/`)

**Agent Teams** (experimental):
- Enable: `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`
- Team lead + teammates, independent context each
- `SendMessage` for inter-agent communication
- Shared task list with dependency tracking

**Agent View (`claude agents`)** (research preview, v2.1.139+):
- One screen for background sessions: dispatch, peek (`Space`), attach (`→`/`Enter`), detach (`←`)
- States: Working / Needs input / Idle / Completed / Failed / Stopped
- Dispatch from shell: `claude --bg "<prompt>"`, with `--agent`, `--name`, `--model`, `--permission-mode`
- Background a current session: `/background` or `/bg`
- Shell-side mgmt: `claude attach`, `claude logs`, `claude stop`, `claude respawn`, `claude rm`
- `claude agents --json` — print live sessions as JSON (pid, cwd, kind, sessionId, name, status, startedAt)
- `claude agents --cwd <path>` — filter by project (v2.1.141+)
- Background sessions auto-isolate edits via worktree under `.claude/worktrees/` (see `@smith-worktree/SKILL.md`)
- Disable via `disableAgentView: true` or `CLAUDE_CODE_DISABLE_AGENT_VIEW`

## Agent Dispatch Protocol

**Default: work in parent context.** Escalate to subagent when:
- Research needs >2 sequential search/read operations on unknown paths
- Exploration breadth exceeds current task scope (broad audit, multi-file comparison)
- Work is parallelizable across independent axes (e.g., review Standards + Content simultaneously)

**Dispatch sizing:**
- Single lookup or known-path read: parent context, no dispatch
- 2-5 reads on a known path: parent context
- Broad exploration (unknown path, >5 reads expected): subagent with `"quick"` breadth by default
- Multi-axis validation: parallel subagents or Agent Team, one axis per agent

**Handoff compaction (dispatching or returning results):**
- Reference artifacts by path/URL, not content (target: 200-500 tokens per handoff)
- Include: goal, relevant file:line refs, decisions already made, suggested skills for next step
- Exclude: verbose tool output, failed exploration paths, full file contents
- Pattern: `Completed: [what]. Key refs: [paths]. Next: [goal]. Budget: [constraint].`

**Explore subagent breadth:**
- `"quick"` (default): single-target lookup, one grep, one file read
- `"medium"`: comparison across 2-5 files, pattern matching
- `"very thorough"`: codebase-wide audit, architecture survey — reserve for genuine unknowns

**Reaching the User:**
- A Claude Code subagent has no `AskUserQuestion`; work that may need the
  user stays in the main conversation or goes to a delegate that can reach
  the user.

## /goal — Autonomous Completion Conditions

`/goal <condition>` (v2.1.139+) sets a session-scoped completion condition. After each turn a small fast model (defaults to Haiku) checks whether the condition holds. "No" feeds the reason back as guidance and starts another turn; "yes" clears the goal. Persistent autonomous work without per-turn prompting.

Distinguish from `/loop` and Stop hooks:
- `/goal` — fires after every turn; session-scoped; condition typed once; clears when met
- `/loop` — fires on an interval; session-scoped; re-runs a prompt (see `@smith-automation/SKILL.md`)
- Stop hook — fires after every turn; settings-scoped; deterministic script or model-prompt

**Write conditions Claude's output can demonstrate** — the evaluator reads the conversation, doesn't run tools or read files. Good: "all tests in test/auth pass and lint exits 0". Bad: "the API is well-designed".

**Bound runtime** with a turn/time clause inside the condition (e.g. "or stop after 20 turns"). One goal active per session; `/goal clear` (aliases: `stop`/`off`/`reset`/`none`/`cancel`) cancels; `/clear` also clears. An active goal is restored on `--resume`/`--continue`; turn count, timer, and token baseline reset on resume.

Requires accepted trust dialog; unavailable when `disableAllHooks` or `allowManagedHooksOnly` is set. Non-interactive: `claude -p "/goal ..."`.

## Model Routing

**Model selection guidance:**
- Opus — orchestration, complex reasoning
- Sonnet — focused subagents, code generation
- Haiku — quick lookups, classification

**Commands:**
- `/model` — switch model mid-session
- `/fast` — fast mode toggle; uses the latest **Opus** tier with faster output, NOT a smaller model (distinct from `ANTHROPIC_SMALL_FAST_MODEL`, the Haiku background model)
- `model` param on Agent tool — per-subagent
- `opusplan` alias — Opus for planning

**Cost-aware patterns:**
- Orchestrator (Opus) spawns workers (Sonnet)
- Haiku for repetitive/mechanical subtasks
- Match model to task complexity, not habit

## Model Safeguard Fallback

A request flagged by the model safeguard is re-run on a fallback model for its
category, and the transcript shows a notice. It is not a permission denial.

- Observed, not documented: the transcript records the swap as a `system`
  entry with `subtype: model_refusal_fallback`, an `apiRefusalCategory` and a
  `fallbackModel`.
- The session continues on the fallback model until `/model` returns to the
  original one. Say in the reply, when it happens, that this and later turns
  are from the fallback model: `Assisted-by:` trailers name the model that ran.
- Recovery order: state the fallback; finish or park the current step with the
  safe tool; let the user decide whether to switch back with `/model`. Pressing
  Esc twice or `/rewind` steps back to a checkpoint before the flagged turn, to
  take a different approach. A fallback does not permit continuing the flagged
  approach on the other model.

## Tool Search Tool

Substantial token reduction (vendor-cited ~85%) — tools loaded on-demand, not upfront.

- Rely on Tool Search for documentation
- Use specific tool names for better retrieval
- Don't request full tool documentation dumps

## Skills Directory Integration

**Primary method (plugin):**

```bash
claude plugin marketplace add tianjianjiang/smith
claude plugin install smith@smith
```

Claude Code offers the skills of the plugin `smith` as `smith:«name»`, for
example `smith:ship`, through the links in `skills/`; `smith:smith-ship` and
`/smith-ship` also run a skill while no other command has that name. The steps
for a profile that installed an earlier way are in `references/HOOKS.md`,
"Registration".

**Alternative**: `claude --add-dir /path/to/skills-repo` for
cross-repo sharing (see `@smith-tools/SKILL.md` for details).

**Invoking a skill.** When a trigger fires, invoke the skill via the Skill tool
— that loads its SKILL.md for you. Read a SKILL.md by hand only to quote or
edit it, never as a substitute for invoking.

**Instruction files.** `@smith-skills/SKILL.md` "Skill Loading Mechanics".

**Guard hooks.** `branch-guard` and `worktree-dirty-guard` are PreToolUse
guards registered by `smith-ctx-claude/hooks.json` (`references/HOOKS.md`). Rules: `@smith-git/SKILL.md` and `@smith-worktree/SKILL.md`.

**Checkpoint prerequisites.** MCP servers, the reload-flag hook and cloud
runs: `@smith-checkpoint/SKILL.md` "Runtime prerequisites".

## Claude Code Features

**Unique capabilities:**
- Web search for current information
- Browser automation for testing
- MCP server integration (including Serena)
- Up to 1M token context window (model-dependent)
- Tool Search for on-demand tool loading

## Plugin and Bundled Skill Discovery

**Bundled skill:**
- `/code-review` - review of the current branch's changes, committed or not,
  or another target such as a pull request, at an effort level (`low` to
  `max`; `ultra` runs the cloud ultrareview, or a local review where
  ultrareview is unavailable); https://code.claude.com/docs/en/code-review-local

**Available plugin commands:**
- `/commit` - Auto-commit with message generation (commits before the message
  is shown; user-typed only, never an agent's substitute for a yes)
- `/commit-push-pr` - Full PR workflow (not recommended: publishes the commit
  message and PR text unseen; use `/smith-ship`)
- `/clean_gone` - Branch cleanup

**Check installed plugins:** `/plugins` or `cat ~/.claude/plugins/installed_plugins.json`

**Official marketplace:** `anthropics/claude-plugins-official`

## Session-Analytics Surfaces

Two complementary tools for analyzing this Claude Code instance:

- **`/insights`** — Anthropic-side qualitative report (workflow patterns, friction categories, suggestions). ~5-week window. Saves an HTML report under `~/.claude/usage-data/`. Best for "what's slowing me down" / "what should I codify next." Don't search the filesystem to verify it exists — just invoke it (see parent SKILL.md "Slash Command Invocation").
- **`session-report:session-report`** (bundled plugin) — Quantitative report (tokens, cache hits, subagent costs, top prompts) from `~/.claude/projects/*.jsonl`. Default 7-day window; configurable via `--since`. Best for "where are the tokens going" / "which prompts are most expensive."

`/insights` answers WHY; `session-report` answers HOW MUCH. Pair them when reshaping the smith-skills backlog (see `mem:backlog_smith_skills_2026_05_21_post_session_report`).

## Curated Skill Catalog (moved from AGENTS.md `<available_skills>`)

The live skill list is injected by the harness every session. This is the
curated, categorized catalog kept for reference (descriptions used to seed
frontmatter / triggers).

```xml
<available_skills>
<!-- Core (always load) -->
<skill name="smith-principles" description="DRY, KISS, YAGNI, SOLID principles">@smith-principles/SKILL.md</skill>
<skill name="smith-standards" description="Universal coding standards">@smith-standards/SKILL.md</skill>
<skill name="smith-guidance" description="AI agent behavior patterns">@smith-guidance/SKILL.md</skill>
<skill name="smith-ctx" description="Context management, proactive recommendations">@smith-ctx/SKILL.md</skill>
<skill name="smith-axiom-identifier" description="Reference format, locators, hash-verified anchors and pointers, and their check">@smith-axiom-identifier/SKILL.md</skill>
<skill name="smith-axiom-objective" description="Objective specification of a process and the stopping rule of a loop">@smith-axiom-objective/SKILL.md</skill>
<skill name="smith-removal" description="Irreversible and shared-state actions">@smith-removal/SKILL.md</skill>

<!-- Context (platform-specific) -->
<skill name="smith-ctx-claude" description="Claude Code context, hooks, permissions, agents, model routing">`@smith-ctx-claude/SKILL.md`</skill>
<skill name="smith-ctx-pi" description="Pi coding agent guards and context management. Use when running in pi, or when installing or changing a pi extension that enforces a smith rule.">`@smith-ctx-pi/SKILL.md`</skill>
<skill name="smith-ctx-orca" description="Successor session for a context reset in an Orca host. Use when a context reset is suggested or done in a session hosted in Orca, or when a fresh agent must continue the work of this session in the current Orca worktree.">`@smith-ctx-orca/SKILL.md`</skill>
<skill name="smith-settings" description="settings.json scope/precedence + convention-validator hook recipe">`@smith-settings/SKILL.md`</skill>
<skill name="smith-serena" description="Serena MCP integration">`@smith-serena/SKILL.md`</skill>
<skill name="smith-bm" description="Basic-Memory notes store">`@smith-bm/SKILL.md`</skill>

<!-- Reasoning -->
<skill name="smith-analysis" description="Problem decomposition, Polya method">`@smith-analysis/SKILL.md`</skill>
<skill name="smith-clarity" description="Cognitive traps, logic fallacies">`@smith-clarity/SKILL.md`</skill>
<skill name="smith-design" description="SOLID principles, architecture">`@smith-design/SKILL.md`</skill>
<skill name="smith-validation" description="Whether a problem is real, hypothesis testing, adversarial verification of findings, debugging">`@smith-validation/SKILL.md`</skill>
<skill name="smith-postmortem" description="Incident postmortem methodology">`@smith-postmortem/SKILL.md`</skill>
<skill name="smith-dialectic" description="Socratic plan interview against project docs and code">`@smith-dialectic/SKILL.md`</skill>

<!-- Testing -->
<skill name="smith-tests" description="Testing standards, TDD workflow">`@smith-tests/SKILL.md`</skill>
<skill name="smith-maintainability" description="Shared rules for deterministic maintainability signals: evidence levels, size, block versus warn, placement by cost">`@smith-maintainability/SKILL.md`</skill>
<skill name="smith-szz" description="Rework census: share of commits a later fix rewrites (the SZZ algorithm of Śliwerski, Zimmermann and Zeller)">`@smith-szz/SKILL.md`</skill>
<skill name="smith-playwright" description="Playwright testing, proactive failure monitoring">`@smith-playwright/SKILL.md`</skill>
<skill name="smith-mcp-browser" description="Browser MCP reliability: drive the operator's chosen browser through each server's documented option">`@smith-mcp-browser/SKILL.md`</skill>

<!-- Languages -->
<skill name="smith-python" description="Python patterns and testing">`@smith-python/SKILL.md`</skill>
<skill name="smith-typescript" description="TypeScript patterns">`@smith-typescript/SKILL.md`</skill>
<skill name="smith-nuxt" description="Nuxt.js framework">`@smith-nuxt/SKILL.md`</skill>

<!-- Git/GitHub -->
<skill name="smith-git" description="Git commits, merges, rebases, worktrees">`@smith-git/SKILL.md`</skill>
<skill name="smith-worktree" description="Claude Code worktree tools: EnterWorktree/ExitWorktree, bgIsolation, baseRef, squash-merge sync">`@smith-worktree/SKILL.md`</skill>
<skill name="smith-gh-pr" description="PR creation, review, automated monitoring">`@smith-gh-pr/SKILL.md`</skill>
<skill name="smith-gh-cli" description="GitHub CLI usage">`@smith-gh-cli/SKILL.md`</skill>
<skill name="smith-style" description="Commit messages and branch naming conventions">`@smith-style/SKILL.md`</skill>

<!-- Workflow -->
<skill name="smith-mode-plan" description="Plan tracking protocol (portable)">`@smith-mode-plan/SKILL.md`</skill>
<skill name="smith-mode-plan-claude" description="Plan automation (Claude Code hooks)">`@smith-mode-plan-claude/SKILL.md`</skill>
<skill name="smith-sdlc" description="AI-native software development lifecycle artifact chain: intent.md, spec.md (Easy Approach to Requirements Syntax plus Given-When-Then), design.md (Architecture Decision Record log), plan.md, evals-on-config, maintain loop">`@smith-sdlc/SKILL.md`</skill>
<skill name="smith-automation" description="Claude Code automation primitives: /loop, ScheduleWakeup, Monitor, /schedule + decision matrix">`@smith-automation/SKILL.md`</skill>
<skill name="smith-subagents" description="Subagent spawning + return discipline: read-only default, findings-not-actions, verify returns, reconcile vs live state">`@smith-subagents/SKILL.md`</skill>

<!-- Communication -->
<skill name="smith-slack" description="Slack drafting discipline: pre-send gate (draft-not-send, attribution footnote, evidence URLs, no formatting, confirm-before-send)">`@smith-slack/SKILL.md`</skill>
<skill name="smith-illocution" description="Writing messages for a reader. Use when drafting a message for the user to send, reporting to the user, or reporting from an asynchronous, background or agent run whose readers see message text only.">`@smith-illocution/SKILL.md`</skill>

<!-- Other -->
<skill name="smith-prompts" description="Prompt engineering">`@smith-prompts/SKILL.md`</skill>
<skill name="smith-xml" description="XML tag patterns for AI">`@smith-xml/SKILL.md`</skill>
<skill name="smith-placeholder" description="Documentation placeholders">`@smith-placeholder/SKILL.md`</skill>
<skill name="smith-tools" description="Development tools, MCP lifecycle">`@smith-tools/SKILL.md`</skill>
<skill name="smith-dev" description="Development workflow">`@smith-dev/SKILL.md`</skill>
<skill name="smith-ide" description="IDE configuration">`@smith-ide/SKILL.md`</skill>
<skill name="smith-research" description="Research methodology">`@smith-research/SKILL.md`</skill>
<skill name="smith-skills" description="Skill authoring">`@smith-skills/SKILL.md`</skill>

<!-- Commands (invoke with /name; also auto-trigger on task match) -->
<skill name="smith-ship" description="/smith-ship — review-to-convergence then atomic commit, push, PR, address review, squash-merge, ff-only sync, cleanup">`@smith-ship/SKILL.md`</skill>
<skill name="smith-review" description="/smith-review — multi-round local worktree review until convergence (no shipping)">`@smith-review/SKILL.md`</skill>
<skill name="smith-review-claude" description="Claude Code review tools, receipt entries and effort for the review loop. Use when running /smith-review in Claude Code, or writing its review receipt there.">`@smith-review-claude/SKILL.md`</skill>
<skill name="smith-preflight" description="/smith-preflight — gate the current change against the invariants; PASS, FAIL, SKIP or N/A per check plus a GO or NO-GO verdict">`@smith-preflight/SKILL.md`</skill>
<skill name="smith-checkpoint" description="/smith-checkpoint — save session state to all 3 memory systems in their formats">`@smith-checkpoint/SKILL.md`</skill>
<skill name="smith-recon" description="/smith-recon — guided, bounded multi-source investigation; asks sources, cross-verifies, evidence-linked brief">`@smith-recon/SKILL.md`</skill>
<skill name="smith-tickets" description="/smith-tickets — create Jira tickets by convention (Job Story, Japanese desc, correct parent Epic)">`@smith-tickets/SKILL.md`</skill>
</available_skills>
```

## JSONL State Recall (moved from SKILL.md `/clear` section)

**JSONL state recall (recovery when no memory was saved):** the transcript is
preserved at `~/.claude/projects/«project-slug»/*.jsonl` and survives /clear
and compaction. Prior user prompts, decisions, and errors are recoverable from
it — `ctx_search(sort: "timeline")` indexes it, or grep the JSONL directly.
Use this to reconstruct intent before asking the user to repeat themselves.

## System-Reminder Event Taxonomy (moved from SKILL.md)

Full descriptions of the auto-injected system-reminder events. The parent
SKILL.md keeps only the compact list of event names plus the core rule
(system-reminders are not user input; respond only when action is required).

- **Task tools idle nudge** — `TaskCreate`/`TaskUpdate` present but unused
- **File modification notice** — a touched file changed outside the agent's tool calls
- **Skills available list** — periodic re-enumeration of Skill entries (informational)
- **Plan-mode transitions** — `EnterPlanMode`/`ExitPlanMode`, and post-`/clear` auto-resume flag (see `@smith-mode-plan-claude/SKILL.md`)
- **Background task completion** — a `Bash(run_in_background)` task ended
- **Background subagent completion** — a background `Agent` run ended; its
  report is inside the notification, marked as an automated event
- **Date change** — local date rolled over
- **Auto mode active** — session is in auto mode
- **bg-isolation guard refusal** — first edit in a bg session without a worktree (see `@smith-worktree/SKILL.md`)
## Skill Descriptions (Full Reference)

Complete skill descriptions archived from frontmatter compression (Task 4.4).
Frontmatter now carries <50-char essence only; full descriptions below for
documentation and trigger design.

### Context Management

**smith-ctx**: Universal context-management foundation. Always active. Use when context usage grows, when deciding how much of a file or directory to read, or when choosing what to keep or discard across a context reset.

**smith-ctx-claude**: Claude Code context management. Use when context passes the warning threshold in Claude Code, a context hook fires, or choosing between /clear and /compact.

**smith-ctx-pi**: Pi coding agent guards and context management. Use when running in pi, or when installing or changing a pi extension that enforces a smith rule.

**smith-ctx-orca**: Successor session for a context reset in an Orca host. Use when a context reset is suggested or done in a session hosted in Orca, or when a fresh agent must continue the work of this session in the current Orca worktree.

### Git & GitHub

**smith-git**: Git workflow gotchas. Use when committing, branching, merging, rebasing, pushing or running raw git worktree commands.

**smith-gh-pr**: GitHub pull request workflows. Use when creating, updating, reviewing or merging a pull request (PR), replying to review comments, or working on stacked PRs.

**smith-gh-cli**: GitHub CLI (gh) gotchas. Use when running any gh command or querying GitHub from the terminal.

**smith-worktree**: Claude Code worktree tools (EnterWorktree, ExitWorktree). Use when entering or leaving a worktree, when an isolation guard refuses an edit or a git command, or cleaning up after a merge.

### Core Principles

**smith-principles**: Fundamental coding principles (DRY, KISS, YAGNI, SOLID). Always active. Use when starting a development task, listing candidate approaches, or reviewing code quality.

**smith-standards**: Universal coding standards. Always active. Use when writing code, logs, documentation, commit or pull-request text, or any other output.

**smith-guidance**: Core agent steering. Always active. Use for every task, especially before an external write, a disagreement with the user, or a decision request.

**smith-axiom-identifier**: Reference format, anchors and pointers for smith skills, which say how a text names a file, line, section or page so a reader can open and verify it. Always active. Use when citing a source or finding, writing a locator, anchor or pointer, pointing one skill at another, or following a pointer.

**smith-axiom-objective**: Objective specification and stopping rule for smith skills, which say when a process is done and when a loop stops. Always active. Use when stating or checking the criteria that end a piece of work, or when writing or following a rule that ends a loop.

### Development Workflows

**smith-dev**: Development workflow standards and quality gates. Use when starting any task that modifies repository files (implement, fix, add, refactor) or running quality checks.

**smith-ship**: Ship pipeline from review to merge. Use when the user runs /smith-ship or asks to ship, land or merge a finished change.

**smith-removal**: Irreversible and shared-state actions. Use for anything that cannot be rebuilt, before erasing or overwriting it, such as uncommitted or untracked work; for shared state, before changing it, such as a remote or default branch, a pull request merge, a deployment, permissions or shared infrastructure; for a standing authorization of such an action, such as an allow rule, alias or script; for a guard, before or after it blocks one; and for Chesterton's fence, before removing code, configuration or a rule.

**smith-review**: Multi-round local review loop. Use when the user runs /smith-review or asks to review local changes before a push.

**smith-review-claude**: Claude Code review tools, receipt entries and effort for the review loop. Use when running /smith-review in Claude Code, or writing its review receipt there.

**smith-preflight**: Pre-ship gate with a GO or NO-GO verdict. Use when the user runs /smith-preflight, before any push or pull request, and as the first step of /smith-ship.

### Planning & Analysis

**smith-mode-plan**: Plan mode and plan tracking protocol. ALWAYS load before writing, resuming or updating a plan file. Use when asked for a plan, continuing from a plan file, or logging plan progress.

**smith-mode-plan-claude**: ExitPlanMode pattern for Claude Code. Use when about to call ExitPlanMode, or after the user rejects a plan.

**smith-sdlc**: AI-native software development lifecycle (SDLC) artifacts: intent.md, spec.md, plan.md, a per-subsystem design.md decision log, control-band maintenance. Use when scoping a new feature end to end, setting up a repository's SDLC artifacts or a decision log, or asked about the AI-native SDLC playbook.

**smith-recon**: Guided multi-source investigation. Use when the user runs /smith-recon, asks to resume or reconstruct an earlier work thread, or asks what is known about a topic across sources.

**smith-analysis**: Reasoning frameworks and problem decomposition. Use when planning an implementation, estimating scope, breaking down a complex task, or assessing risk.

**smith-dialectic**: Socratic interview that stress-tests a plan. Use when the user asks to grill, challenge, interrogate or stress-test a plan, to play devil's advocate, or wants shared understanding before implementing.

### Language-Specific

**smith-python**: Python development with uv, pytest and ruff. Use when writing or running Python code, managing packages with uv or Poetry, or running pytest.

**smith-typescript**: TypeScript development standards. Use when working with TypeScript, or configuring path aliases or a test runner.

**smith-nuxt**: Nuxt 3 development patterns. Use when working in a Nuxt project, testing Nuxt components, or configuring Nuxt runtime config.

**smith-playwright**: Playwright testing patterns. Use when running Playwright tests or analysing their failures, screenshots or reports.

### AI & Prompts

**smith-prompts**: Prompt engineering standards. Use when writing or revising a prompt, system prompt or agent instruction file, or optimizing token and cache usage.

**smith-subagents**: Subagent spawning and return discipline. Use when about to spawn a subagent, delegate an investigation, or act on a subagent's report.

**smith-validation**: Whether a problem is real, hypothesis testing and root cause analysis. Use when debugging or analyzing a cause, before acting on a bug, a failing test or a review finding, and before reporting a claim as fact.

**smith-automation**: Claude Code scheduling primitives (/loop, cron, ScheduleWakeup, Monitor, /schedule). Use when setting up a recurring or scheduled task, polling, or a reminder.

### Documentation & Style

**smith-skills**: Authoring guide for agent skills. Use when creating or editing a SKILL.md, AGENTS.md, CLAUDE.md or other agent instruction file.

**smith-style**: Naming and path standards. Use when naming a file or branch, or writing a commit message.

**smith-xml**: XML tag standards for runtime prompts. Use when constructing a prompt that mixes instructions with embedded data, such as a subagent prompt.

**smith-placeholder**: Placeholder syntax standard («token»). Use when writing prompts, documentation, templates or examples with a value the reader must substitute.

**smith-design**: Architecture and type design principles. Use when designing or reviewing an architecture, refactoring a module or class, or reviewing the design of a type.

### Tools & Integration

**smith-tools**: Tool configuration standards. Use when configuring an IDE, an MCP server, a plugin marketplace or pytest.

**smith-ide**: IDE path variable mappings. Use when editing IDE config files (.vscode/, .kiro/, .cursor/) or translating path variables between IDEs.

**smith-serena**: Serena MCP integration. ALWAYS load before any Serena tool call or memory write. Use when a prompt mentions Serena, and at phase and session boundaries to sync memories.

**smith-bm**: Basic-Memory, a local notes store with the `bm` command and MCP tools. Use before any Basic-Memory tool call or note write, when choosing the project a note goes to, when installing, upgrading, moving or reindexing it, and when one of its commands fails.

**smith-mcp-browser**: Browser MCP reliability (chrome-devtools-mcp, Playwright MCP). Use before calling any browser MCP tool, when choosing or changing the browser it drives, when a browser launch fails, or when a site needs a user login.

**smith-slack**: Slack drafting discipline (draft, never send). Use when drafting or replying to a Slack message, calling any slack_* MCP tool, or running a /slack command.

**smith-illocution**: Writing messages for a reader. Use when drafting a message for the user to send, reporting to the user, or reporting from an asynchronous, background or agent run whose readers see message text only.

### Testing & Quality

**smith-maintainability**: Shared rules for deterministic maintainability signals. Use when choosing, placing or reading a code-quality signal, or when setting a repository's quality bar.

**smith-szz**: Rework census, the share of commits whose added lines a later fix rewrites (the SZZ algorithm of Śliwerski, Zimmermann and Zeller). Use when measuring whether quality measures cut fix-ups, setting a repository's rework baseline, or tracking rework as a control-band metric.

**smith-tests**: Testing standards and test-driven development (TDD). Use when writing or running tests, fixing a bug with a failing test first, or organizing test files.

**smith-postmortem**: Incident postmortem methodology and templates. Use when conducting a postmortem, writing an incident report, or analysing an outage.

**smith-clarity**: Cognitive trap and logical fallacy detection. Use when making or reviewing a decision, comparing approaches, or checking an argument for faulty reasoning.

### System & Configuration

**smith-settings**: Claude Code settings files and scopes. Use when editing settings.json or .claude config, choosing the scope for a key, or building a hook that enforces a convention.

**smith-checkpoint**: Memory checkpoint to Serena and Basic-Memory. Use when the user runs /smith-checkpoint, asks to save or hand off session state, asks to save a record such as a decision, a risk item or a follow-up queue to memory, and before recommending /clear.

**smith-tickets**: Ticket creation by convention. Use when the user runs /smith-tickets or asks to create, file, split or draft tickets, issues, stories or sub-tasks.

**smith-research**: Proactive research protocol. Use when a question involves library or tool versions, API or CLI behaviour, or current best practices, and before recommending an external dependency.

### Other

