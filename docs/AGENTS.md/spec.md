# AGENTS.md with one context threshold pair — Spec (the contract)

> The why is in `intent.md`; the order of work and the Proof commands are in
> `plan.md`. The rules are in `AGENTS.md`, `smith-ctx/SKILL.md` and
> `smith-skills/SKILL.md`. Each scenario names the Proof command of
> `plan.md` that carries it out.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §no-platform-detection

**EARS**: `AGENTS.md` shall not hold the sections "Platform Context (Load
First)" and "Kiro Terminal", and shall not name Kiro or Cursor.

**GWT**:
- Given `AGENTS.md`
- When Proof command 1 searches for those headings and for the two names
- Then it prints nothing

## §agents-states-pair

**EARS**: "Proactive Context Management" of `AGENTS.md` shall state
`Warning 50%, Critical 60%` once, shall say that the reset command is in the
agent's own skill, and shall not name a platform skill.

**GWT**:
- Given `AGENTS.md`
- When Proof command 2 searches for the pair and for "platform skill"
- Then it prints the pair once and nothing for "platform skill"

## §ctx-home

**EARS**: The "Context lifecycle" line of `smith-ctx/SKILL.md` shall state
the pair, and no other line of that file shall state a Warning or Critical percentage.

**GWT**:
- Given `smith-ctx/SKILL.md`
- When Proof command 3 searches for Warning and Critical percentages
- Then it prints one line, the lifecycle line, holding 50% and 60%

## §skills-copies

**EARS**: `smith-skills/SKILL.md` shall state no threshold of 70% or 80%
and no platform name next to a threshold.

**GWT**:
- Given `smith-skills/SKILL.md`
- When Proof command 4 searches for 70%, 80% and threshold lines
- Then it prints nothing for 70% and 80%, and the threshold lines hold no
  platform name

## §hooks-unchanged

**EARS**: `smith-ctx-claude` shall keep its hooks and its 50% and 60% values.

**GWT**:
- Given the branch and `origin/main`
- When Proof command 5 diffs `smith-ctx-claude`
- Then it prints nothing

## 2026-12-15: AGENTS.md keeps only what every harness needs

The requirements below carry the ids of this section. "Proof command" names
the numbered command in the section of `plan.md` dated 2026-12-15.
`§hooks-unchanged` above still holds for the scripts: this change edits
`smith-ctx-claude/REFERENCE.md` only, and Proof command 8 limits the diff to
the scripts.

### §shared-only

**EARS**: `AGENTS.md` shall not hold the sections "Claude Code Skills
Integration", "Checkpoint & Reload Prerequisites", "Guard Hooks", "Available
Skills" and "Platform Compatibility".

**GWT**:
- Given `AGENTS.md`
- When Proof command 1 searches for those five headings
- Then it prints nothing

### §skill-tool-moved

**EARS**: `AGENTS.md` shall not tell the reader to invoke a skill via the
Skill tool, and `smith-ctx-claude/REFERENCE.md` shall.

**GWT**:
- Given `AGENTS.md` and `smith-ctx-claude/REFERENCE.md`
- When Proof command 2 searches both for the sentence "invoke the skill via
  the Skill tool"
- Then it prints no line of `AGENTS.md` and one line of `REFERENCE.md`

### §serena-pointer

**EARS**: The section "Serena MCP Integration" of `AGENTS.md` shall consist of
one pointer to `smith-serena` and no other text.

**GWT**:
- Given `AGENTS.md`
- When Proof command 3 prints the section body
- Then it prints one non-blank line, which is `See \`@smith-serena/SKILL.md\`.`

### §claude-facts-home

**EARS**: The section "Skills Directory Integration" of
`smith-ctx-claude/REFERENCE.md` shall point to `smith-skills` "Skill Loading
Mechanics" for how Claude Code loads `CLAUDE.md` and `AGENTS.md`, and to
`smith-git`, `smith-worktree` and `smith-checkpoint` for the guard hooks and
the checkpoint prerequisites, without restating their rules.

**GWT**:
- Given `smith-ctx-claude/REFERENCE.md`
- When Proof command 4 searches that section for the word "auto-loads" and
  for the four pointers
- Then it prints `0` for the word and four lines for the pointers

### §untouched

**EARS**: The change shall leave the `skill-router` sentences, the "Always
loaded" line and the "Token budget" line of `AGENTS.md` as they are.

**GWT**:
- Given the branch and `origin/main`
- When Proof command 5 lists the removed and added lines of `AGENTS.md` that
  match `skill-router`, `Always loaded` or `Token budget`
- Then it prints nothing

### §links-resolve

**EARS**: Every `@` pointer that `AGENTS.md` still holds, and every path
`smith-ctx-claude/REFERENCE.md` now cites as a repository file (the `@`
pointers and `README.md`), shall name an existing file. Paths under the
user's home folder name local state and are not checked.

**GWT**:
- Given the branch
- When Proof commands 6 and 7 run
- Then every path exists and `verify-anchors.sh` exits 0
