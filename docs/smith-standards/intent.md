# Intent: smith-standards points to the locator anchor

## Problem

`smith-standards/SKILL.md` still states its own rule for the locator of a
referenced work: "In a skill file the locator is a URL or a file path only:
no date and no issue, pull-request, commit or ticket reference". The same
rule now lives in the `Locator` anchor of `smith-axiom-identifier`
(`smith-axiom-identifier/SKILL.md`), which the always-loaded line of
`AGENTS.md` already loads. Two statements of one rule can drift apart, and
`smith-axiom-identifier/SKILL.md` ("Transition") says the identifier skill
wins until `smith-standards` migrates.

## Proposed outcome

- The bullet "Name any referenced work in full on first use" keeps the
  duty to name the work, gloss it and give a locator, and gets the locator
  form from a pointer to the `Locator` anchor, not from its own text.
- The file carries the pointer notice line once, above its first pointer,
  so a session in which the identifier skill is not loaded stops and asks.
- `smith-axiom-identifier/scripts/verify-anchors.sh` passes on the
  repository, so the pointer's hash matches the section it names.

## Affected users and systems

- Every agent session that loads `smith-standards`, which is always loaded.
- Authors of skill files, who read the locator rule there.
- `smith-axiom-identifier/scripts/verify-anchors.sh`, which now checks one
  more pointer.

## Constraints

- Pointer form, notice line and target follow `smith-axiom-identifier`;
  `smith-standards` restates none of them.
- The anchor's version is the one in the identifier skill at the time of
  the change; a later change of that anchor updates the pointer.
- Only this skill changes here; `smith-guidance` migrates in the next
  pull request of the stack.

## Open questions

- None.

## Out of scope

- `smith-guidance` locator rule: the second pull request of the stack.
- The "Transition" statement in `smith-axiom-identifier/SKILL.md`, which
  ends after both skills migrate; it belongs to that skill's subject.
- Heading-text and positional references in other skills.

## 2026-12-07: erase two rules and reword three

### Problem

`smith-standards/SKILL.md` is always loaded. Five of its lines are not as
the owner decided:

- "Keep blank lines between code blocks minimal" cannot be checked by a
  reader or a script and was approved for erasure.
- "Code must be self-documenting through clear naming, structure, and
  extraction of well-named functions" repeats the ban on inline comments
  and is adopted for erasure.
- "When code seems to need an inline comment, ask the user..." names a
  feeling of the agent ("seems") and gives the user the question before
  naming and extraction have been tried.
- "Use descriptive names following language conventions" does not say what
  a name states.
- "Before calling any output done, scan it for short forms and codes, and
  check each against the rules above rather than from memory" names no
  rule of the section and refers to the agent's memory.

- The advisory reminder of `smith-standards/scripts/inline-comment-lint.mjs`
  still tells the reader that code must be self-documenting, which
  contradicts the erased line.

### Proposed outcome

- The first two lines are gone, and the reminder of the script matches the
  new inline-comment rule.
- The three others read as the adopted drafts: an inline comment is
  replaced by naming or extraction first, and the reply asks the user only
  when neither works; names follow the naming conventions of their
  language and state what the named thing holds or does; before an output
  is shown, every short form and code in it is checked against the named
  rules of the section.

### Affected users and systems

- Every agent session, because `smith-standards` is always loaded.

### Constraints

- Only the five lines above and the reminder of the script change; the rest of the file belongs to other
  changes.
- The wording has no anthropomorphism.

### Open questions

- Confirm the adopted wording. The three rewrites and the erasure of the
  self-documenting line rest on the owner's standing "as suggested"
  answer, not on a ruling per line. Answered 2026-12-08 for the rewrite
  "Before an output is shown, every short form and code in it is checked
  against the rules of this section.": the owner confirmed it as merged.
  The other lines stay as they were.

### Out of scope

- The ban on inline comments itself and the single home of "Use
  language-appropriate formatters before commits": both already read as
  decided at `origin/main` (`smith-standards/SKILL.md`, "Inline Comments"
  and "File Format").
- The second half of the comment rule, "after two blocked regenerations the
  reply asks the user": it depends on a linter for generated code, and no
  record gives that tool a name or a folder.
- The short-form unit: its own change.

## 2026-12-07: one unit for short forms and coined terms

### Problem

The section "Acronym and Shorthand Expansion" of `smith-standards/SKILL.md`
states the duty to expand a short form in four places: a scope paragraph
that lists the kinds of output, a first bullet that expands "every short
form you introduced, on its first use in each output", a bullet that
replaces internal index codes and coined names with descriptive names, and
a line of the closing checklist. The first bullet also sets the duty on the
writer ("you introduced") and spells the example as an instruction. A
reader meets the same rule four times in different words, and the fix for a
coined term is stated differently from the fix for a short form.

### Proposed outcome

One unit of three rules replaces the four places:

- Each short form is introduced in the same output at its first use: full
  wording first, the short form after it in parentheses.
- Outputs include drafts and diagrams inside a reply, planning files and
  every other file in the change.
- A term the field or the team already uses is used instead of a coined
  one.

### Affected users and systems

- Every agent session, because `smith-standards` is always loaded.
- `smith-ctx-claude/scripts/coined-shorthand-lint.mjs` and its entry in
  `smith-ctx-claude/references/HOOKS.md`, which still send the reader to
  the erased rule on internal index codes; both now name the remaining
  rule on coined terms.

### Constraints

- The three rules are worded as decided.
- The other rules of the section stay as they read: standing terms,
  unplaceable terms, identifiers, referenced works, standing terms leaving
  the repository, unknown expansions, the check before an output is shown
  and the glossary.
- The rule on unknown expansions waits for an evaluation that measures it
  and stays.

### Open questions

- Whether the failure cases of each rule are written down. No record names
  the place where they go, and a list of cases would sit in an
  always-loaded rule; they are not built.
- Answered 2026-12-08: the owner confirmed as merged that the closing
  checklist drops its line on short forms, since the rule now stands once
  in the section.

### Out of scope

- The inventory of rules in `docs/skill-atomization/plan.md`: a table taken
  at an earlier commit, whose line ranges are already stale.
- A definition of "the change" used in the second rule: no ruling backs a
  definition.

## 2026-12-08: the decided comment rule and its asset

### Problem

The inline-comment rule of `smith-standards/SKILL.md` says to change code by
naming or extraction and to ask the user when neither works. It does not say
when the code is checked, how often it is regenerated before the user is
asked, or what the user is asked. The file also holds a line on names under
"File Format", where it does not belong. Nothing ships for checking
generated code for every kind of comment: the hook of
`smith-standards/scripts/inline-comment-lint.mjs` sees full-line comments
only.

### Proposed outcome

- The two lines of the rule become the decided text: each finished block of
  generated code is checked for comments; a flagged block is regenerated
  without the comment, its information moved into names or extracted
  functions; after 2 regenerations the reply shows the comment and asks
  the user what to do with its information. The ban on inline comments and
  the allowed exception stay.
- The reminder of the hook states the same.
- The line on names under "File Format" is erased.
- An optional rule file for ast-grep sits in `smith-standards/scripts/`,
  with a note on its version, its languages and its optional status in
  `smith-standards/references/HOOKS.md`.
- The erasure of the self-documenting line, already done, is recorded.

### Affected users and systems

- Every agent session, because `smith-standards` is always loaded.
- Anyone who installs ast-grep and runs the rule file by hand.

### Constraints

- The skill text does not name the tool.
- No hook and no CI job runs the rule file.
- The rule file covers the languages that have a fixture.
- The wording has no anthropomorphism and no wording test pins it.

### Open questions

- None.

### Out of scope

- Self-documenting line: already erased at `origin/main` (`smith-standards/SKILL.md`
  holds no such line); only recorded in an ADR.
- The checklist line "Zero inline comments - code is self-explanatory" in
  `smith-standards/SKILL.md`: it restates the ban and the decided text does
  not contradict it; left as it is.
- The test case "descriptive names only" of
  `tests/smith-ctx-claude/scripts/coined-shorthand-lint.sh`: test data of
  another hook; it asserts no rule text.
- Running the rule file from a hook or from CI.

## 2026-12-10: the comment-rule citation in HOOKS.md names a section

### Problem

`smith-standards/references/HOOKS.md`, in the entry of
`inline-comment-lint`, cites the comment rule as
`smith-standards/SKILL.md:29-33`. The rule moved when `SKILL.md` was edited
(#504), and a line range drifts with every edit, so the citation no longer
points at the rule.

### Proposed outcome

- The entry names the rule by its section in `smith-standards/SKILL.md`, as
  a prose label beside the file locator.
- `smith-standards/SKILL.md` is not a `smith-axiom-*` skill and holds no
  anchor, and `smith-axiom-identifier/SKILL.md` defines no selector for a
  target without one, so the label names the section and claims no selector.

### Affected users and systems

- Readers of `smith-standards/references/HOOKS.md` who look for the rule
  that the reminder of `inline-comment-lint` repeats.

### Constraints

- Only the citation changes; the rest of the entry stays.
- No anchor is added to `smith-standards/SKILL.md`: only a `smith-axiom-*`
  skill holds anchors.

### Open questions

- None.

### Out of scope

- Other citations of a line range in the repository; this one is the only
  such citation in `smith-standards/`.
