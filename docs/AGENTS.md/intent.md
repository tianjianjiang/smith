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
