# Intent: the frame of the pi advisories

## Problem

Several pi extensions add a short message to the result of a tool call. Written
separately they would differ in how they add it and how they fail.

## Proposed outcome

- `smith-ctx-pi/scripts/lib/advisory.mjs` gives each advisory extension the same handling: the message is appended as a text block after the original content, a failure changes nothing and is said once while a UI exists.

## Affected users and systems

- People who run pi with the advisory extensions installed.
- `smith-ctx-pi/scripts/lib/advisory.mjs` (new) and the extensions that use it.

## Constraints

- An advisory never blocks and opens no dialog.
- The frame names no Claude Code folder, file or variable.

## Open questions

None.

## Out of scope

- The judgement of each advisory; that is the core's.
