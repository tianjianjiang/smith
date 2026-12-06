# Spec: fixtures of link-worktree-memories.test.sh

Test: `smith-serena/scripts/tests/link-worktree-memories.test.sh`. Hook under
test: `smith-serena/scripts/link-worktree-memories.sh`.

## LM-1 Fixture root

If the temporary folder for the fixtures cannot be made or entered, then the
test shall stop with a `FAIL:` line and shall create no fixture.

- Given `mktemp` fails (a stub earlier on `PATH` exits 1)
- When the test runs
- Then it prints `FAIL: fixture root: mktemp failed`, exits 1, and no
  repository exists at `/repo-a` or in the current folder.

## LM-2 Fixture worktree

If `git worktree add` fails while a fixture worktree is made, then the test
shall stop with a `FAIL:` line that names the fixture and shall keep git's
error visible.

- Given `git worktree add` fails (a stub earlier on `PATH` fails that
  subcommand and prints a message)
- When the test makes its first fixture worktree
- Then it prints that message and `FAIL: fixture worktree missing`, and exits
  1 before it runs the hook.

## LM-3 Fixture folder moved away

If a fixture folder cannot be moved away, then the test shall stop with a
`FAIL:` line that names the fixture.

- Given `mv` fails (a stub earlier on `PATH` exits 1)
- When the test reaches the step that moves the `.serena` folder of `repo-b`
- Then it prints `FAIL: fixture: repo-b .serena could not be moved away` and
  exits 1.

## LM-4 Healthy run unchanged

While the fixtures can be made, the test shall run every assertion as before.

- Given no stub
- When the test runs
- Then every line is `PASS` and the last line is `ALL PASS: link-worktree-memories`.
