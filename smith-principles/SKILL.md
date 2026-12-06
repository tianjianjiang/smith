---
name: smith-principles
description: Fundamental coding principles (DRY, KISS, YAGNI, SOLID). Always active. Use when starting a development task, choosing an approach, or reviewing code quality.
---

# Fundamental Coding Principles

**Prerequisites:** None
**Sources:** `references/SOURCES.md`

## Critical Rules

Each rule has a Check a reader can carry out and, where a source states a
limit, a Not line.

- Apply DRY before adding features
  - Check: each piece of knowledge has one representation, so changing it
    edits one place
  - Not for look-alike code: text that looks the same but carries
    different knowledge stays separate
- Apply KISS: use the simplest solution
  - Check: of the solutions that meet the requirement, the one used
    interleaves the fewest concerns and has the fewest moving parts
  - Not the one most familiar to its readers
- Apply YAGNI: defer unneeded implementation
  - Check: every added capability is required by the current task; none is
    built for a predicted need
  - Not against making code easy to change, and no excuse for half-done
    work
- One reason to change per module (Single Responsibility)
  - Check: each module answers to one person or role who asks for its
    changes
  - Not "does one thing"
- Open for extension, closed for modification (Open/Closed)
  - Check: new behavior is added through a new module or extension point;
    a change to an existing module keeps the interface its clients use
  - Not before a second variant exists: build the extension point when it
    is needed (YAGNI)
- Subtypes substitutable for base types (Liskov Substitution)
  - Check: every test that passes for the base type passes for the subtype
  - Not met by a matching signature or by inheritance alone
- Many specific interfaces over one general (Interface Segregation)
  - Check: each interface exposes only operations that every one of its
    callers uses
- Depend on abstractions, not concretions (Dependency Inversion)
  - Check: a high-level module depends on interfaces or abstract types,
    not on concrete classes of lower-level modules
- Complete coverage without overlap (MECE)
  - Check: exhaustive of a stated whole, with its boundary or an "other"
    group named, and no item in two groups
- Fewest assumptions (Occam's Razor)
  - Check: of the explanations that fit the evidence equally well, the
    one reported makes the fewest assumptions
  - Not a claim that the simpler explanation is more likely true
  - Before removing something, state its purpose and why that purpose no
    longer holds (Chesterton's fence)
- Say what a thing is not when a positive claim would overreach (via
  negativa)
  - Check: a statement broader than its evidence is narrowed by naming
    what it excludes
  - Not deletion; deletion belongs to Occam's Razor
- Simple is not easy (SINE): simple means not interleaved and with few
  moving parts; easy means familiar to its readers or near at hand, and
  simplicity costs work
  - Check: each part can be changed without changing the parts around it

## Related

- @smith-standards/SKILL.md - Universal coding standards
- @smith-guidance/SKILL.md - AI agent behavior (safety rules, anti-sycophancy)

## Before You Finish

**Before implementing:** Check for existing abstractions (DRY), choose simplest approach (KISS), confirm feature is needed now (YAGNI), verify SOLID principles, verify MECE, Occam's Razor, and SINE
