# Invisible-character test — Intent

## Problem

A tracked text file can hold a character that a reader cannot see: a
zero-width character, a bidirectional control, a Unicode tag character, a
variation selector, a non-ASCII space or a control character. Such a
character can hide an instruction, change what a line appears to say, or
make two lines that look equal differ. Nothing in the repository checks for
them. One is already there on purpose: `smith-style/scripts/tests/attribution.test.sh`
holds a literal U+200B at line 192, inside a case that shows a zero-width
character cannot hide an `Assisted-by` line. A literal invisible character
in a test is itself unreadable and cannot be told from an accident.

## Proposed outcome

- One test fails when any tracked text file holds a character of those
  classes, and names the file and line.
- The deliberate U+200B case builds the character at run time from a visible
  escape, so the file holds none and the test passes with no exception.

## Affected users and systems

- Maintainers and agents who edit tracked files and run the tests.
- `smith-style/scripts/tests/attribution.test.sh` (one line rewritten).

## Constraints

- No new dependency: the check uses `git grep -P` only.
- No exception for a particular character. A legitimate use is first
  rewritten so the file holds no invisible character.
- It ships as its own pull request.

## Open questions

- Whether `/smith-preflight` should also run this test as a named check.
  `smith-preflight/SKILL.md` lists its checks and none runs a test file;
  `.github/workflows/ci.yml` already runs every `*.test.sh`, so the test
  runs in CI and in `smith-ctx-claude/scripts/tests/run.sh --all` once it
  is in a tests folder. Adding a preflight check is left out until the
  owner asks for it.

## Out of scope

- An allowlist of locations. No legitimate use remains after the rewrite,
  so an empty allowlist would be unused machinery. A later use that cannot
  be rewritten adds an entry that names path, line, code point and reason.
- Untracked and binary files, and linting Markdown or other formats.
- The earlier path `smith-style/scripts/tests/attribution-core.test.sh` no
  longer exists at `origin/main`; its content is in `attribution.test.sh`.
