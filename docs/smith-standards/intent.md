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
