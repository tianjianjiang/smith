---
name: smith-ctx
description: Universal context-management foundation. Always active. Use when context usage grows, when deciding how much of a file or directory to read, or when choosing what to keep or discard across a context reset.
---

# Context Management

**Prerequisites:** @smith-guidance/SKILL.md

## Proactive Context Management

**Context lifecycle**: explore → monitor → prepare (at warning threshold) → reset (at critical threshold); Warning 50%, Critical 60%, for every harness

**To check context**: Prompt "What is the current context usage?" to get percentage.

A reply that suggests a context reset lists what the handoff keeps.

## Progressive Disclosure

**Loading order (cheapest first):**
1. **Metadata scan**: search file names and contents for locations before reading files
2. **Targeted read**: Specific file sections only
3. **Full file**: Only when actively modifying
4. **Broad explore**: Delegate to subagent (isolated context)

**Rules:**
- Reuse context from files already read instead of re-reading them

## Delegation Interactivity

- Before delegating, check whether the task may need the user. Such work
  stays in a thread that can reach the user, or the delegation prompt tells
  the delegate to stop at that step and return where it stopped.

## Information Retention

**A handoff summary written before a context reset contains:**
- Task goals
- File:line locations
- Architectural decisions
- Incomplete work

**A handoff summary written before a context reset omits:**
- Verbose tool output
- Failed explorations
- Redundant file reads

## Related

- @smith-guidance/SKILL.md - Core agent behavior
- `@smith-serena/SKILL.md` - Serena MCP for persistent memory

## Before You Finish

**Proactive context checks:**
1. Periodically check context (platform-specific method)
2. At warning threshold: Recommend context reset with retention criteria
3. At critical threshold: Urgently recommend before degradation

**Before recommending context reset, prepare:**
- Task requirements summary
- File paths with line numbers
- Key design decisions
- Remaining todos

**Suggestion format:**
```text
Context at «X»%. Suggested: context reset.
Keep: «task», «files», «decisions», «todos»
```
