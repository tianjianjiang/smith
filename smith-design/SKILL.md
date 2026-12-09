---
name: smith-design
description: Architecture and type design principles. Use when designing or reviewing an architecture, refactoring a module or class, or reviewing the design of a type.
---

# Design Principles

**Scope:** Architecture design patterns applying SOLID (defined in @smith-principles/SKILL.md)
**Prerequisites:** @smith-principles/SKILL.md (SOLID, DRY, KISS, YAGNI, MECE)

## Before You Finish

**When designing or reviewing architecture:**
- Apply each SOLID principle by its Check in `@smith-principles/SKILL.md`,
  which is its one home

## Claude Code Plugin Integration

**When pr-review-toolkit is available:**

- **type-design-analyzer agent**: Rates type design on 4 dimensions (1-10 each)
  - Encapsulation
  - Invariant expression
  - Usefulness
  - Enforcement
- Trigger: "Review the «TypeName» type design" or use Agent tool

## Related

- @smith-principles/SKILL.md - Fundamental principles (DRY, KISS, YAGNI)
- @smith-standards/SKILL.md - Universal code standards
- `@smith-dev/SKILL.md` - Development workflow
- `@smith-analysis/SKILL.md` - Problem decomposition before design
