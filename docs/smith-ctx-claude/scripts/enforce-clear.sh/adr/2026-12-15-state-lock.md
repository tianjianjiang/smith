---
status: proposed
date: 2026-12-15
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-15-state-lock — Serialise the events of one session's state record with a directory lock

In the context of `smith-ctx-claude/scripts/ctx-reset-state.sh`, facing two overlapping stops that can both read `checkpointed` and both answer `dispatch`, the decision is to take a lock around the read, the decision and the write of every event, made with `mkdir` on a sibling of the state file, and against `flock` and against a write-once check after the fact, to achieve at most one dispatch per checkpoint on macOS and Linux, accepting a short wait on a busy record and no dispatch when the lock cannot be taken.

**Context.** The script reads the record, decides, and rewrites it by a temporary file and `mv`. The rewrite is atomic, but nothing joins the read to the write, so two processes can decide from the same record. `flock` is not installed on macOS by default.

**Decision drivers.** At most one successor per checkpoint; the same behaviour on both CI systems; no new dependency; no erasing command.

**Considered options.**

- `mkdir «state file».lock` with the owner's process id inside; a lock whose process is gone is moved aside with `move_file_to_temp`; a wait of about five seconds, then `unspecified`. Pro: `mkdir` is atomic on both systems.
- `flock`. Con: missing on macOS by default.
- A compare-and-swap on the `mv`. Con: `mv` cannot refuse to replace on both systems without more code.

**Decision outcome.** Chosen option: the `mkdir` lock. When the lock cannot be taken in time the event answers `unspecified`, which the hook reads as no dispatch.

**Consequences.** Every event of one session waits for the one before it; the wait is short because an event is a few file operations. A process killed while holding the lock leaves a directory that the next event moves aside once the recorded process id is gone. Recovery takes its own guard, `mkdir «state file».lock.recover`, and judges the holder gone again inside it, so an event that saw the old holder never moves a lock that a newer event has taken. The guard is held for the check and the move only; a guard older than one minute is moved aside, as a lock without a process id is. What remains: a process killed inside the guard blocks recovery for that minute, and events that find the lock held answer `unspecified` meanwhile; and because a stale guard is judged by its age and then moved in a second step, two events that both find it stale can move aside a fresh guard a third event has just taken, so two recoveries may overlap and start a second successor, which the user can close. A release moves the lock directory to the system temporary folder, because no command here erases. `enforce-clear.sh` is unchanged by it.
