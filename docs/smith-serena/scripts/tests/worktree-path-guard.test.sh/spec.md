# Spec: fixtures and block reasons of worktree-path-guard.test.sh

Test: `smith-serena/scripts/tests/worktree-path-guard.test.sh`. Hook under
test: `smith-serena/scripts/worktree-path-guard.mjs`.

## WP-1 Fixture root

If the temporary folder for the fixtures cannot be made or entered, then the
test shall stop with a `FAIL:` line and shall create no fixture.

- Given `mktemp` fails (a stub earlier on `PATH` exits 1)
- When the test runs
- Then it prints `FAIL: fixture root: mktemp failed`, exits 1, and no
  repository exists at `/repo-a` or in the current folder.

## WP-2 Gone worktree moved away

If the directory of the `gone` fixture worktree cannot be moved away, then the
test shall stop with a `FAIL:` line that names the fixture.

- Given `mv` fails (a stub earlier on `PATH` exits 1)
- When the test reaches the gone-worktree case
- Then it prints
  `FAIL: fixture: worktree directory could not be moved away` and exits 1.

## WP-3 Block reasons are asserted

When the test expects a block, it shall also assert the reason for these
cases: `replace_in_files` without a path, `replace_in_files` with a null path,
and a path into a worktree outside Serena's root.

- Given a session in a worktree of `repo-a` and Serena rooted at `repo-a`
- When `replace_in_files` is called without `relative_path` (and again with
  `null`)
- Then the hook exits 2 and stderr holds `relative_path=".claude/worktrees/one"`.
- Given Serena rooted below the repository top and a worktree of the same
  repository outside that root
- When `replace_in_files` names a path in that worktree
- Then the hook exits 2, stderr names the built-in Edit/Write with absolute
  paths, and stderr holds no `relative_path="`.

## WP-4 Healthy run unchanged

While the fixtures can be made, the test shall run every assertion as before.

- Given no stub
- When the test runs
- Then every line is `PASS` or the run ends with `SKIP` for a missing tool,
  and no line is `FAIL`.
