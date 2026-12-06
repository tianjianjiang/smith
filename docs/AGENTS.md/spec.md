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
