# Intent: README.md consistent with the repository

## 2026-12-15: README.md revised whole

### Problem

`README.md` is the first file a reader opens. It disagrees with the
repository and with itself:

- It states a number of skills in two places, and the two numbers differ
  from each other and from the skill folders.
- It claims that smith works with a large number of AI coding tools.
- Its section "Platform Compatibility" lists tools by how they read an
  instruction file, among them two the repository no longer supports.
  `AGENTS.md` dropped its own section of that name.
- Its "Core" row omits one skill that `AGENTS.md` lists as always loaded.
- Its catalog omits a skill that exists (`smith-ctx-pi`).
- Its structure overview does not say where retired skills go.

### Proposed outcome

- `README.md` states no number of skills.
- The claim of support for a number of AI coding tools is deleted, with no
  replacement.
- The "Core" row is the list of always-loaded skills of `AGENTS.md`.
- The catalog names every `smith-*` folder of the repository root once, and
  no retired skill.
- The structure overview says that retired skills are in `.deprecated/`.
- "Platform Compatibility" is deleted whole, with the references that only
  it cited; the remaining references are renumbered.
- Every path and link of the README resolves.

### Affected users and systems

- Readers and new users of the repository.
- `AGENTS.md`, which the README describes and links.

### Constraints

- No number of skills in the README, in these documents or in the pull
  request text.
- The row of the hooks table for `skill-router` does not change: another
  open change removes the router.
- "Hooks (manual registration)" changes only where a fact is false today;
  automatic registration is a separate piece of work.

### Open questions

None.

### Out of scope

- Registering the hooks automatically.
- The hooks that the table does not list; their home is
  `smith-ctx-claude/references/HOOKS.md` and the other skills' own files.
- The claims about the agentskills.io and AGENTS.md standards.
