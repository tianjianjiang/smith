# Intent: erase scan gaps and cross-device move-aside

Status: proposed on 2026-12-06.

## Problem

`smith-ctx-claude/scripts/tests/erasing-calls.test.sh` scans the tracked
code of the repository for calls that erase, so that no script or test
erases a file without a recorded reason (`smith-undoable/SKILL.md`). Four
things are missing or unproven:

- The scan misses three git forms that lose work or a ref the same way as
  the forms it already catches: `git checkout -f` and `git checkout .`,
  `git tag -d`, and `git update-ref -d`.
- The scan has no test that a checkout with an uncovered erasing line makes
  the script exit non-zero; that exit depends on one line, which nothing
  checks.
- The fixture `fixtures/erasing-calls/malformed.allowlist` holds one
  malformed line (a bad kind). An empty substring, an empty reason, an empty
  file name and a line of three fields are not tested; nor is an allowlist
  that cannot be read, nor a planted `os.removedirs` call.
- `smith-ctx-claude/scripts/tests/lib/move-aside.mjs` moves a path into a
  fresh folder under the temporary folder with a rename. A rename fails with
  `EXDEV` when the path and the temporary folder are on different devices,
  and the helper then throws.

## Proposed outcome

- The scan reports `git checkout -f`, `git checkout --force`,
  `git checkout .`, `git tag -d`, `git tag --delete`, `git update-ref -d`
  and `git update-ref --delete` as erasing calls, and ignores the near
  forms that erase nothing (a branch switch, `git tag -a`, `git tag -l`,
  `git update-ref` without a delete option).
- The malformed-allowlist, unreadable-allowlist, `os.removedirs` and
  checkout-level exit cases are tested.
- `moveAside` still returns the path it moved to when the temporary folder
  is on another device, by putting the fresh folder beside the path.

## Affected users and systems

- People and agents who run the repository tests: a new erasing form in
  tracked code fails the scan until it is moved, trashed or allowlisted with
  a reason.
- `smith-ctx-claude/scripts/tests/erasing-calls.test.sh`, its allowlist
  `smith-ctx-claude/scripts/tests/erasing-calls.allowlist`, its fixtures
  under `smith-ctx-claude/scripts/tests/fixtures/erasing-calls/`.
- `smith-ctx-claude/scripts/tests/lib/move-aside.mjs`, tested by
  `smith-ctx-claude/scripts/tests/move-aside.test.sh`, used by two live
  evaluations in `smith-ctx-claude/scripts/tests/`.

## Constraints

- No erasing command is used to build or test this (`smith-undoable/SKILL.md`).
- The scan does not name as erasing the three forms that
  `docs/smith-ctx-claude/scripts/erase-guard.mjs/intent.md` leaves open
  (pull request 430, `d3f9a67d`): a redirect that overwrites or empties a
  file, a move across devices, and `git restore`.
- The guard `smith-ctx-claude/scripts/erase-guard.mjs` is not changed.

## Open questions

These stay undecided here, as they are in pull request 430 (`d3f9a67d`):

- Whether a redirect that overwrites or empties a file (`: > «path»`) is an
  erasing call for the scan.
- Whether a move across devices is an erasing call for the scan.
- Whether `git restore` is an erasing call for the scan. `git checkout HEAD
  «path»` without `--` discards changes to the path like `git restore`, and
  is told apart from a branch switch only by what the argument names; it
  follows the answer for `git restore`.

## Out of scope

- Scanning Markdown and JSON for hook command strings. At `origin/main` no
  tracked JSON file holds a command a hook runs (`git ls-files` lists no
  `hooks*.json` or `settings*.json` beyond an evaluation data file; the
  `"command"` keys of `smith-ctx-claude/skill-gate.json` name git
  subcommands, not shell commands). The JSON lines that match the erasing
  pattern are prose in `smith-ctx-claude/evals/skill-trigger/*.json` and
  `smith-ctx-claude/skill-triggers.json`, and Markdown holds examples; scanning
  them would need an allowlist line for each. The existing planted case
  `markdown` keeps Markdown ignored.
- The program `truncate` as an erasing word. The guard denies it
  (`smith-ctx-claude/scripts/erase-guard.mjs`); in tracked code the word
  appears only as a mode name and in comments
  (`smith-checkpoint/scripts/tests/write-checkpoint.test.sh`,
  `smith-ctx-claude/scripts/test-inject-plan.sh`), and no call of the program
  exists, so a rule would only add allowlist lines.
- A change of the guard (`docs/smith-ctx-claude/scripts/erase-guard.mjs/`).
