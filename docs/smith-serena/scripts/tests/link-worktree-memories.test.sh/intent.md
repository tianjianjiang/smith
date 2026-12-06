# Intent: fixtures of link-worktree-memories.test.sh that fail silently

## Problem

`smith-serena/scripts/tests/link-worktree-memories.test.sh` builds its
fixtures in a temporary folder and in git worktrees, and three of those steps
do not stop the test when they fail:

- The fixture root is made with `TMP=$(cd "$(mktemp -d)" && pwd -P)`. When
  `mktemp` fails, `$TMP` is empty and the fixture repositories are made at
  `/repo-a`, at the top of the filesystem, instead of in a temporary folder.
- `new_worktree` sends the error of `git worktree add` to `/dev/null` and
  returns success whatever happened, so a failed fixture shows up later as a
  misleading assertion failure.
- Two `mv` steps that move a fixture folder away are not checked.

## Proposed outcome

Each of these steps stops the test with a `FAIL:` line that names the fixture,
and git's own error stays visible.

## Affected users and systems

Whoever runs `smith-serena/scripts/tests/link-worktree-memories.test.sh`, and
`smith-serena/scripts/tests/run-all.sh` that calls it.

## Constraints

The hook under test, `smith-serena/scripts/link-worktree-memories.sh`, does not
change. The assertions of the test do not change.

## Open questions

None.

## Out of scope

- `new_repo` of the same file: its `git init` and commit are not checked
  either; the item named only the fixture root and `new_worktree`.
- The spaced-path fixture (`.claude/worktrees/with space`) calls
  `git worktree add` directly, with `2>/dev/null` and no check.
- `smith-serena/scripts/tests/uv-tool-health-check.test.sh` makes its root
  with an unchecked `TMP=$(mktemp -d)`; it is another test file.
