# Intent: the rework-census test shows its failure line

## Problem

When the census fails during `smith-maintainability-rework/scripts/tests/rework-census.test.sh`,
the reader does not see the test's own `FAIL:` line that names the failing
arguments. The reader sees the census's own error and then a later
`expected ... got` message about an empty result, which does not say which
census call failed.

## Proposed outcome

When the census exits non-zero, the test prints the `FAIL:` line that names
the failing arguments where the reader sees it.

## Affected users and systems

- Maintainers who run the test and read its output.
- `smith-maintainability-rework/scripts/tests/rework-census.test.sh` only.

## Constraints

- The census output the test checks stays unchanged.
- The test's exit status on failure stays non-zero.

## Open questions

None.

## Out of scope

- The census itself (`smith-maintainability-rework/scripts/rework-census.mjs`).
- Making the whole test stop at the first census failure; it already counts
  and reports each failed check.
