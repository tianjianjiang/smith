---
status: accepted
date: 2026-12-13
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-13-reply-scope — A decision request carries an example and a reply keeps the question's scope

In the context of the paragraph "A decision carries its full conditions" in `smith-guidance/SKILL.md`, facing short replies such as "yes" that cannot be tied to one question and get read too broadly or too narrowly, the decision is to add a concrete example or quote of the subject to the list of a request's parts and one line that a reply answers only the question it was given, at that question's scope, and against a separate rule or any other change to the paragraph, to achieve a request that can be answered by one reply and a reply that binds to one question, accepting 26 more tokens in an always-loaded skill.

**Context.** The paragraph lists what a decision request holds and says "Ask one per turn". It names no example and says nothing about how a reply is read. The text before the change is [smith-guidance/SKILL.md lines 119-130](https://github.com/tianjianjiang/smith/blob/af837b530a289270c53747c0ede780a8ef94fe22/smith-guidance/SKILL.md#L119-L130).

**Decision drivers.** A reader ties the subject to a case they know; a short reply has one meaning; the always-loaded skill grows as little as possible.

**Considered options.**

- Two additions to the existing paragraph. Pro: the request and its reply stay in one place. Con: 26 tokens more in a skill over its budget.
- A separate rule outside `smith-guidance`. Pro: no growth of the skill. Con: the rule does not load with the paragraph it completes.
- Also restate one question per turn. Pro: the rule reads whole. Con: "Ask one per turn" already says it.

**Decision outcome.** Chosen option: two additions to the paragraph. The list gains the last bullet "A concrete example or quote of the subject", and the line "A reply answers only the question it was given, at that question's scope." follows the list. Nothing else of the paragraph changes.

**Consequences.** `smith-guidance/SKILL.md` grows by 26 tokens and stays over the 2,000-token budget; no other text is cut.
