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
  answer, not on a ruling per line.

### Out of scope

- The ban on inline comments itself and the single home of "Use
  language-appropriate formatters before commits": both already read as
  decided at `origin/main` (`smith-standards/SKILL.md`, "Inline Comments"
  and "File Format").
- The second half of the comment rule, "after two blocked regenerations the
  reply asks the user": it depends on a linter for generated code, and no
  record gives that tool a name or a folder.
- The short-form unit: its own change.
