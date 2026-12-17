---
status: proposed
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-advisories-append-to-result — A pi advisory is appended to the result of the tool call

In the context of the advisory hooks of Claude Code that add a note to a tool call, facing pi events that can block, mutate or notify, the decision is for appending the note as a text block to the result in `tool_result`, and against a dialog, against a custom message per call and against nothing but a notice, to achieve a note that the agent reads in its next turn and the user sees with the result, accepting that an advisory about an edit appears after the edit.

**Context.** The Claude Code advisories fire before or after a call and put their text in `additionalContext`. Pi's `tool_call` cannot add text; `tool_result` can modify the result ("Can modify result", pi docs, Tool Events). The owner ruled that the advisory kinds use `tool_result`, `before_agent_start` and `agent_before_settle` and not `input`.

**Decision drivers.** The agent has to see the note; no dialog for an advisory; the original result stays intact.

**Considered options.**

- Append a text block to the result. Pro: seen by agent and user with the result; keeps `isError` and details.
- A custom message per call. Con: one more message in the session for each call.
- A notice only. Con: the agent does not see it.

**Decision outcome.** Chosen option: append a text block to the result, in `smith-ctx-pi/scripts/lib/advisory.mjs`. A failing advisory changes nothing and shows one notice while a UI exists; it does not block, since pi continues after an error in a `tool_result` handler.

**Consequences.** An advisory about an edit comes after the edit, not before it. The user and the agent read the same text.
