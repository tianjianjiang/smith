---
status: accepted
date: 2026-12-24
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-6"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-24-parallel-backend-write — Both backends are written at the same time

In the context of a checkpoint written to Serena and Basic-Memory, facing a wait for one backend before the other starts, the decision is to write both in parallel, report after both have finished, and restore whichever backend succeeded when the other fails, and against writing in sequence or keeping the successful write until a rerun, to achieve a shorter run with the same entries in both backends after a failure, accepting that a successful write can be undone and that the restore is one more write that can fail.

**Context.** `write-checkpoint.sh` wrote Serena first and rolled it back when Basic-Memory failed. A rerun with `at=«timestamp»` skips a backend that already holds the entry ([2026-12-17-retry-heading-identity](2026-12-17-retry-heading-identity.md)). On 2026-12-24 the maintainer chose rollback in both directions.

**Decision drivers.** Every failure of either backend is reported. Both backends hold the same entries after an ordinary failure. No new dependency.

**Considered options.**

- Parallel writes, rollback in both directions.
- Parallel writes, the successful backend kept, rerun with `at=`. Con: after a plain failure the backends differ until a rerun.
- Sequential writes. Con: the second backend waits for the first.

**Decision outcome.** Chosen option: parallel writes with rollback in both directions. Each backend still restores itself on its own failed write; a restore that fails is reported; a backend skipped by `at=` is never rolled back.

**Consequences.** A Serena failure no longer stops the Basic-Memory write; that write is undone afterwards. Lines of the two backends can interleave on stderr, and each line the script itself prints names its backend or its file. A run interrupted between the two writes can leave one backend an entry ahead, the Serena write may still finish in the background, and a rerun with `at=«timestamp»` after it has ended completes the checkpoint.
