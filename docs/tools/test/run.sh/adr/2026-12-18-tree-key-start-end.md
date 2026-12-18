---
status: proposed
date: 2026-12-18
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-18-tree-key-start-end — the record is keyed on the git tree id, taken at the start and the end of the run

In the context of tying a full-run record to the code that was tested, facing rebases that keep a patch identifier and files that change while tests run, the decision is to key the record on the git tree id of the working tree (computed in a temporary index from `HEAD`, the changes to tracked files and the untracked files git does not ignore), to compute it at the start and again at the end of the run, and to record `FAIL` with `reason=tree-changed` and the start tree when the two differ, and against a patch identifier and against the commit id, to achieve a key that equals `HEAD^{tree}` once the tested content is committed, accepting that a test which writes into the working tree makes every run fail.

**Context.** A commit id changes on a reword that leaves the tested files unchanged; a patch identifier survives a rebase onto new files. The tree id changes exactly when file content changes.

**Decision drivers.** The key must be computable for uncommitted work (the runner) and for a commit (the probe) with the same value; it must change when any tested file changes.

**Considered options.**

- Tree id, at start and end. Pro: content only; detects a change during the run. Con: a test that dirties the tree fails the run.
- Tree id at the start only. Pro: simpler. Con: a file edited during the run is attested as tested.
- Commit id or patch identifier. Pro: no temporary index. Con: wrong for uncommitted work, a reword or a rebase.

**Decision outcome.** Chosen option: tree id at the start and the end, because it ties the record to content and cannot attest a tree that changed under the run.

**Consequences.** The probe compares `HEAD^{tree}` with `tree` and refuses a checkout with uncommitted changes. The temporary index lives in the runner's own temporary folder and leaves the real index unchanged.
