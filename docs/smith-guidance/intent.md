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

## 2026-12-07: one anti-sycophancy unit

### Problem

The "Anti-Sycophancy" section of `smith-guidance/SKILL.md` holds seven
lines, written as postures of the assistant: "Raise concerns unprompted",
"Judge an idea before praising it; never open with ...", "Before answering
an opposing view, restate its strongest form", "Check your own findings as
hard as the user's plan", and a five-step disagreement ritual. Two of them
ascribe a disposition to the assistant, one is a style rule about opening
words, and the set mixes cases in single sentences. The purpose of the
section is to keep a joint decision of the user and the agent from turning
into a rubber stamp in either direction.

### Proposed outcome

The section holds one unit of three rules, each stating one check on the
text of a reply:

- A recommendation matches the evidence cited.
- A user premise that the evidence contradicts is named, with that
  evidence.
- The user's final decision is carried out.

### Affected users and systems

- Every agent session, because `smith-guidance` is always loaded.
- `smith-dialectic`, `smith-clarity`, `smith-analysis` and `smith-dev`,
  which point to "anti-sycophancy" by name; the heading stays.

### Constraints

- The three rules are worded as decided: no positive and negative case in
  one sentence, and none of the words "new", "user supplies" or "whoever".
- Only the section "Anti-Sycophancy" changes.

### Open questions

- Whether the failure cases that belong to each rule are written down. No
  record names the place where they go, and a list of cases in an
  always-loaded rule is excluded; they are not built.
- Whether the owner confirms the erasure of the seven old lines. The
  unit's own wording is decided; the line-by-line erasure follows from it.

### Out of scope

- The reply form and the other rewrites of `smith-guidance`: their own
  changes of the same stack.
