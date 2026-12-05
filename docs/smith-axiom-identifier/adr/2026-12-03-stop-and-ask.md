---
status: accepted
date: 2026-12-03
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-03-stop-and-ask — Stop and ask when an anchor is missing

In the context of following a pointer, facing a missing skill, a missing anchor or a hash that does not match, the decision is for stopping to ask the user and against falling back to the nearest heading, to achieve no action on a guessed definition, accepting interrupted work.

**Context.** A lower-level skill can meet a pointer whose skill or anchor is missing, or whose hash does not match.

**Decision drivers.** Never act on a guessed definition.

**Considered options.**

- Stop and ask the user. Pro: no guessed meaning. Con: interrupts work.
- Fall back to the nearest heading or a remembered definition. Pro: no interruption. Con: the meaning may have changed.

**Decision outcome.** Chosen option: stop and ask the user, because no action then rests on a guessed definition. An agent that meets a pointer, as [2026-12-03-pointer-target-rule](2026-12-03-pointer-target-rule.md) defines it, whose skill or anchor is missing or whose hash does not match, stops and asks before acting on the rule that points. So that an agent without the smith-axiom skills still meets this rule, every file that holds a pointer carries one fixed line once, above its first pointer: "Pointers in this file need the smith-axiom skills; if one is not loaded, stop and ask the user." The check fails a file with pointers that lacks it.

**Consequences.** The check catches the same cases before a commit.
