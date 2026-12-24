# Intent: a pi guard's question goes to the coordinator of an Orca worker

## Problem

A pi guard that asks opens a dialog in the terminal of the pi session. When
that session is an Orca worker, nobody watches that terminal: the worker
stops at the dialog until a person finds it, although the worker's
coordinator is the party that answers its questions.

## Proposed outcome

- When a pi guard asks and the session is an Orca worker with a
  coordinator, the guard sends the question, with the payload of the call,
  to the coordinator and holds the call until the answer.
- The question marks the payload as data, not instructions, and a closing tag
  in the payload, also one spaced out or holding format characters around its
  `/`, is escaped so that it does not end that mark.
- An approval lets that one call run. Any other answer, no answer and a
  failure to ask block the call, and the reason says which.
- A pi session that is not an Orca worker keeps the dialog; with no dialog
  and no coordinator the call is blocked, as before.

## Affected users and systems

- Coordinators of Orca workers, who receive the questions, and the owner
  they forward them to.
- `smith-ctx-pi/scripts/lib/coordinator-ask.mjs` (new),
  `smith-ctx-pi/scripts/lib/guard.mjs`,
  `smith-ctx-pi/scripts/external-write-guard.mjs`, their tests under
  `tests/smith-ctx-pi/scripts/`, and `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- An approval applies to one call; no approval stands for later calls.
- A guard that cannot get a clear approval blocks (fail closed).
- The Claude Code hooks are not changed: their questions go through Claude
  Code's own permission prompt.
- An Orca worker is recognised only by what the Orca command line reports,
  not by a guessed signal.

## Open questions

None.

## Out of scope

- The Claude Code hooks (a later change if wanted).
- How a coordinator decides: within what the owner delegated, or by
  forwarding the question to the owner.
- A standing approval.
