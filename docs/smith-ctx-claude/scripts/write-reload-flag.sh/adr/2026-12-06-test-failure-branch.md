---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-test-failure-branch — The failure branch is tested with a stand-in mv

In the context of `write-reload-flag.sh`, whose failure branch moves the temp file out of the plans folder and exits 1, facing a branch that no test runs and that was checked once by hand, the decision is to add a test that puts a failing `mv` on `PATH` for a `.pending-memory-restore-*` destination, and against leaving the branch as checked by hand and against a test that edits the script, to achieve a branch that a later change cannot break unnoticed, accepting that the stand-in depends on the destination name.

**Context.** The branch exists because a half-written or stranded temp file in the plans folder could be read as a flag. The success path is run elsewhere; the checkpoint script's test replaces the script by a stub.

**Decision drivers.** A test must fail when the behaviour breaks; no change to the script; nothing erased by the test.

**Considered options.**

- A stand-in `mv` on `PATH`: Pro: runs the real script, fails only the one rename. Con: tied to the destination name.
- Leave the hand check: Pro: no new file. Con: nothing fails when the branch breaks.
- Make the plans folder unwritable: Pro: no stand-in. Con: it fails the temp file too and a run as root ignores it.

**Decision outcome.** Chosen option: the stand-in `mv`, because it exercises the real script and fails exactly one step.

**Consequences.** A change to the failure branch must keep the test passing or change it in the same commit. The test also covers the case where `mktemp -d` fails as well.
