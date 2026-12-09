---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-wrong-shape-fails-open — Unreadable or wrong-shape hook input ends the hook with status 1

In the context of hooks that read their input through `readHookInput`, facing input that is unreadable, not valid JSON, or valid JSON that is not an object, the decision is for writing a note to standard error and exiting with status 1, and against returning `null` after the note and against exit status 2, to achieve a failure that the transcript shows without a new way for a hook to stop work, accepting that the tool call proceeds unchecked.

**Context.** `readHookInput` returned `null` after a note on standard error, and every caller treated `null` as "nothing to decide" and exited 0. Claude never sees the standard error of a hook that exits 0, so the note reached nobody. Any other status than 0 and 2 is a non-blocking error: the call proceeds and the transcript shows "«hook» hook failed" with the standard error under it (https://code.claude.com/docs/en/hooks, "Exit code output", read 2026-12-09).

**Decision drivers.** A hook's own input problem must not stop the user's work; the cause must be visible; the note text is asserted by other tests; one change in the shared reader covers every guard.

**Considered options.**

- Note, then exit 1. Con: the tool call proceeds unchecked, and a guard registered with `onFailure: "block"` would block.
- Note and return `null`. Con: the exit status is 0, so the note is not shown.
- Block with exit status 2 through `blockWithError`. Con: one odd payload from a changed harness would stop every tool call.

**Decision outcome.** Chosen option: note, then exit 1, because it is the only option that is both visible and non-blocking.

**Consequences.** `readHookInput` no longer returns for input it rejects; the 21 guards that call it exit 1 for such input; `attribution-guard.sh`, which turns every status other than 0 and 2 into 2, passes status 1 through for this case; `askuserquestion-arity.mjs` already uses the shared reader.
