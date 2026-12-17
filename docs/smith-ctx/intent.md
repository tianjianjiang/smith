# Intent: smith-ctx wording of reset, scan and handoff

## Problem

`smith-ctx/SKILL.md` is always loaded and holds the rules of context
management. Six of its lines are worded as a role of the agent, name the
tool of one harness, or point the reader elsewhere:

- "Agent RECOMMENDS - user executes the platform's context reset command"
  gives the agent a role.
- "Metadata scan" names a tool ("Glob/Grep") of one harness.
- "Always preserve" and "Always discard" are labels without a subject, and
  "Verbose tool outputs" is vaguer than the text it describes.
- The suggestion template points the reader to a platform skill.

## Proposed outcome

- A rule that only the user executes a context reset, and that a reply
  suggesting one lists what the handoff keeps.
- The "Metadata scan" step, the two handoff lists and the suggestion
  template worded as rules about the text, files and replies, with no
  role for the agent and no tool of one harness.

## Affected users and systems

- Every agent session, because `smith-ctx` is always loaded.

## Constraints

- The wording has no anthropomorphism.
- Only the six lines named in `plan.md` change; the rest of the file
  belongs to other changes.
- The change adds no test and no script.

## Open questions

- Whether the owner confirms the adopted wording. The drafts were adopted
  under a standing "as suggested" answer; no later confirmation of the
  final wording is recorded. Confirm the wording of `smith-ctx/SKILL.md`
  as merged.

## Out of scope

- The unified threshold pair (Warning 50%, Critical 60%, for every
  harness) and the removal of the Kiro and Cursor lines of "Platform
  Reference" and "Related". They are separate changes that also touch
  `AGENTS.md`, `smith-ctx-kiro/SKILL.md` and `smith-ctx-cursor/SKILL.md`,
  which still state 70% and 80% (Kiro) and 60-70% (Cursor) at
  `origin/main`; `AGENTS.md` still sends the reader to the platform skill
  for thresholds. Stating one pair here alone would be false for those
  skills.
- The move of the unattended-run reporting rule (the line "End each turn
  with `result:`, `needs input:` or `failed:`" of
  `smith-guidance/references/IN-BAND-PROGRESS.md`) to
  `smith-ctx-claude/SKILL.md`. It is a move across two skills, and that
  rule is one of three of the same file that move together, with the
  removal of the file, which another change owns. Moving the one line
  alone either leaves a duplicate or changes the numbering of the other
  rules. Evidence at `origin/main`: the file still holds the rule at
  lines 12 and 13, and `smith-ctx-claude/SKILL.md` has no section on
  unattended runs; `smith-guidance/SKILL.md` and
  `smith-subagents/SKILL.md` cite the file.
- A test of the wording. It checks only document text and waits for the
  verification tool of the test-tooling plan
  (`docs/tools/test/plan.md`); the Proof commands of `plan.md`
  stand in until then.
- Lines that still say "Recommend" or name Kiro: the "Agent role" line,
  the closing checklist and the sentence of "Serena MCP Preference" that
  names Kiro. Other changes own them.

## 2026-12-07: erase rules that other skills or the text itself cover

### Problem

`smith-ctx/SKILL.md` and `smith-guidance/references/IN-BAND-PROGRESS.md`
still hold rules that the owner approved for erasure, or that are adopted
for erasure because another skill states them:

- the "Agent role" line, which gives the agent a role;
- two "Rules" bullets on filtering and targeted reads, and the "Context
  savings" figure;
- the "Serena MCP Preference" section, whose tool order and savings claim
  are already stated in `smith-serena/SKILL.md`;
- the "Reference format" line, which `smith-axiom-identifier/SKILL.md`
  already covers;
- the "Ralph Loop Context Management" section, which points to
  `smith-ralph/SKILL.md`;
- the link to `smith-ctx-claude/SKILL.md` in "Related";
- the second item of the in-band progress list.

### Proposed outcome

Each of these lines or sections is gone, and no remaining line refers to
one of them.

### Affected users and systems

- Every agent session, because `smith-ctx` is always loaded.
- Readers of `smith-guidance/references/IN-BAND-PROGRESS.md`.

### Constraints

- Only the lines named above change.
- The other rules of both files stay as they read.

### Open questions

- Confirm the adopted wording: the erasure of the Serena section, the
  Ralph section and the "Reference format" line rests on the owner's
  standing "as suggested" answer, not on a ruling per line.

### Out of scope

- The link lines to `smith-ctx-cursor` and `smith-ctx-kiro`: already
  removed by commit 37233b9e.
- Moving the unattended-run rules out of `IN-BAND-PROGRESS.md`: another
  change owns it.

## 2026-12-15: general rules only; harness text moves to the members

### Problem

`smith-ctx/SKILL.md` is always loaded and must hold rules that are true in
every harness. It still holds a "Platform Reference" section for Claude Code,
a line saying that the user executes a reset, and a handoff list that says
"Raw tool output". Who executes a reset, and how, differs by harness and is
not a general rule.

### Proposed outcome

- `smith-ctx` names no harness and says only what a reply that suggests a
  reset lists: what the handoff keeps.
- The Claude Code lines it held are in `smith-ctx-claude`, which also says who
  executes a reset there.
- Starting a successor session in an Orca host is in the new member
  `smith-ctx-orca` (`docs/smith-ctx-orca/`).
- The handoff list says "Verbose tool output" again.

### Affected users and systems

- Every agent session, because `smith-ctx` is always loaded.
- Readers of `smith-ctx-claude/SKILL.md` and of the new `smith-ctx-orca`.

### Constraints

- The decision is
  [2026-12-08-context-layer-split](adr/2026-12-08-context-layer-split.md).
- Only the lines named in `plan.md` change.
- The Stop hook section of `smith-ctx-claude/SKILL.md`, the scripts and their
  tests are not touched.

### Open questions

None.

### Out of scope

- `smith-guidance/references/IN-BAND-PROGRESS.md`: not part of this change.
- The words "Recommend" and "platform-specific" in "Before You Finish" of
  `smith-ctx/SKILL.md`.

## 2026-12-17: delegation interactivity criterion

### Problem

The delegation criteria in `smith-ctx/SKILL.md` are context-cost criteria
only. No rule weighs whether the delegated task may need the user to
interact through a channel the delegate cannot reach.

### Proposed outcome

- A section "Delegation Interactivity" in `smith-ctx/SKILL.md` with one
  rule: before delegating, check whether the task may need the user; such
  work stays in a thread that can reach the user, or the delegation prompt
  tells the delegate to stop and return where it stopped.

### Affected users and systems

- Every agent session, because `smith-ctx` is always loaded.

### Constraints

- The text names no harness, tool or product command.
- Harness-specific mechanics go to `smith-ctx-claude` and `smith-ctx-orca`.
- Token budget: 446 → 500 cl100k_base.

### Open questions

None.

### Out of scope

- The spawning and return rules in `smith-subagents/SKILL.md`: own intent.
- Browser hand-off pre-checks: `smith-mcp-browser/SKILL.md`.
