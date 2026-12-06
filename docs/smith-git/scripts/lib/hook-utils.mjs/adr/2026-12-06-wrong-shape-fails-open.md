---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-wrong-shape-fails-open — Wrong-shape hook input is reported and read as no input

In the context of hooks that read their input through `readHookInput`, facing valid JSON that is not an object, the decision is for writing a note to standard error and returning `null`, and against blocking the tool call, to achieve a visible reason without a new way for a hook to stop work, accepting that the hook does nothing for that input.

**Context.** `readHookInput` already returns `null` with a note for unreadable and unparsable input, and every caller treats `null` as "nothing to decide". Parsed `null`, arrays, numbers and strings were returned as they were and passed without a note.

**Decision drivers.** A hook's own input problem must not stop the user's work; callers already handle `null`; the note text for unreadable input is asserted by other tests.

**Considered options.**

- Note on standard error and return `null`. Con: the tool call proceeds unchecked.
- Block with exit status 2 through `blockWithError`. Con: a harness change that sends one odd payload would stop every tool call.
- Leave as is. Con: the cause stays invisible.

**Decision outcome.** Chosen option: note and return `null`, because it reuses the path callers already handle and changes no exit status.

**Consequences.** `readHookInput` gains one check; `askuserquestion-arity.mjs` drops its private copy and imports the shared one; the note for wrong shape begins `hook input unreadable:` like the existing one.
