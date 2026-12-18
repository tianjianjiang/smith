---
status: proposed
date: 2026-12-15
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-15-keep-older-path — Keep the file-time path of `eligible_restore_flags`

In the context of the successor dispatch of `enforce-clear.sh`, facing an older path that compares the times of `.pending-reload-«key»` and `.pending-memory-restore-*` files, the decision is to keep it unchanged, and against removing it, to achieve a dispatch for the sessions the state record cannot answer, accepting a second mechanism in the hook.

**Context.** The path runs only for a session the state holds no record of: a stop without a session id, or a session id with no `.ctx-reset-state-«session id»` file (`docs/smith-ctx-claude/scripts/enforce-clear.sh/spec.md`, "Stop hook states"). It also serves a session blocked at the threshold that has not yet started a checkpoint, with the notices `SMITH_CTX_NO_CHECKPOINT`, `SMITH_CTX_CONTEXT_NO_LONGER_CRITICAL` and `SMITH_CTX_CONTEXT_UNMEASURED`. `write-checkpoint.sh` sends no state event when it has no session id.

**Decision drivers.** The least change; no session loses a dispatch or a notice it has today.

**Considered options.**

- Keep the path. Pro: no code. Con: two mechanisms.
- Remove it. Con: the sessions above get no dispatch and none of the three notices.

**Decision outcome.** Chosen option: keep it. It shares `launch_successor` with the state path, so it follows the same launcher and the same profile guard.

**Consequences.** `intent.md` of `docs/smith-ctx-claude/scripts/enforce-clear.sh/` no longer lists its removal as undecided.
