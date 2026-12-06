# Intent: smith-guidance points to the locator anchor

## Problem

`smith-guidance/SKILL.md`, "Communication Standards", states its own rule
for the locator of a source or finding: "a URL or `path:line`; outside
skill files a commit or ticket also works, and a URL gets its retrieval
date". The `Locator` anchor of `smith-axiom-identifier`
(`smith-axiom-identifier/SKILL.md`) states the rule in full, with line
locations in the RFC 5147 form, and says that its rule wins until
`smith-guidance` migrates. Two statements of one rule differ today: the
guidance names `path:line`, the identifier skill names `#line=«start»,«end»`.

## Proposed outcome

- The first bullet of "Communication Standards" keeps the duty to give
  every source and finding a locator a reader can open, and gets the
  locator form from a pointer to the `Locator` anchor.
- The file carries the pointer notice line once, above its first pointer.
- `smith-axiom-identifier/scripts/verify-anchors.sh` passes on the
  repository, so the pointer's hash matches the section it names.

## Affected users and systems

- Every agent session that loads `smith-guidance`, which is always loaded.
- Authors of skill files, who read the locator rule there.
- `smith-axiom-identifier/scripts/verify-anchors.sh`, which checks one
  more pointer.

## Constraints

- Pointer form, notice line and target follow `smith-axiom-identifier`;
  `smith-guidance` restates none of them.
- The anchor's version is the one in the identifier skill at the time of
  the change.
- This is the second pull request of the stack; the first migrates
  `smith-standards` (`docs/smith-standards/`).

## Open questions

- None.

## Out of scope

- The split of `smith-guidance` into smaller skills, named in
  `docs/smith-axiom-identifier/intent.md` as part of the contract step.
- The "Transition" statement in `smith-axiom-identifier/SKILL.md`, which
  ends after both skills migrate; it belongs to that skill's subject.
- Heading-text and positional references in other skills.
