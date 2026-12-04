---
status: accepted
date: 2026-12-05
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-05-optional-selector — The selector of a reference is optional

In the context of the one reference format, facing whole-skill references such as `@smith-validation/SKILL.md` that carry no selector, the decision is for `«source»[@«state»][#«selector»]` with an optional selector and against keeping the form with a sentence that whole-skill references fall outside it, to achieve one grammar that covers whole-skill references, plain URLs and file paths, accepting that the grammar alone does not mark which references are pointers.

**Context.** [2026-12-03-one-reference-format](2026-12-03-one-reference-format.md) writes every reference as `«source»[@«state»]#«selector»`. Skills also refer to whole skills, URLs and files with no selector.

**Decision drivers.** Every reference the skills use fits the grammar; a pointer stays defined by its selector.

**Considered options.**

- Make the selector optional: `«source»[@«state»][#«selector»]`.
- Keep the form and add a sentence that whole-skill references fall outside it. Con: about 15-20 more tokens, and it admits an exception to "every reference".

**Decision outcome.** Chosen option: make the selector optional, because every reference the skills use then fits the grammar. The format is `«source»[@«state»][#«selector»]`: a whole-skill reference such as `@smith-validation/SKILL.md`, a plain URL or a file path is a reference without a selector; a reference into another skill's section remains a pointer.

**Consequences.** A whole-skill reference in a Related list is a locator, not a pointer, and stays allowed.
