---
status: proposed
date: 2026-12-13
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-13-subagent-returns-not-asks — A subagent returns assumptions and questions and asks nobody

In the context of `smith-dialectic` run by a subagent that was given a written plan, facing the fact that the subagent cannot ask the user and cannot know which questions the conversation has settled, the decision is that the subagent runs no interview and asks nobody, and that it returns the assumptions the plan rests on and the questions it would have asked, each with a recommended answer, and against asking the main thread and against stopping to wait for an answer, to achieve a result that the main thread can use without a reply, accepting that the main thread must drop the questions it has already settled.

**Context.** The skill's steps ask one question, wait for the user and confirm scope with the user. A subagent has no user to ask. The main thread that spawned it may hold decisions that the subagent never saw, so a question to the main thread can repeat one already settled and blocks the subagent until it is answered. `smith-subagents/SKILL.md` makes a subagent's return a finding that the main thread acts on.

**Decision drivers.** The subagent finishes in one return. The return carries what the main thread needs to act: what rests on evidence, what breaks if an assumption is wrong, and what is still open. The main thread keeps the decision.

**Considered options.**

- Return assumptions and questions with recommended answers, ask nobody. Pro: one return; the recommended answers stand until the main thread says otherwise. Con: some questions repeat what the conversation settled.
- Ask the main thread and wait. Con: blocks the subagent, and the main thread answers with less context than the user holds.
- Stop at the first question and report it. Con: one question per spawn; the rest of the plan is not examined.
- Leave the skill as it is. Con: the behaviour is undefined and a closing question can stall the main thread.

**Decision outcome.** Chosen option: return assumptions and questions and ask nobody, because it finishes in one return and leaves the decision with the main thread. Each assumption carries evidence, what breaks if it is wrong and a confidence of high, medium or low. Each question carries a recommended answer and the step of the plan it changes, in dependency order, with nothing after the list. The return replaces every step of the skill that asks, waits for or confirms with the user.

**Consequences.** The main thread drops the questions already settled, then asks the rest by the interview protocol. A subagent's recommended answers are claims, checked like any return under `smith-subagents/SKILL.md`. A reader of the skill finds two modes, and the first lines of the interview protocol say which applies.
