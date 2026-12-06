# Intent: a hung removal must not outlive the runner (behaviour-eval.test.sh)

## Problem

The case `cleanup-step-hangs` of `smith-skills/scripts/tests/behaviour-eval.test.sh`
starts a fake container removal that hangs, sends the runner two SIGTERMs and
checks that the runner exits. It never checks that the hanging removal itself
(the process whose id the fake writes to `$CONTROL/rm-started`) has stopped.
A runner that exits and leaves that process behind passes, and the process
stays on the machine.

## Proposed outcome

The case fails when the process of `$CONTROL/rm-started` is still alive after
the runner has exited. The test stops such a process the way it already stops
one on its other failure paths, so none is left behind.

## Affected users and systems

Whoever runs `smith-skills/scripts/tests/behaviour-eval.test.sh` or
`smith-skills/scripts/tests/run-all.sh`. The runner is not changed.

## Constraints

Test-only change. The check uses `kill -0` and no erasing command.

## Open questions

None.

## Out of scope

- Other cases that start the fake removal: only `cleanup-step-hangs` is
  named.
