---
status: proposed
date: 2026-11-28
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-28-open-closed-check — The Open/Closed check keeps the client interface

In the context of the Open/Closed entry of `smith-principles/SKILL.md`, facing a check that either forbids every edit of an existing module or exempts defect fixes, the decision is for the check "new behavior is added through a new module or extension point; a change to an existing module keeps the interface its clients use" and against a check on editing, to achieve a criterion that a reader can verify from the interfaces, accepting that Martin's 1996 reading, in which no one changes the source of a closed module, is not the rule.

**Context.** Meyer (1988, p.23) coined the principle: a module is closed when it is available for use by other modules through a stable interface. Martin (1996) reframed it around abstractions that stay fixed while behavior is extended, and calls the source of a closed module inviolate. Larman (2001) relates it to protected variations. The sources are listed in `smith-principles/references/SOURCES.md`.

**Decision drivers.** A check observable from the interfaces. No clause about defect fixes. Consistency with [2026-11-27-principle-entry-form](2026-11-27-principle-entry-form.md).

**Considered options.**

- Check on editing: existing module code is not edited, but fixing a defect is allowed. Con: the exception needs its own clause, and the check says nothing about clients.
- Check on the client interface: new behavior through a new module or extension point, and an interface that clients use stays.

**Decision outcome.** Chosen option: the client interface check. The Not line defers an extension point until a second variant exists, as YAGNI requires.

**Consequences.** `smith-principles/references/SOURCES.md` cites Meyer, Larman and Martin and notes that the check differs from Martin's reading of closed as inviolate source.
