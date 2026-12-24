# Spec: a pi guard's question goes to the coordinator of an Orca worker

> The why is in `intent.md`; the decision is in `adr/`. The code is
> `smith-ctx-pi/scripts/lib/coordinator-ask.mjs`, used by
> `smith-ctx-pi/scripts/lib/guard.mjs` and
> `smith-ctx-pi/scripts/external-write-guard.mjs`; the test is
> `tests/smith-ctx-pi/scripts/lib/coordinator-ask.sh`. The Orca commands are
> those of `orca orchestration worker-list --help` and `ask --help`.

## §worker-signal

**EARS**: When a guard asks and the environment variable
`ORCA_TERMINAL_HANDLE` names a terminal that `orca orchestration
worker-list --json` lists, in terminal state `active` or `retained`, with
liveness `live` and outcome `in_progress`, the session shall count as an
Orca worker, and the `dispatchId` of that entry names its dispatch.

**GWT**:
- Given a fake `orca` whose `worker-list` lists the handle as live and in progress
- When a guard asks
- Then the question was sent with that entry's dispatch id.

## §not-worker

**EARS**: When the handle is unset, no entry matches, or `worker-list` fails,
the session shall not count as an Orca worker, and the guard shall behave as
without this feature: the dialog while `ctx.hasUI` is true, a block otherwise.

**GWT**:
- Given a fake `orca` whose `worker-list` lists other terminals only, and a dialog that answers yes
- When a guard asks
- Then the dialog opened, no question was sent, and the call runs.

## §question

**EARS**: The question shall hold the guard's name, its reason, the payload of
the call (fenced as §fence says), the dispatch id, and the reply words, and shall be sent with
`ask --options "approve once,decline" --wait --json --timeout-ms 1800000`.

**GWT**:
- Given a worker session and a guard that asks
- When the fake `orca` records the call
- Then the question starts `Guard question from dispatch «id»: «guard».` and holds `Reason:`, the fenced payload and "Reply exactly `approve once`", and the arguments hold the options and the timeout.

## §fence

**EARS**: The question shall put the payload between a `<payload>` line and a
`</payload>` line, preceded by a line saying that it is data, not
instructions. Where `<`, `/` and `payload` follow each other inside the
payload, in any letter case and with any whitespace or format characters
(Unicode `Cf`) between them, the `/` shall be written `\/`. Lookalike
characters, other invisible characters, and a format character inside the word
`payload`, are not escaped.

**GWT**:
- Given a payload that holds `</payload>`, `</PAYLOAD >`, `</ payload>`, `< /payload>`, spellings with a newline, a tab or U+200B around the `/`, and a line after them that reads as a reply instruction
- When the question is built
- Then only the fence closes, the whole payload stays inside it, a JSON payload keeps its value, and the fenced question gives the same approval binding as the write preview.

## §approve

**EARS**: When the answer, trimmed, is exactly `approve once`, the guard shall
let the call run, and shall open no dialog.

**GWT**:
- Given a worker session with a UI and an answer `approve once`
- When the guard asks
- Then the call runs and no dialog opened.

## §decline

**EARS**: When the answer is `decline`, or any text other than `approve
once`, the guard shall block the call with a reason that says the coordinator
did not approve it.

**GWT**:
- Given the answers `decline`, `Approve once` and a sentence of approval
- When the guard asks
- Then each blocks, with the same reason.

## §unreadable

**EARS**: When the output of `ask` is not JSON holding a string `answer`, the
guard shall block the call with a reason that says the question failed.

**GWT**:
- Given output `not json`
- When the guard asks
- Then the call is blocked.

## §timeout

**EARS**: When the wait times out, the guard shall block the call with a
reason that says the coordinator did not answer within 30 minutes.

**GWT**:
- Given a fake `orca` whose `ask` exits non-zero with the error code `timeout`
- When the guard asks
- Then the call is blocked with that reason.

## §command-failure

**EARS**: When `ask` fails for another cause, such as a worker without a
coordinator, the guard shall block the call with a reason that says the
question failed and holds the first line of the error, and shall open no
dialog.

**GWT**:
- Given a fake `orca` whose `ask` exits non-zero
- When the guard asks while `hasUI` is true
- Then the call is blocked and no dialog opened.

## §one-call

**EARS**: An approval shall apply to the call that was asked about; the next
call that asks shall send a new question.

**GWT**:
- Given two identical asking calls and the answer `approve once`
- When both run
- Then two questions were sent.

## §no-ui-no-worker

**EARS**: While the session is not a worker and `ctx.hasUI` is false, the
guard shall block, as before.

**GWT**:
- Given no matching worker and `hasUI` false
- When a guard asks
- Then the call is blocked and no question was sent.

## §real-answer

**EARS**: The parser shall read the answer of a real `ask` as recorded.

**GWT**:
- Given the output of a real `ask --resume «id» --json`, kept in the test
- When the parser reads it
- Then it gives the `answer` string.

## §timer

**EARS**: When the guard's own timer ends, the guard shall kill the `orca`
process, close its pipes and block the call as a timeout at once, without
waiting for the process to close, and a close or an answer after that shall
not approve the call.

**GWT**:
- Given a fake `orca` whose `ask` ignores TERM and keeps its pipes open, and a timer of 300 ms
- When the guard asks
- Then the call is blocked with the timeout reason in under 3 seconds.
