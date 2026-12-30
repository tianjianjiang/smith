---
status: accepted
date: 2026-12-24
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-6"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-24-described-answer — The label followed by its own description is the label

In the context of recording a one-time approval from an `AskUserQuestion` answer, facing a host that returns the selected `Approve once` as `Approve once — «option description»`, the decision is for also accepting the label, ` — ` and the whole description of that question's `Approve once` option, compared exactly, and against matching a prefix, to achieve that a real selection approves, accepting a dependency on the separator the host writes.

**Context.** [2026-12-09-bypass-question-approval](2026-12-09-bypass-question-approval.md) records an approval only when the selected label is `Approve once`. The hook compared the whole answer with that label, so a selection returned with its description was refused. That decision stays in force; this record adds how the selected label is read from the answer.

**Decision drivers.** The approval must be the person's selection; text a person adds, such as `Approve once — 但先改標題`, is not an approval.

**Considered options.**

- Accept only the bare label. Con: a real selection is refused.
- Accept any answer that starts with the label. Con: a condition typed after the label would approve.
- Accept the bare label, or the label, ` — ` and that option's whole description.

**Decision outcome.** Chosen option: the third.

**Consequences.** A host that joins label and description in another form is refused, and the call is denied again. So is a description with outer spaces, or one long enough for the host to cut: the comparison stays exact. A question that does not have exactly one option labelled `Approve once` records nothing.
