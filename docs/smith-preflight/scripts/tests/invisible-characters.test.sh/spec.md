# Invisible-character test — Spec

> The why is in `intent.md`; the order of work is in `plan.md`. The test is
> `smith-preflight/scripts/tests/invisible-characters.test.sh`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.
The character classes are the `PATTERN` variable of the test.

## §reject-invisible

**EARS**: When a tracked text file holds a character of an invisible or
control class, the test shall print `FAIL:` with that file and line and
exit non-zero.

**GWT**:
- Given a git repository whose tracked file holds one character of a class
  (a C1 control, a no-break space, a soft hyphen, a zero-width character, a
  bidirectional control, a word joiner, a byte order mark, a variation
  selector, a Unicode tag character, a C0 control such as escape)
- When the test scans that repository
- Then it reports the file and line, once for each class

## §allow-layout

**EARS**: The test shall not report tab, line feed, carriage return or
visible non-ASCII text.

**GWT**:
- Given a tracked file with a tab, a carriage return, `é` and `—`
- When the test scans the repository
- Then it reports nothing

## §locale-independent

**EARS**: The test shall give the same result under every locale.

**GWT**:
- Given the same fixture
- When the scan runs under `LC_ALL=C` and under a UTF-8 locale
- Then both runs report the same lines

## §repository-clean

**EARS**: The test shall pass on the tracked files of this repository.

**GWT**:
- Given this repository's tracked files
- When the test scans them
- Then it prints `PASS: invisible-characters: repository` and
  `smith-style/scripts/tests/attribution.test.sh` holds no invisible
  character, while its zero-width case still runs and passes
