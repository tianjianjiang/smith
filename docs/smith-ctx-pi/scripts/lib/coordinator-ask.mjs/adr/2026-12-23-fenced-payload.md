---
status: accepted
date: 2026-12-23
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-6"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-23-fenced-payload — The payload of the coordinator question is fenced as data

In the context of the question a pi guard sends to the coordinator of an Orca worker, facing a payload that comes from the judged call and is read by a coordinator that may be an agent, the decision is for fencing the payload between `<payload>` and `</payload>` after a line saying it is data, not instructions, with a closing tag inside it escaped, and against the bare `Payload:` line, to achieve a visible border between the guard's words and the words of the call, accepting that an escaped payload differs from the call in those characters.

**Context.** [2026-12-18-coordinator-answers](2026-12-18-coordinator-answers.md) sends the payload of the call to the coordinator, and put it after the label `Payload:` with no end. A payload of several lines, such as the preview of an external write, could hold a line that reads as part of the question.

**Decision drivers.** The payload cannot end its own fence; the fenced question gives the same approval binding as the write preview; a small change.

**Considered options.**

- The `Payload:` line as before. Con: nothing marks where the payload ends.
- The fence with the `/` written `\/` where `<`, `/` and `payload` follow each other, in any letter case, with any whitespace or format characters between them. Pro: it covers the spaced and zero-width spellings of the closing tag, and in JSON `\/` is `/`, so a JSON payload keeps its value. Con: Lookalike characters, other invisible characters, and a format character inside the word `payload`, are not escaped.
- Escaping every `<`. Con: it changes markup that the coordinator has to judge as written.

**Decision outcome.** Chosen option: the fence with the escaped closing tag, in `questionText` of `smith-ctx-pi/scripts/lib/coordinator-ask.mjs`, for every guard that asks a coordinator.

**Consequences.** The answer and its parser are unchanged. The fence is a mark for the reader, not an enforcement: a coordinator can still follow text inside it. The reason given by the guard stays outside the fence.
