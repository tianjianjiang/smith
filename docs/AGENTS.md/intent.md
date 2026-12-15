# Intent: AGENTS.md with one context threshold pair

## Problem

`AGENTS.md` is loaded in every session. Three parts of it name a single
harness or send the reader to one:

- "Platform Context (Load First)" detects the harness and loads a platform
  skill.
- "Kiro Terminal" holds terminal limits that apply to one harness only.
- "Proactive Context Management" sends the reader to "the platform skill"
  for thresholds, and "Platform Compatibility" lists Kiro and Cursor.

The skills `smith-ctx` and `smith-skills` also state thresholds per harness.
`smith-skills/SKILL.md` still lists 70% and 80% for Cursor and Kiro, two
harnesses that the repository no longer supports.

## Proposed outcome

- One threshold pair for every harness: Warning 50%, Critical 60%.
- `AGENTS.md` states the pair, says that the reset command is in the
  agent's own skill, and names no harness and no skill for it.
- `AGENTS.md` loses "Platform Context (Load First)" and "Kiro Terminal",
  and its compatibility list names neither Kiro nor Cursor.
- `smith-ctx/SKILL.md` is the one home of the pair. `smith-skills/SKILL.md`
  states it without platform names.

## Affected users and systems

- Every agent session, because `AGENTS.md` and `smith-ctx` are always
  loaded.
- Readers of `smith-skills/SKILL.md`, whose threshold lines are copies.

## Constraints

- `AGENTS.md` stays short: no parenthetical example lists, no
  anthropomorphism.
- The pair is compatible with the checkpoint procedure: Warning leaves room
  to checkpoint before Critical.
- `smith-ctx-claude` keeps its hooks and its numbers; they already are 50%
  and 60%.
- Only `AGENTS.md`, the threshold lines of `smith-ctx/SKILL.md` and
  `smith-skills/SKILL.md`, and these documents change.

## Open questions

- Whether "Checkpoint & Reload Prerequisites", "Claude Code Skills
  Integration" and the rest of "Platform Compatibility" of `AGENTS.md` are
  cut. They were listed as candidates for the owner to judge and no ruling
  covers them; they stay.
- Whether the Serena preference of `AGENTS.md` conflicts with the
  description of a personal skill outside this repository. `AGENTS.md`
  says "prefer Serena tools for file I/O"; that description says it
  "replaces Serena and Basic-Memory for this work". No ruling exists;
  nothing changes.
- Whether `README.md` "Platform Compatibility" also drops Kiro and Cursor.
  It is outside the subject of this change.

## Out of scope

- The Kiro and Cursor lines of "Platform Reference" and "Related" of
  `smith-ctx/SKILL.md`: already removed by commit 37233b9e (retirement of
  the two platform skills); `git grep -n -i 'kiro\|cursor' origin/main --
  smith-ctx/SKILL.md` prints nothing.
- Pointers to `smith-ctx-kiro` and `smith-ctx-cursor`: removed by the same
  commit.
- Whether pi reads `AGENTS.md`, exposes a context-usage percentage and
  loads loose `.md` files at a skills root: verification only, reported
  with the pull request; no line of this change depends on it.

## 2026-12-15: AGENTS.md keeps only what every harness needs

This section settles the open question above about "Checkpoint & Reload
Prerequisites", "Claude Code Skills Integration" and "Platform
Compatibility"; the Serena question stays open only for the personal skill
outside this repository.

### Problem

Every harness reads `AGENTS.md`, pi included. Five of its sections, and part
of two more, speak to Claude Code alone or repeat a skill that already holds
the rule:

- "Claude Code Skills Integration" gives the symlink for Claude Code skill
  discovery.
- "Serena MCP Integration" restates tool preferences that `smith-serena`
  holds, and carries a Claude Code fact (it auto-loads `CLAUDE.md`, not a
  bare `AGENTS.md`).
- "Checkpoint & Reload Prerequisites" and "Guard Hooks" describe Claude Code
  hooks; `smith-checkpoint`, `smith-git` and `smith-worktree` hold the rules.
- "Skill Loading" tells the reader to invoke a skill via the Skill tool,
  which pi does not have.
- "Available Skills" points to a catalog that lives in a Claude Code skill.
- "Platform Compatibility" lists the harnesses that read `AGENTS.md`; the
  list is not a rule for an agent and ages quickly.

The earlier decision on platform sections left these in place until a
decision covered them. Each costs tokens in every session of every harness.

### Proposed outcome

- `AGENTS.md` holds only content that every harness needs.
- The Claude Code-only content is in `smith-ctx-claude/REFERENCE.md`, where
  a rule has no home yet; where `smith-checkpoint`, `smith-git`,
  `smith-worktree` or `smith-skills` holds it, `REFERENCE.md` points there
  and copies nothing.
- "Serena MCP Integration" is one pointer to `smith-serena`.
- "Platform Compatibility" is deleted whole.
- Every pointer and link that was removed or moved still resolves.

### Affected users and systems

- Every session of every harness, which loads `AGENTS.md`.
- Readers of `smith-ctx-claude/REFERENCE.md`, a skill file read on demand.

### Constraints

- The `skill-router` sentences of "Skill Loading" and "Semantic
  Activation" do not change: another open change removes the router and
  edits those lines.
- The "Always loaded" line and the "Token budget" line do not change:
  packaging is decided separately.
- No text of this change states a number of skills.

### Open questions

- The first paragraph of "Skill Loading" still calls description triggering
  "the native Claude Code mechanism", and "Skill Notification" still
  mentions the Skill tool. Both sit beside the router sentences or outside
  the sections named above; they stay.

### Out of scope

- The router sentences, the "Always loaded" line and the "Token budget"
  line (see Constraints).
- Whether the curated catalog in `smith-ctx-claude/REFERENCE.md` matches the
  skill folders today.
- The sections "Skill Notification", "Proactive Context Management",
  "Core Principles" and "Related".
