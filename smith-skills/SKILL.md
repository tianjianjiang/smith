---
name: smith-skills
description: Authoring guide for agent skills. Use when creating or editing a SKILL.md, AGENTS.md, CLAUDE.md or other agent instruction file.
---

# Agent Skills Authoring Guide

**Scope:** Writing AGENTS.md, SKILL.md, and steering files
**Based on:** [agentskills.io](https://agentskills.io) standards

Pointers in this file need the smith-axiom skills; if one is not loaded, stop and ask the user.

## Progressive Disclosure Philosophy

Skills and rules follow 3-tier loading to minimize token usage:
- **Layer 1**: AGENTS.md entry point (~500 tokens, always loaded)
- **Layer 2**: Individual standards (<2000 tokens, on-demand by task)
- **Layer 3**: Detailed resources (loaded when explicitly needed)

**Section ordering**: put the rules an agent must never miss near the top of
the file, and checklists/action items near the bottom. Treat this as
practical placement hygiene, not a claim about a specific attention
mechanism. Anthropic's context-engineering and
prompt-engineering docs never mention primacy/recency, and state that
"exact formatting matters less as models get more capable."

## Rule Loading Notification

**Every AGENTS.md defines:**
- Which files are always-active vs on-demand
- Notification format: `using @skill-name (reason)`
- Context thresholds: the pair of `@smith-ctx/SKILL.md`

## Critical Rules

- Keep each smith skill atomic: one concern that one role asks to change,
  one trigger in its `description`, and usable when invoked alone
  - A second "Use when" that a reader could want without the first means
    a second skill
- Name skills hierarchically, general to specific:
  `smith-«family»-«member»[-«variant»]`; folders stay flat because `name`
  must match the directory
  - A family's root skill exists only when it holds knowledge its members
    share; members point to it instead of restating it
- Applies to skills created or edited from now on; existing skills are
  split or renamed only when a change touches them
- Use bullet lists over tables for ALL content (instructions AND reference
  data) — LLMs parse bullet lists more reliably than tables
- Put a metadata line (Scope/Prerequisites) at the file start for early
  loading
- State when to use a skill in its frontmatter `description`, never in the
  body: the body is not read until the skill has triggered, so a loading
  condition written there arrives too late to trigger anything
- Keep lines under 80 characters for better parsing
- Keep nested lists to 2 levels or fewer
- Use code blocks with language hints for all code examples
- Shell code blocks must be copy-paste ready — no inline comments; move
  descriptions outside as text or subsection titles

## Self-Contained Committed Config

Skills, subagents, and hooks committed into a repo's `.claude/` MUST work in
any operator's session — never depend on the author's machine:

- No references to local Serena memory slugs (e.g. `read_memory(...)`)
  or dangling memory refs from a committed SKILL.md or `.claude/agents/*.md`
- No hardcoded home paths (e.g. `/Users/«name»/...`) — inline the rule instead
- No hooks reading `$CLAUDE_TOOL_INPUT` / `$CLAUDE_TOOL_INPUT_FILE_PATH`
  (these never existed; input is JSON on stdin, `$CLAUDE_PROJECT_DIR` is the
  only path var) — such hooks exit 0 and silently do nothing
- Verify a committed hook actually fires; a silent exit-0 looks like "passed"

## File Structure

**AGENTS.md** (entry point, <500 tokens):
- Standards index with descriptions
- Core principles summary
- Context thresholds
- Rule loading protocol

**SKILL.md** (Agent Skills format):
- YAML frontmatter (required fields):
  - `name`: kebab-case, max 64 chars, must match directory name (e.g.,
    `smith-guidance`). Use a PRECISE technical term, not a casual one
    (`smith-dialectic`, not `smith-grill`); match the terse body of
    existing names (`ctx`, `git`, `plan`, `validation`).
  - `description`: max 1024 chars; coherent, concise and precise. Say what
    the skill covers without repeating its name or summarizing its steps,
    then name each triggering case once, leading with its defining trait in
    well-known terms, not with the commands or tools involved.
    Put the key use case first. `skill-lint.mjs` reports a
    description without a when-to-use clause
- YAML frontmatter (optional fields — include only when publishing externally):
  - `version`: semver (for published/shared skills)
  - `license`: SPDX identifier
  - `compatibility`: minimum tool version
- Body structure (plain Markdown — see Markdown Structure below):
  - Metadata line: Scope, Prerequisites
  - Critical rules near the top
  - Middle: context, examples, reference details
  - Related links, then a final checklist near the bottom
- Size: <500 lines recommended (~5000 tokens max)
- Internal smith skills: omit `version`, `license`, `compatibility`
  (noise without value for project-scoped skills)

**SKILL.md frontmatter dual-spec**: a SKILL.md legitimately carries BOTH the
agentskills.io YAML frontmatter (`name`/`description`, for discovery/registry)
AND a smith metadata line (Scope/Prerequisites) in the body. They are
complementary — never strip one in favor of the other. The loading condition
is the exception: it lives in `description` only, with no `Load if` line in
the body to drift from it.

**Steering files** (.md):
- Metadata line at start
- Critical rules near the top
- Action items near the bottom

## Skill Reference Convention

**Backtick usage for skill references:**
- **Always-load skills** (core): No backticks - @smith-principles/SKILL.md
- **Dynamic skills**: With backticks - `@smith-python/SKILL.md`
- **Self-reference**: Bold without @ - **smith-skills**
- **Pointer** to an anchor, even of an always-load skill: with backticks,
  as smith-axiom-identifier requires, so no agent reads it as a file import

This distinguishes core skills (always in context) from contextual skills (loaded on demand).

- A pointer to another skill cites an anchor of a `smith-axiom-*` skill,
  as the pointer rule says:
  `@smith-axiom-identifier/SKILL.md#pointer-v0.2.0-sha256-3240234306da72e645cf0677adfeb3d95a1a1c443c9a6a991d4340357e6b7501`

## Skill Loading Mechanics

How Claude Code actually loads skills (non-obvious; governs why smith works):

- Claude Code does not execute skill-loading instructions written in
  CLAUDE.md / AGENTS.md; skills load when invoked through the Skill tool.
  Reading the `SKILL.md` does not load it.
  Discovery works because the plugin `smith` carries the skills.
- A subagent that is not a fork (a copy of the main session) starts without
  the skills the main thread invoked — name them for it to invoke, or inline
  their rules (`@smith-subagents/SKILL.md`).
- Claude Code auto-loads `CLAUDE.md` (including nested CLAUDE.md) but NOT a
  bare `AGENTS.md`. A repo whose root ships only AGENTS.md silently fails to
  load its catalog in CC — keep a root `CLAUDE.md` -> `AGENTS.md` symlink
  (AGENTS.md-native tools load AGENTS.md directly and are unaffected).

## Heading Hierarchy

- Use consistent levels (no skipping H2 → H4)
- H1: File title only
- H2: Major sections
- H3: Subsections
- Avoid H4+ (indicates over-nesting)

## Markdown Structure

SKILL.md bodies use plain Markdown — headers, bold labels, and bullet
lists — not an XML tag skeleton (no `<required>`/`<forbidden>`/`<context>`/
`<metadata>`/`<related>`). This matches Anthropic's own SKILL.md-authoring
examples and OpenAI's current (GPT-5.5/5.6) model-guidance format; only
Gemini's docs treat XML and Markdown as equally valid, so Markdown is the
safer cross-platform default. (Checked against
platform.claude.com's Skill authoring best-practices page and OpenAI's
GPT-5.5 model guidance — see `@smith-xml/SKILL.md` for the narrower case
where XML content-tags are still the right tool: runtime prompts that mix
instructions with embedded data, e.g. subagent prompts.)

**Structure:**
- `##` headers name the topic — a header like "## Branch Naming" already
  signals scope; state each rule plainly with its reason instead of
  relying on a wrapper tag or capitalised MUST/ALWAYS/NEVER.
- Prefer telling the agent what to do over what not to do. Rewrite
  prohibitions as affirmative statements and fold them into the normal
  bullet list — "Only commit when the user explicitly asks" carries the
  same rule as "Never commit unless asked" without asking the reader to
  parse a negation. This is Anthropic's own documented guidance ("tell
  Claude what to do instead of what not to do").
- Reserve a `## Hard Limits` section for the residual with no natural
  affirmative phrasing (secrets, force-push, irreversible deletes). Keep
  it short — if bullets keep accumulating there, some of them probably do
  have a positive rephrasing that hasn't been found yet.
- Good/bad example pairs go in separate `### Good` / `### Avoid`
  subheadings — never mixed in one block.
- Bullet lists over tables for all content, including reference data.
- Don't invent placeholder-style tags (`<type>`, `<scope>`) when writing
  runtime-prompt content per `@smith-xml/SKILL.md` — that guidance is
  scoped to actual runtime prompts, not SKILL.md bodies, which don't use
  tags at all.

## Token Budget Guidelines

- AGENTS.md entry point: <500 tokens
- Individual standard files: <2000 tokens
- SKILL.md files: <500 lines (~5000 tokens max)
- Session total: <5000 tokens (index + 1-2 active skills)

### Good: bullet list for rules

```markdown
- Always use `uv` for Python packages
- Type hints on all public functions
- Run tests before committing
```

### Good: reference data (bullet list preferred over table)

```markdown
**Context thresholds:**
- Warning: 50%
- Critical: 60%
```

## Quality Assurance for a Skill Change

- A change of a skill's body text changes what an agent does, so a
  behaviour eval checks it: cases in `evals/«skill»/SKILL.md/`, run by
  `sh tools/eval/run.sh behaviour` once on the change (`--source`) and once
  on the version before it (`--baseline`). Write both cases below before
  the first edit of the SKILL.md.
  - Protect first: a case for behaviour that must stay, which every run of
    both versions passes (the regression rule).
  - Then a failing check: a case for the new behaviour that the version
    before the change fails.
  - Then the change. It passes when every run with the change passes every
    judge while some run of the version before it fails (the goal rule);
    one passing run among failing ones does not count. A report of the
    result states this rule in full, not only its name.
    `behaviour-eval-summary.mjs` prints both rules per case and marks a
    case with an error or a missing version incomplete.
  - One round is change, run both versions, read the summary. Its
    objective specification is
    `@smith-axiom-objective/SKILL.md#objective-specification-v0.2.0-sha256-e4b3cd687912862424578d7c4c08d5fee67187a1f1bbfd223eab139554cf9aca`
    and its stopping rule
    `@smith-axiom-objective/SKILL.md#stopping-rule-v0.3.0-sha256-27f71975fd665a3e76227160550cc5e26fa693ce8832a93f1c78e220d9071fe7`;
    its own criteria are the two rules above.
- A change of a frontmatter `description` changes when the skill loads:
  measure it on both versions with `sh tools/eval/run.sh skill-trigger`
  (`run`, then `compare`).
- A script or hook that a skill tells agents to run is code: a shell test
  at the mirrored path under `tests/`, run by `sh tools/test/run.sh`, fails
  before the change and passes after it. A behaviour eval does not check a
  script.
- Commands, prerequisites and what a run leaves:
  `smith-skills/scripts/README.md`.

## Related

- `@smith-xml/SKILL.md` - XML tags for runtime prompts (not SKILL.md bodies)
- `@smith-skills/references/RULE-CONFLICTS.md` - A written rule that
  disagrees with another written rule
- @smith-ctx/SKILL.md - Context management strategies
- @smith-principles/SKILL.md - Core coding principles

## Before You Finish

**When creating AGENTS.md:**
1. Keep under 500 tokens
2. Declare always-active files
3. Define semantic activation triggers
4. Add context thresholds

**When creating skill files:**
1. Say when to use the skill in the frontmatter `description`, and add a
   metadata line (Scope/Prerequisites) to the body
2. Put critical rules near the top
3. Put a checklist/action items near the bottom
4. Add a Related section with cross-references
5. Use bullet lists, not tables, for instructions and reference data; keep
   nested lists to 2 levels or fewer
6. Add the link `skills/«name»` to `../smith-«name»`; the Claude Code plugin
   lists the skill through it
