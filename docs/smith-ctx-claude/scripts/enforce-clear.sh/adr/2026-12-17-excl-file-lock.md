---
status: proposed
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:anthropic/claude-opus-4-6"]
reviewers: []
supersedes: ["2026-12-15-state-lock"]
superseded-by: []
---

# 2026-12-17-excl-file-lock — Replace the mkdir lock with an O_EXCL file lock and add a PID check to release

In the context of `smith-ctx-claude/scripts/ctx-reset-state.sh`, facing five CI failures on ubuntu-latest (bash 5.3.9, ext4, coreutils 9.7) where the stop lock dispatched more than once for one checkpoint, the decision is to replace the `mkdir` directory lock with a `set -C` (O_EXCL) file lock and have `release_lock` move the lock file only when it names this process, and against keeping `mkdir` and against an atomic-rename recovery, to achieve at most one dispatch per checkpoint, accepting the same stale-guard limit as before.

**Context.** The lock serialises the read, decision and write of one session's state record. The original lock used `mkdir` for atomic creation and a directory with a `pid` file inside. A diagnostic experiment (PR #564, 5 CI runs, 240 rounds per arm per run, 1200 rounds per arm total) showed the `mkdir` lock failing 7 times in 1200 overlapping-stop rounds (0.58%) while an O_EXCL file lock with the same logic failed 0 times. The cause inside `mkdir` on the CI runner was not determined. The diagnostic traces showed two processes both reporting `mkdir` success at attempt 0 within milliseconds, with no release or recovery event between them.

**Decision drivers.** At most one successor per checkpoint; the same behaviour on macOS and Linux CI; no new dependency; no erasing command; bash 3.2 compatible.

**Considered options.**

- `set -C; printf '%s\n' "$$" > "$LOCK_FILE"` (O_EXCL) with the holder's PID in the file, an O_EXCL recovery guard, and release that checks the PID. Pro: 0 failures in 1200 CI rounds; `set -C` works in bash 3.2.
- Keep `mkdir` with a PID check in release. Con: 7 failures in 1200 rounds; the PID check alone does not prevent the double holder because the failing process already holds the lock when release runs.
- Atomic-rename recovery (`mv -n` the stale lock to a unique name). Con: a live holder's lock can be briefly moved, allowing a double holder.

**Decision outcome.** Chosen option: the O_EXCL file lock. The lock file is `${STATE_FILE}.filelock`. `take_lock` creates it with `set -C` (O_EXCL). `release_lock` reads the PID from the file and moves it only when the PID matches `$$`. Recovery uses an O_EXCL guard file (`${LOCK_FILE}.recover`), re-checks the holder inside it, and moves the stale lock only while the guard is held.

**Consequences.** The `mkdir` directory lock and its `pid` file inside are replaced by a single file. The recovery structure (guard, re-check, move) is the same, with `set -C` replacing `mkdir` for the guard. A recovery that stalls for more than a minute can overlap a second one, which can move a live holder's lock; accepted because a recovery takes milliseconds (unchanged from the previous design). A holder that dies between the O_EXCL create and the PID write leaves an empty file; it is recovered after one minute by the age check, the same rule the previous design applied to a directory with no PID file. A `.lock` directory left by the old version stays in place and is ignored by the new code, which looks only for `.filelock` files. During an upgrade, an old and a new version of the script do not exclude each other: each uses its own lock path, so both can run on the same state file.
