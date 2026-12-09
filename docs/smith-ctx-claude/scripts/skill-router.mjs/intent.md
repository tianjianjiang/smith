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

## 2026-12-09: removal of the router

### Problem

The hook, its table and the text around them still exist although no skill
relies on them. The open question above is answered: they are removed. Until
they are, a maintainer reads two trigger mechanisms, one of which must be kept
in step with every new skill by hand, and a new skill's plan tells its author
to register a trigger there.

### Proposed outcome

- Skills trigger by their `description` alone, and the repository holds no hook,
  table, test or document text that says otherwise.
- The records of the two decisions stay: this folder keeps the earlier
  documents and the removal decision.
- The skill-trigger evaluation, which measures descriptions, stays.

### Affected users and systems

- Agents that load `AGENTS.md` and `smith-ctx-claude/REFERENCE.md`.
- Maintainers who add a skill and read the hook documentation.
- The owner, whose profiles still register the hook.

### Constraints

- Tracked files go by `git rm`; history keeps them.
- Merged documents of earlier changes keep their text.
- The registration in each profile's settings is removed by the owner, not by
  this change; this change merges after the owner says it is removed.
- The seven rule notes of the table are checked against the skills before the
  table goes; no sentence is added to a skill to carry a note unless the owner
  approves its wording.

### Open questions

- None.

### Out of scope

- The skill-trigger evaluation and its cases: another change moves them.
- The registration in the profiles.
- Text in `AGENTS.md` and `README.md` that does not name the router, the table
  or the trigger table.
- The correction census, which reads past session transcripts and counts the
  advisory lines the hook wrote into them.
