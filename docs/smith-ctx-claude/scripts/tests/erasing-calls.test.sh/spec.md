# Spec: erase scan gaps and cross-device move-aside

> The why is in `intent.md`; the decisions are in `adr/`. The code under
> test is the pattern and the judge in
> `smith-ctx-claude/scripts/tests/erasing-calls.test.sh` and
> `tools/test/helpers/move-aside.mjs`. The cases are rows of
> `smith-ctx-claude/scripts/tests/fixtures/erasing-calls/planted.tsv`, the
> other files of that folder, and `tests/tools/test/helpers/move-aside.sh`.

## §checkout-force-scanned

**EARS**: When tracked code holds `git checkout` with `-f`, a short-option
group containing `f`, `--force` or `.` as an argument, the scan shall count
the line as an erasing call.

**GWT**:
- Given planted lines `git checkout -f main`, `git checkout --force main`,
  `git checkout -qf main`, `git checkout .` and `git checkout main .`
  (shell), and the same forms as `execFileSync` arguments (JavaScript)
- When the scan reads the planted repository
- Then each line is reported as an unallowed erasing call (rows
  `checkout-force`, `checkout-force-long`, `checkout-force-combined`,
  `checkout-dot`, `checkout-ref-dot`, `checkout-force-in-javascript`,
  `checkout-dot-in-javascript`).

## §tag-delete-scanned

**EARS**: When tracked code holds `git tag` with `-d`, a short-option group
containing `d`, or `--delete`, the scan shall count the line as an erasing
call.

**GWT**:
- Given planted lines `git tag -d v1`, `git tag --delete v1` and
  `execFileSync("git", ["tag", "-d", name])`
- When the scan reads the planted repository
- Then each line is reported as an unallowed erasing call (rows
  `tag-delete`, `tag-delete-long`, `tag-delete-in-javascript`).

## §update-ref-delete-scanned

**EARS**: When tracked code holds `git update-ref` with `-d` or `--delete`,
also after other options, the scan shall count the line as an erasing call.

**GWT**:
- Given planted lines `git update-ref -d refs/heads/topic`,
  `git update-ref --delete refs/heads/topic` and
  `git update-ref -m "why" -d refs/heads/topic`
- When the scan reads the planted repository
- Then each line is reported as an unallowed erasing call (rows
  `update-ref-delete`, `update-ref-delete-long`,
  `update-ref-delete-after-message`).

## §near-forms-spared

**EARS**: While a line holds `git tag` without a delete option,
`git update-ref` without a delete option, a branch switch, a path that
begins with `.`, or a branch name that contains `force`, the
scan shall not count it.

**GWT**:
- Given the planted line `git tag v1; git tag -a v2 -m note; git tag -l;
  git update-ref refs/heads/x HEAD; git checkout main;
  git checkout ./file; git checkout fix-force; git checkout -b topic`
- When the scan reads the planted repository
- Then it reports no erasing call (row `safe-git-refs`).

## §restore-scanned

**EARS**: When tracked code holds `git restore` (with any option, so a call
that only unstages needs an allowlist entry) or `git checkout HEAD` followed
by a path, the scan shall count the line as an erasing call.

**GWT**:
- Given planted lines `git restore a` and `git checkout HEAD notes.txt`
- When the scan reads the planted repository
- Then each line is reported as an unallowed erasing call (rows
  `restore-path`, `checkout-head-path`).

## §removedirs-scanned

**EARS**: When tracked Python holds `os.removedirs`, the scan shall count
the line as an erasing call.

**GWT**:
- Given the planted line `os.removedirs(path)` in a `.py` file
- When the scan reads the planted repository
- Then it reports an unallowed erasing call (row `os-removedirs`).

## §malformed-allowlist

**EARS**: If an allowlist line has an empty file name, an empty substring,
an empty reason, a kind other than `mention` or `rebuildable`, or a number
of fields other than four, then the judge shall report it as malformed and
shall not use it.

**GWT**:
- Given `fixtures/erasing-calls/malformed.allowlist`, which holds one line
  of each of those five faults
- When the judge reads it
- Then it prints five `MALFORMED` lines.

## §unreadable-allowlist

**EARS**: If the allowlist cannot be read, then the judge shall report it as
unreadable.

**GWT**:
- Given an allowlist path that does not exist
- When the judge reads it
- Then it prints an `UNREADABLE` line.

## §checkout-exit

**EARS**: If the scan of a checkout finds an erasing line that the allowlist
does not cover, then `erasing-calls.test.sh` shall exit non-zero and name the
line; while every erasing line is covered, it shall exit zero and report the
number of allowlisted lines.

**GWT**:
- Given a planted repository whose `a.sh` holds `rm -f a`, run through
  `ERASING_CALLS_ROOT` and `ERASING_CALLS_ALLOWLIST`, once with an allowlist
  that covers the line and once with an empty allowlist
- When `erasing-calls.test.sh` runs against it
- Then the first run exits zero and prints `PASS (1 allowlisted lines)`, and
  the second exits non-zero and prints `FAIL: UNALLOWED a.sh:`.

## §move-aside-same-device

**EARS**: If the rename into the temporary folder fails with `EXDEV`, then
`moveAside` shall retry into a fresh folder beside the path and return the
new location.

**GWT**:
- Given a file, and a rename that fails with `EXDEV` for any destination
  under the temporary folder
- When `moveAside` moves the file
- Then the file sits, unchanged, in a fresh folder beside its old place, and
  `moveAside` returns that location.

## §move-aside-no-room

**EARS**: If both renames fail with `EXDEV`, then `moveAside` shall throw the
`EXDEV` error and leave the path in place; while the error is any other than
`EXDEV` or `ENOENT`, it shall throw it unchanged.

**GWT**:
- Given a file, and a rename that fails with `EXDEV` for every destination
- When `moveAside` moves the file
- Then it throws with code `EXDEV` and the file is where it was.
- Given a path under a file
- When `moveAside` moves it
- Then it throws, as before (existing case "a path under a file").
