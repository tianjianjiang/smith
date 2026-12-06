---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-plan-state-per-session — Plan state keyed by process and directory

In the context of the plan state file that the plan hooks share, facing sessions in one directory that hand each other's plans over, the decision is to key the file by the Claude Code process id and the directory, as `session_key` does, and against keeping the directory-only key with an owner check, to achieve one plan record per session that survives `/clear` and `/compact`, accepting that a restarted process starts without a record.

**Context.** `plan_state_key` hashed the directory alone so that a record outlived a new process id after `/compact`. The process does not change on `/clear` or `/compact` (`smith-ctx-claude/scripts/on-session-compact.sh`, `smith-mode-plan-claude/references/HOOKS.md` "Line 5 says WHOSE checkpoint it is"), so the directory-only key bought sharing nobody asked for.

**Decision drivers.** One session never reads or overwrites another's record; the smallest change; no new file or field.

**Considered options.**

- Key by process id and directory: `plan_state_key` takes the key of `session_key`. Pro: one function body changes; the reload flag already works this way. Con: a restarted process finds no record.
- Keep the directory-only key and store the owner's process id in the file. Pro: a restart finds the record. Con: two live sessions still share one file and overwrite each other; every reader needs a liveness check.
- Keep the key and compare the session id on line 1. Pro: none that holds. Con: `/clear` issues a new session id, so the comparison rejects the session's own record.

**Decision outcome.** Chosen option: key by process id and directory, because it removes the shared file instead of policing it, and the case it gives up, a restarted process, is the one `newest_adoptable_plan` already serves.

**Consequences.** A session that continues in a new process finds no record of the directory: the successor that `dispatch_successor_session` in `smith-ctx-claude/scripts/enforce-clear.sh` starts with `claude --bg`, and a later resume. It gets its plan from the restore prompt where there is one, and otherwise from `newest_adoptable_plan`, which with several plans in one scope can name another plan than the one the earlier process worked on. State files written before this change are never read again and age out after 24 hours. Background jobs, which run as their own process, no longer share a record with the interactive session in the same directory. `write-checkpoint.sh` must name the Claude process id to find the record.
