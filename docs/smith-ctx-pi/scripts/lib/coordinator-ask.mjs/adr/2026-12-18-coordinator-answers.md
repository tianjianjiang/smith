---
status: accepted
date: 2026-12-18
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-18-coordinator-answers — An Orca worker's guard question goes to its coordinator

In the context of pi guards that ask, facing a pi session that is an Orca worker whose terminal nobody watches, the decision is for sending the question, with the payload of the call, to the coordinator with `orca orchestration ask --wait` and for letting the call run once on the exact reply `approve once`, and against the dialog in the worker's terminal, against a standing approval and against a dialog fallback when the question fails, to achieve answers where the party that decides is, accepting a wait of up to 30 minutes and a block when the coordinator does not answer.

**Context.** The "ask" branch of the frame ([2026-12-16-ask-in-dialog-or-block](../../guard.mjs/adr/2026-12-16-ask-in-dialog-or-block.md)) and the external-write guard ([2026-12-09-pi-confirm-dialog](../../../external-write-guard.mjs/adr/2026-12-09-pi-confirm-dialog.md)) take the yes in the dialog of the pi session. An Orca worker's coordinator answers its questions, and nobody reads the worker's own terminal. For Orca workers, this decision replaces the dialog as the place of the yes in those two records; for every other session they stand. Orca sets `ORCA_TERMINAL_HANDLE` in every terminal it opens, not only a worker's, so the variable alone does not show a worker; `orca orchestration worker-list --json` lists each worker's terminal with its liveness and outcome.

**Decision drivers.** The yes comes from the party that decides for the worker; one approval is one call; fail closed; no signal guessed.

**Considered options.**

- The dialog in the worker's terminal. Con: the worker stops until a person finds it.
- A question to the coordinator, answered exactly `approve once` or `decline`, any other reply a decline. Pro: no free text is read as consent.
- A dialog when the question fails. Con: it brings back the stop the change removes.
- A wait without a limit. Con: `ask --wait` accepts at most 30 minutes per wait.

**Decision outcome.** Chosen option: the question to the coordinator, in `smith-ctx-pi/scripts/lib/coordinator-ask.mjs`, used by the frame and by the external-write guard. A session is a worker when `worker-list` lists the terminal named by `ORCA_TERMINAL_HANDLE` as live and in progress, in state active or retained; otherwise the dialog stays. The wait is 30 minutes, the most the command allows. The no-timeout rule of the dialog concerns a person at the terminal; a coordinator may itself wait for the owner, so the guard sets no limit of its own beyond that of the command. A timeout, a failed command and an answer that is not exactly `approve once` block the call.

**Consequences.** A worker whose coordinator is gone blocks its asking calls instead of stopping at a dialog. A late answer, after the timeout, changes nothing, since the call is already blocked. The Claude Code hooks are unchanged.
