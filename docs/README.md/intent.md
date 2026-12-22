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

## 2026-12-22: README.md becomes a front page

### Problem

`README.md` lists the repository but does not present it:

- It opens with a self-written tagline, then an overview, and gives no
  command, no first step per harness and no way to tell that an install
  worked.
- It holds a hook table of about thirty rows. The same hooks are described by
  the skills that own them, so the README repeats them and ages with them.
- Its catalog groups skills by topic and says nothing about when each one
  activates.
- It states no limit of a guard (what it does not block) or of a harness
  (what it does not see), and has no section for a reader whose guard or
  skill did not fire.
- The description on the GitHub page of the repository is a different
  sentence from the opening of the README, and is not worded as the
  repository is now ("Personal coding standards", "AGENTS.md as dotfiles").

### Proposed outcome

- `README.md` opens with a quotation of Agent Smith, then a description of
  one or two plain sentences, which is also the GitHub description of the
  repository.
- A table of commands comes first, then a quick start per harness (Claude
  Code and pi), each ending in a smoke test.
- A lifecycle diagram, written as text with a sentence that says the same,
  and skill tables by stage, with a short plain paraphrase of what each
  skill is and when it activates.
- A section on what each main guard blocks and what it does not.
- A harness table with a column of limits.
- A section "When something goes wrong".
- A comparison with a long instruction file, and the principles.
- No hook table anywhere: `smith-ctx-claude/hooks.json` is the registry, the
  owner of a hook is the skill that holds its script, and each hook has its
  row in the `references/HOOKS.md` of its owner, checked both ways by a test.
- Headings carry no emoji, no hand-written table of contents (GitHub builds
  the outline), every image has a text alternative, and no folder that is
  local to a checkout is named.

### Affected users and systems

- Readers and new users of the repository.
- The GitHub page of the repository (its description).
- The `references/HOOKS.md` of `smith-ctx-claude`, `smith-git`,
  `smith-standards` and `smith-serena`, which point at the README for the
  hook table today and miss rows for some registered hooks.
- `tests/smith-ctx-claude/hooks.json.sh`, which reads the hook table of the
  README to check that every listed script is registered.

### Constraints

- The constraints of the section 2026-12-15 hold: no number of skills, no
  list of tools the repository does not support.
- Hook registration and the description of each hook belong to the skills,
  not to the README.
- The README mentions that smith can be linked as the skills folder of
  Claude Code.
- The README does not say whether its reader is a person or a program.
- Every install line, command and guard fact is one the repository states.

### Open questions

None. The owner settled the placement of the hook table, the form of the
skill tables, the install lines, the retirement of `smith-ide` and the line
for the skills of pi on 2026-12-22 (see the ADRs of that date).

### Out of scope

- Changing the description on GitHub: it is changed outside the pull request,
  after the text is approved.
- A generator of the skill tables: the tables are written by hand.
- The retirement of `smith-ide`, which is a separate package; its row stays,
  paraphrased without the names of retired platforms.
- `.claude-plugin/`, `package.json` and the skills link line of the quick
  start: a later package replaces them with whole-repository installs.
- The text of the `HOOKS.md` references beyond the pointers to the README and
  the overview rows that a registered hook lacks.
- Registering the hooks automatically.
