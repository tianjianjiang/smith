# Intent: skill-router reliance

## Problem

The always-loaded index `AGENTS.md` says the `skill-router` hook and its
table `smith-ctx-claude/skill-triggers.json` are the deterministic safety net
for skill triggering, and tells the reader to keep the table in sync. The
repository's rule is that skills trigger by their `description`, and the
handcrafted table is not relied on. The index contradicts that rule.

## Proposed outcome

`AGENTS.md` presents the `description` as the only trigger mechanism and no
longer presents the router or the table as something to rely on or to keep
in sync. The hook, the table and their registration stay as they are.

## Affected users and systems

- Agents that load `AGENTS.md` at session start.
- Maintainers who read the index to learn how skills trigger.

## Constraints

- `AGENTS.md` is always loaded; the change is the smallest that removes the
  contradiction.
- No change to `smith-ctx-claude/scripts/skill-router.mjs`, the table or
  their registration.

## Open questions

- Should the router hook, `smith-ctx-claude/skill-triggers.json` and their
  registration be removed, now that nothing relies on them? This is the
  owner's to decide; this change does not touch them.

## Out of scope

- A router trigger for prompts that only name a browser: not added. The
  repository's rule is that skills trigger by description and not by the
  handcrafted table, so a new table entry would go against it.
- A second, shorter list of machine-message openings in `skill-router.mjs`:
  premise false at `origin/main`. `grep -rn "agent-message" smith-*/scripts`
  finds no script holding such a list besides the router, whose only list is
  `OPENINGS_NOT_TYPED_BY_THE_OWNER` at line 27 (`<task-notification`,
  `Another Claude session`). The list it was compared with no longer exists
  in `smith-ctx-claude/scripts/ctx-reset-state.sh`, so there is nothing to
  align.
