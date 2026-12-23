# Agent Smith

> There's no escaping reason, no denying purpose.
>
> — Agent Smith, *The Matrix Reloaded* (2003)

Agent skills for software development: Markdown files that load when a task matches, with guards for Claude Code and pi that block calls which break a rule.

```text
 DEFINE ───▶ PLAN ───▶ BUILD ───▶ VERIFY ───▶ REVIEW ───▶ SHIP
 sdlc        mode-plan dev        tests       review      ship
 recon       design    style      validation  preflight   git
```

The diagram in words: work runs through six stages, define, plan, build, verify, review and ship, and the two lines under the stage names show two skills of each stage, written without the prefix `smith-`. `/smith-preflight` and `/smith-review` gate the review stage, and `/smith-ship` runs the path from review to a merged pull request.

## Commands

A command is a skill that a user starts by name. In Claude Code it is `/smith-«name»`; in pi it is `/skill:smith-«name»`.

| What you are doing | Command | Key principle |
|---|---|---|
| Turn work into tickets | `/smith-tickets` | A ticket describes a problem and its outcome, not an implementation |
| Investigate a topic across sources | `/smith-recon` | Guided and bounded: it asks for the scope before it sweeps |
| Check that the change may ship | `/smith-preflight` | Read-only: it reports GO or NO-GO and changes nothing |
| Review the change until it converges | `/smith-review` | Review only: no commit, push or merge |
| Ship a finished change | `/smith-ship` | Review, commit, push, pull request and merge, in that order |
| Save the session to memory | `/smith-checkpoint` | Persist what would otherwise be lost between sessions |

## Quick start

Both harnesses start from one clone. `AGENTS.md` is the entry point that every harness below reads.

```shell
git clone https://github.com/tianjianjiang/smith.git $HOME/.smith
```

### Claude Code

```shell
ln -sf $HOME/.smith/AGENTS.md ${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md
claude plugin marketplace add $HOME/.smith
claude plugin install smith@smith
```

The first line makes `AGENTS.md` the global instructions; to use it in one project, link it to `./AGENTS.md` instead. The other two install the plugin `smith`, which carries the skills and the guards. Claude Code offers a skill when a task matches its description, and a command reads `/smith:ship`; `/smith-ship` also works. For another profile, set `CLAUDE_CONFIG_DIR` to its config folder before the three lines. To update, run `git -C $HOME/.smith pull --ff-only` and start a new session. To switch from an earlier install, follow `smith-ctx-claude/references/HOOKS.md`, section "Registration".

Smoke test, in a new session inside any git repository:

1. Ask for a small change. The first reply names the skills it loaded, in lines that start with `using @smith-`.
2. Ask the agent to run `git checkout -b wip/no-type-prefix`. `branch-name-guard` blocks the call, and no branch is created.
3. Run `/hooks`. Each handler is listed once, under the plugin `smith`.
4. Run `/skills`. Each skill is listed once, as `smith:«name»`, for example `smith:ship`.

### pi

```shell
ln -sf $HOME/.smith/AGENTS.md $HOME/.pi/agent/AGENTS.md
pi install $HOME/.smith
```

The second line installs the repository as a pi package: the skills (the folders `smith-*/`, so the retired ones stay out) and the guards (the extensions of `smith-ctx-pi/scripts/`) come in one step ([pi packages](https://github.com/earendil-works/pi/blob/v1.10.0/packages/coding-agent/docs/packages.md)). `pi install git:github.com/tianjianjiang/smith` installs from GitHub instead. To switch from a local install, first remove it with `pi remove` and the full path that `pi list` shows; otherwise both load and every guard runs twice. A package cannot carry `AGENTS.md`, so the first line stays. A `skills` entry for smith left in the user-level pi settings by an earlier install names the same folder and loads each skill once; remove it. The install lines of the guards are in `smith-ctx-pi/references/EXTENSIONS.md`, section "Install".

Smoke test, in a new session inside any git repository:

1. Ask for a small change. The first reply names the skills it loaded, in lines that start with `using @smith-`.
2. Ask the agent to run `git checkout -b wip/no-type-prefix`. `branch-name-guard` blocks the call, and no branch is created.
3. Ask the agent to remove a scratch file with `rm`. `erase-guard` blocks the call, and the reason names `/usr/bin/trash`.

## Skills by stage

Each skill is a folder `smith-«name»/` with a `SKILL.md`, following the [Agent Skills specification](https://agentskills.io/specification). A skill activates when a task matches the `description` in its frontmatter; the two text columns paraphrase it. Retired skills are in `.deprecated/` (`.deprecated/README.md`).

### Always loaded

These are named in `AGENTS.md` and are in effect for every task.

| Skill | What it is | Activates when |
|---|---|---|
| [`smith-principles`](smith-principles/SKILL.md) | Coding principles: DRY, KISS, YAGNI and SOLID | Starting a development task, weighing candidate approaches, or reviewing code quality |
| [`smith-standards`](smith-standards/SKILL.md) | Standards for code, logs, documents, and commit and pull request text | Writing code, logs, documents, or commit and pull request text |
| [`smith-guidance`](smith-guidance/SKILL.md) | Core rules for steering the agent, with the safety rules | Every task, above all before an external write, a disagreement with the user, or a request for a decision |
| [`smith-ctx`](smith-ctx/SKILL.md) | Foundation for managing context size | Context grows, a file or folder must be read in part, or something must be kept across a reset |
| [`smith-axiom-identifier`](smith-axiom-identifier/SKILL.md) | How a text names a file, line or section so that a reader can check it | Citing a source, writing a locator or pointer, or following one |
| [`smith-axiom-objective`](smith-axiom-objective/SKILL.md) | How to state when a process is done and when a loop stops | Stating or checking the criteria that end a piece of work |
| [`smith-removal`](smith-removal/SKILL.md) | Rules for actions that cannot be undone or that change shared state | Erasing or overwriting anything, changing a remote, merging, deploying, changing permissions, meeting a guard block, or removing existing code or a rule |

### Define

Find out what to build and why.

| Skill | What it is | Activates when |
|---|---|---|
| [`smith-sdlc`](smith-sdlc/SKILL.md) | Intent, spec, plan and decision-log documents for a subject | Scoping a feature end to end, or setting up those documents in a repository |
| [`smith-dialectic`](smith-dialectic/SKILL.md) | A question-by-question interview that stress-tests a plan | The user asks to challenge or grill a plan, or wants shared understanding before work starts |
| [`smith-tickets`](smith-tickets/SKILL.md) | Jira tickets written to the repository's conventions | Creating, splitting or drafting tickets (`/smith-tickets`) |
| [`smith-analysis`](smith-analysis/SKILL.md) | Reasoning frameworks for breaking a task down | Planning an implementation, estimating scope or assessing risk |
| [`smith-research`](smith-research/SKILL.md) | A protocol for checking facts before relying on them | A question about versions, CLI or API behaviour or best practice, and before recommending a dependency |
| [`smith-clarity`](smith-clarity/SKILL.md) | A check for cognitive traps and faulty arguments | Making or reviewing a decision, or comparing approaches |
| [`smith-recon`](smith-recon/SKILL.md) | A bounded investigation across chosen sources | Resuming or reconstructing earlier work, or asking what is known about a topic (`/smith-recon`) |

### Plan

Fix the order of work before editing.

| Skill | What it is | Activates when |
|---|---|---|
| [`smith-mode-plan`](smith-mode-plan/SKILL.md) | Plan mode, and how a plan file is kept | Writing, resuming or updating a plan file |
| [`smith-mode-plan-claude`](smith-mode-plan-claude/SKILL.md) | How Claude Code leaves plan mode | About to call ExitPlanMode, or after a rejected plan |
| [`smith-design`](smith-design/SKILL.md) | Principles for architecture and type design | Designing or reviewing an architecture, refactoring a module or class, or reviewing a type |

### Build

Write the change.

| Skill | What it is | Activates when |
|---|---|---|
| [`smith-dev`](smith-dev/SKILL.md) | Workflow standards and quality gates for a change | Starting any task that changes repository files, and running quality checks |
| [`smith-python`](smith-python/SKILL.md) | Python with uv, pytest and ruff | Writing or running Python, managing packages, or running pytest |
| [`smith-typescript`](smith-typescript/SKILL.md) | TypeScript standards | Working in TypeScript, with path aliases or a test runner |
| [`smith-nuxt`](smith-nuxt/SKILL.md) | Nuxt 3 patterns | Working in a Nuxt project, testing its components or configuring its runtime |
| [`smith-style`](smith-style/SKILL.md) | Naming of files and branches, and the form of a commit message | Naming a file or branch, or writing a commit message |
| [`smith-subagents`](smith-subagents/SKILL.md) | Rules for starting subagents and using what they return | About to spawn a subagent, delegate an investigation or act on a subagent's report |

### Verify

Show that it works.

| Skill | What it is | Activates when |
|---|---|---|
| [`smith-tests`](smith-tests/SKILL.md) | Testing standards and test-driven development | Writing or running tests, fixing a bug test first, or arranging test files |
| [`smith-validation`](smith-validation/SKILL.md) | Hypothesis testing and root cause analysis | Debugging, a reported bug or failing test, or checking a claim before stating it as fact |
| [`smith-playwright`](smith-playwright/SKILL.md) | Playwright testing patterns | Running Playwright tests, or analysing their failures, screenshots and reports |
| [`smith-mcp-browser`](smith-mcp-browser/SKILL.md) | Reliable use of browser MCP servers | Before any browser MCP call, choosing the browser, a failed launch, or a site that needs a login |
| [`smith-maintainability`](smith-maintainability/SKILL.md) | Shared rules for maintainability signals that a script can compute | Choosing, placing or reading a code-quality signal, or setting a quality bar |
| [`smith-szz`](smith-szz/SKILL.md) | A census of how often a later fix rewrites an earlier commit | Measuring whether quality measures cut fix-ups, or setting a rework baseline |

### Review

Judge the change before it is pushed.

| Skill | What it is | Activates when |
|---|---|---|
| [`smith-review`](smith-review/SKILL.md) | A local review loop that runs until its findings converge | Reviewing local changes before a push (`/smith-review`) |
| [`smith-review-claude`](smith-review-claude/SKILL.md) | Claude Code review tools and receipt entries | Running the review loop in Claude Code, or writing its receipt there |
| [`smith-preflight`](smith-preflight/SKILL.md) | A read-only gate with a GO or NO-GO verdict | Before any push or pull request, and as the first step of shipping (`/smith-preflight`) |
| [`smith-postmortem`](smith-postmortem/SKILL.md) | Method and templates for incident postmortems | Holding a postmortem, writing an incident report or analysing an outage |

### Ship

Push, open the pull request, merge and clean up.

| Skill | What it is | Activates when |
|---|---|---|
| [`smith-ship`](smith-ship/SKILL.md) | The pipeline from review to merge | Shipping, landing or merging a finished change (`/smith-ship`) |
| [`smith-git`](smith-git/SKILL.md) | Git gotchas | Committing, branching, merging, rebasing, pushing, or using git worktree commands |
| [`smith-gh-pr`](smith-gh-pr/SKILL.md) | Pull request workflows | Creating, updating, reviewing or merging a pull request, answering review comments, or stacking pull requests |
| [`smith-gh-cli`](smith-gh-cli/SKILL.md) | GitHub CLI gotchas | Running any `gh` command or querying GitHub from a terminal |
| [`smith-worktree`](smith-worktree/SKILL.md) | Claude Code worktree tools | Entering or leaving a worktree, an isolation guard refusing an edit, or cleaning up after a merge |

### Session and memory

Keep context, memory and messages in order across a session.

| Skill | What it is | Activates when |
|---|---|---|
| [`smith-ctx-claude`](smith-ctx-claude/SKILL.md) | Context management in Claude Code | Context passes the warning threshold, a context hook fires, or a choice between `/clear` and `/compact` |
| [`smith-ctx-pi`](smith-ctx-pi/SKILL.md) | Guards and context management in pi | Running in pi, or installing or changing a pi extension that enforces a rule |
| [`smith-ctx-orca`](smith-ctx-orca/SKILL.md) | Handing a session to a successor after a context reset in Orca | A context reset in an Orca session, or a fresh session that continues the work of this one |
| [`smith-checkpoint`](smith-checkpoint/SKILL.md) | Saving session state to Serena and Basic-Memory | Saving or handing off session state, saving a record, and before recommending `/clear` (`/smith-checkpoint`) |
| [`smith-serena`](smith-serena/SKILL.md) | Use of the Serena MCP server | Before any Serena call or memory write, when a prompt mentions Serena, and at phase and session boundaries |
| [`smith-bm`](smith-bm/SKILL.md) | Use of Basic-Memory, a local notes store | Before any Basic-Memory call or note write, choosing a project, installing or reindexing it, or a failed command |
| [`smith-secrets`](smith-secrets/SKILL.md) | Never printing or storing a credential or personal data, and detecting one by a count | A task reads, searches, scans, copies or records a credential or personal data, and before a note, memory or checkpoint that could hold one |
| [`smith-automation`](smith-automation/SKILL.md) | Claude Code scheduling: loops, cron, wakeups and monitors | Setting up a recurring or scheduled task, polling or a reminder |
| [`smith-slack`](smith-slack/SKILL.md) | Slack messages are drafted and never sent | Drafting or replying to a Slack message, calling a Slack MCP tool, or running a Slack command |
| [`smith-illocution`](smith-illocution/SKILL.md) | Writing a message for its reader | Drafting a message for the user to send, or reporting from a background run whose readers see only text |

### Authoring and configuration

Write skills, prompts and tool settings.

| Skill | What it is | Activates when |
|---|---|---|
| [`smith-skills`](smith-skills/SKILL.md) | Writing agent skills and instruction files | Creating or editing a `SKILL.md`, `AGENTS.md`, `CLAUDE.md` or similar file |
| [`smith-settings`](smith-settings/SKILL.md) | Claude Code settings files and their scopes | Editing `settings.json` or Claude Code configuration, choosing a scope, or building a hook that enforces a convention |
| [`smith-tools`](smith-tools/SKILL.md) | Standards for configuring tools | Configuring an IDE, an MCP server, a plugin marketplace or pytest |
| [`smith-ide`](smith-ide/SKILL.md) | Mapping path variables between IDE configuration formats | Editing IDE configuration files, or translating path variables from one IDE to another |
| [`smith-prompts`](smith-prompts/SKILL.md) | Prompt engineering standards | Writing or revising a prompt or instruction file, or tuning token and cache use |
| [`smith-xml`](smith-xml/SKILL.md) | XML tags in runtime prompts | Building a prompt that mixes instructions with embedded data |
| [`smith-placeholder`](smith-placeholder/SKILL.md) | The `«token»` placeholder syntax | Writing prompts, documents, templates or examples that hold a value for the reader to fill in |

## Guards: what each blocks and what it does not

A guard is a script that the harness runs before or after a tool call. It judges the call, not the intent, so each row states what it misses. Every guard fails open on an internal error unless its reference says otherwise: a bug in a guard does not stop unrelated work.

| Guard | Blocks | Does not block | Detail |
|---|---|---|---|
| `erase-guard` | `rm`, `unlink`, `shred`, `find -delete`, `git clean -f`, `git reset --hard` and the other erasing forms; the reason names the move to `/usr/bin/trash` | A command whose name is in a variable, one that a script or `node -e` runs; `rmdir`, `docker rm` and a redirect that empties a file pass | `smith-ctx-claude/references/HOOKS.md` |
| `external-write-guard` | A write to an outside system, such as a pull request comment or review or an MCP write, until the user confirms it in a dialog that shows the payload | An agent that sets out to forge a yes or to evade the parser, for example through a wrapper script or a `gh` alias | `smith-ctx-claude/references/HOOKS.md` |
| `branch-guard` | An edit call while the repository is on `main`, `master` or `develop` | A file changed by a shell command, since only the editing tools are matched | `smith-git/references/HOOKS.md` |
| `branch-name-guard` | Creating or renaming a branch whose name is not `«type»/«description»` | A branch that already exists | `smith-git/references/HOOKS.md` |
| `personal-data-guard` | A tool call whose input spells out a protected string of the user | The same data encoded, split or read by a program: it guards against carelessness, not intent | `smith-ctx-claude/references/HOOKS.md` |
| `attribution-guard` | A commit, pull request text or Slack draft that lacks a valid `Assisted-by:` line | A text that a person types, and a write that no declared signature covers | `smith-ctx-claude/references/HOOKS.md` |
| `skill-load-gate` | A governed action, such as a commit, a push or a pull request, while the skill that governs it is not loaded | A command that its patterns misread: the gate reads a command with patterns, not with a shell parser | `smith-ctx-claude/references/HOOKS.md` |

The other guards, and the lints that only advise and never block, are in the overview table of the `HOOKS.md` in the `references` folder of the skill that owns them: `smith-ctx-claude`, `smith-git`, `smith-standards` and `smith-serena`. `smith-ctx-claude/hooks.json` is the registry of the Claude Code hooks, and the pi extensions are in `smith-ctx-pi/references/EXTENSIONS.md`.

## Harness support

| Harness | Skills | Guards | Limits |
|---|---|---|---|
| Claude Code | Plugin `smith`, through the links of `skills/`, offered by description | Plugin `smith`, from `smith-ctx-claude/hooks.json` | A hook change takes effect in a new session. Where the permission mode answers dialogs by itself (`bypassPermissions`, `dontAsk`), `external-write-guard` denies instead of asking. A hook registered both by plugin and by hand runs twice. |
| pi | The folders `smith-*/`, matched by the `pi.skills` pattern of `package.json` | Extensions of `smith-ctx-pi/scripts/`, matched by the `pi.extensions` pattern of `package.json` | A guard sees the `tool_call` event only: a command typed with `!` or `!!`, a command that another extension runs, and a session started with `pi -ne` are not checked. Without a dialog (print or JSON mode) a write is blocked. |

## When something goes wrong

| Symptom | Cause | What to do |
|---|---|---|
| A guard never fires | The harness reads the hooks at the start of a session | Start a new session, then run the smoke test above |
| A guard fires twice (Claude Code) | The hooks are registered by plugin and by hand | Remove the earlier hand entries: `smith-ctx-claude/references/HOOKS.md`, "Remove earlier entries" |
| A guard blocks a command | The command matches a rule | Read the reason: it names the permitted form, for example `/usr/bin/trash` for an erase. Use that form; the rule itself is in the skill that the reason names. |
| A skill was not offered | Its `description` does not match the task, or the folder is not linked | Name the skill in the request; check the link of the skills folder (Claude Code) or `pi list` (pi) |
| A new hook is not live | The plugin runs from the checkout it was added from | Fast-forward that checkout to the merge: `smith-ctx-claude/references/HOOKS.md`, "Registration" |
| A test fails | The change breaks a check | Run `sh tools/test/run.sh`, which runs the tests that the change reaches; `sh tools/test/run.sh --all` runs every test |

## Comparison

| | Loaded | Held to by | Fits |
|---|---|---|---|
| `AGENTS.md` | Always | Instruction text | The index and the rules that apply to every task |
| A skill | When its `description` matches the task | Instruction text | A procedure for one kind of work |
| A guard | At every matching tool call | A script that the harness runs | A rule that prose alone did not hold |
| A test or the preflight | Before a push | A test exits non-zero; the preflight reports GO or NO-GO | A property of the repository that must stay true |

## Principles

- DRY, KISS, YAGNI and SOLID, stated in `smith-principles/SKILL.md`.
- Progressive disclosure: the name and description at startup, the full text only when a task matches.
- One owner per rule: each rule lives in one skill, and the others point to its anchor.
- A rule that matters is enforced by a guard, not only written down.
- The standards behind the layout are the [Agent Skills specification](https://agentskills.io/specification) and the [AGENTS.md standard](https://agents.md).

## Development

`sh tools/test/run.sh` runs the tests that the change reaches, and `sh tools/test/run.sh --all` runs every test. Tests sit under `tests/`, at the path of the file they check. The design documents of a subject are under `docs/`, at the same path as the subject.

## License

MIT, in `LICENSE`.
