---
status: proposed
date: 2026-12-20
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-20-timeouts-in-seconds — Each hook timeout is in seconds, at least ten times the longest measured run

In the context of seven handlers of `smith-ctx-claude/hooks.json` whose `timeout` is `5000`, `10000` or `30000`, and one handler with none, facing a Claude Code that counts `timeout` in seconds, the decision is to write each `timeout` in seconds as at least ten times the longest measured run of its script, and 600, the documented default, where no run could be measured, and against converting the figures alone and against removing the field, to achieve limits that are real and that no measured run reaches, accepting that a run is cancelled when it reaches its configured timeout, which is at least ten times the measured run.

**Context.** Claude Code documents the field as "Seconds before canceling" and gives a command handler 600 seconds when none is set (https://code.claude.com/docs/en/hooks, "Common fields" and "Timeouts", retrieved 2026-12-20), so `5000` allowed 5000 seconds, 83 minutes, and no hook has had a smaller limit in any profile. The same figures stood in every hand registration (`5000` from the first one, `10000` and `30000` first in `hooks.json`, with no text stating their unit). Read as seconds after dividing by 1000, `5` would leave `on-session-clear.sh`, which takes 2.8 s with 100 pending flags, less than the tenfold margin (28 s). No test reads the values; `tests/smith-ctx-claude/hooks.json.sh` checks that each is from 1 to 600.

**Decision drivers.** A limit is a real limit; no limit sits below the time its script takes; a figure that cannot be backed by a measurement stays at the documented default; the change is one value per handler and can be reverted.

**Considered options.**

- Divide each figure by 1000 (`5`, `10`, `30`). Pro: the figures as their writers wrote them. Con: 5 s for `on-session-clear.sh` is under the tenfold margin over its measured 2.8 s, so a slower machine or more flags would cancel it.
- Measure, and set ten times the longest run. Pro: a limit with a margin. Con: a measurement on one machine.
- Remove the field. Pro: the default is 600 s. Con: drops every limit.

**Decision outcome.** Chosen option: measure. Run times, longest of the runs, in a scratch folder on one machine (macOS), 2026-12-20:

| Handler | Longest path measured | Longest run | Value |
|---|---|---|---|
| `on-plan-exit.sh` | an active plan, flag, state and exit marker written (10 runs) | 0.14 s | 5 |
| `mark-session-restart.sh` (`clear` and `compact`) | `clear`, with a model (10 runs) | 0.13 s | 5 |
| `on-session-clear.sh` | 100 restore flags over 20 repositories (3 runs) | 2.8 s | 30 |
| `on-session-compact.sh` | a pending flag found last among 101 (5 runs) | 2.3 s | 30 |
| `link-worktree-memories.sh` | the first link in a linked worktree (1 run), a repeat (10 runs) | 0.09 s | 10 |
| `uv-tool-health-check.sh` | `uv tool install serena-agent --reinstall` in a scratch tool folder with an empty cache (1 run); the check that finds nothing broken, 0.06 s | 5.4 s | 60 |
| `enforce-clear.sh` | the successor launch (`orca agent launch`, `claude --bg`) was not measured: a live launch starts a session, and the tests use stubs | none | 600 |

**Consequences.** `enforce-clear.sh` keeps the default until a launch is timed. A run is cancelled when it reaches its handler's configured timeout, which is at least ten times the measured run. A run of `on-session-clear.sh` cut at 30 s between the rename of a flag and the restore directive leaves a `.mr-claimed.*` file, which the litter sweep of that script reports, so recovery stays possible.
