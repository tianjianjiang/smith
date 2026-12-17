---
status: proposed
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-retry-heading-identity — The entry heading identifies a checkpoint retry

In the context of a checkpoint written to Serena and then to Basic-Memory, facing a run that dies between the two writes and leaves a duplicate entry on rerun, the decision is to reuse the entry's timestamp heading as the operation identifier, passed on a rerun as `at=«timestamp»`, and to skip each backend whose newest entry has that heading, and against a state file or a content comparison, to achieve a rerun that adds each entry once, accepting that a skipped backend keeps its older text when the retry's text differs.

**Context.** `write-checkpoint.sh` rolls Serena back on an ordinary Basic-Memory failure. A killed run or a failed restore leaves Serena one entry ahead, and a rerun generates a new heading, so it cannot tell that the first attempt wrote. `supersede_earlier_reload_flags` already acts only on a matching identity.

**Decision drivers.** No new state file, dependency or framework. A run without the argument keeps its behaviour. The caller of a retry is the only party that knows it is a retry.

**Considered options.**

- Heading as identifier, passed as `at=`.
- A state file with the operation id. Con: new state to keep and clean.
- Compare the text of the newest entry with the new one. Con: the Git line and session id differ on a retry, so the comparison fails on a true retry.

**Decision outcome.** Chosen option: the heading as identifier, because it is already in both documents and needs no new state.

**Consequences.** Two checkpoints in one second without `at=` still make two entries. A retry with different text leaves the skipped backend's older text. The concurrent-write race is unchanged.
