---
status: accepted
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-reset-hook-scanned-file — A test resets a file in a scanned folder by moving it aside

In the context of tests that reuse one ledger file inside the plans folder that a hook reads, facing the last `set_aside "$LEDGER"` of `spawn-ledger-report.test.sh` whose place has no recorded rule, the decision is that a test empties or replaces such a file only by moving it aside with `set_aside` from `smith-ctx-claude/scripts/tests/lib/set-aside.sh` and writing a new one, and against truncating it with a redirect or erasing it, to achieve a reset that can be undone and that adds no erasing call, accepting one moved file per reset in a fresh `mktemp -d` folder.

**Context.** The ledger is read by the reporter and written by the guard, so a case must start from a known file. `set_aside` moves the file into a new temporary folder and is checked for failure by its callers. The five calls of the file (lines 140, 144, 151, 179, 193) each separate a case from the one before, and the last one precedes the sub-folder case.

**Decision drivers.** Every operation can be undone; no erasing call; the smallest change.

**Considered options.**

- Move aside with `set_aside`, then write. Pro: undoable, already used by the tests. Con: one temporary folder per reset.
- Truncate with `: > file`. Pro: no new folder. Con: the content is lost and the reset cannot be undone.
- Use a new ledger path per case. Pro: no reset. Con: the reporter derives the path from the checkout, so each case would need its own repository.

**Decision outcome.** Chosen option: move aside, because it keeps every reset undoable and changes no line.

**Consequences.** The last `set_aside "$LEDGER"` stays. A test that resets a file inside a folder a hook scans follows the same form.
