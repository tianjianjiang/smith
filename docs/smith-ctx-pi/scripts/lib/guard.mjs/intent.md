# Intent: the frame of the pi guards

## Problem

Each pi guard needs the same handling of a verdict: block, ask in a dialog,
block when no dialog exists, and block when the guard itself fails. Written
six times it would drift.

## Proposed outcome

- `smith-ctx-pi/scripts/lib/guard.mjs` gives each guard that handling, so a
  guard file holds only what it judges.
- The texts a user sees are the same for every guard.

## Affected users and systems

- People who run pi with the guards installed.
- `smith-ctx-pi/scripts/lib/guard.mjs` (new) and the guard files that use it.

## Constraints

- A guard that cannot ask the user blocks.
- The dialog waits until it is answered: no timeout.
- The frame names no Claude Code folder, file or variable.

## Open questions

None.

## Out of scope

- The decision of each guard; that is the core's.

## Addition of 2026-12-18

An ask of a guard in an Orca worker's session goes to the worker's
coordinator and not to a dialog; see `lib/coordinator-ask.mjs/intent.md`.
The constraint "The dialog waits until it is answered: no timeout" holds for
the dialog; the wait for a coordinator is bounded by the 30 minutes that
`orca orchestration ask --wait` allows.
