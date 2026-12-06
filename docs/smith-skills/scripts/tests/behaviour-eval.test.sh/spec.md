# Spec: hung removal is gone after the runner exits (behaviour-eval.test.sh)

Test: `smith-skills/scripts/tests/behaviour-eval.test.sh`, case
`cleanup-step-hangs`.

## BE-1 Hung removal stopped

When the runner has exited after two SIGTERMs while a container removal
hangs, the test shall fail if the process recorded in `$CONTROL/rm-started` is
alive.

- Given the fake removal hangs and has written its process id
- When the runner receives two SIGTERMs and exits
- Then `kill -0` on that id fails, and the case prints
  `FAIL: cleanup-step-hangs: the hanging removal outlived the runner` if it
  succeeds.

## BE-2 No stray process

If the test finds that process alive, then it shall stop it with
`stop_hanging_removal` before it reports the failure.

- Given a runner that leaves the removal running (stand-in)
- When the case fails
- Then the process is no longer alive when the test ends.

## BE-3 Healthy run unchanged

While the runner stops the removal, the test shall pass.

- Given no change to the runner
- When the test runs
- Then it ends with its usual success line.
