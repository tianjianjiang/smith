# smith-review wording — Spec

> The why is in `intent.md`; the order of work is in `plan.md`; the decisions
> are in `adr/`. The authoritative text is `smith-review/SKILL.md`; the receipt
> format is `smith-review/scripts/review-receipt.mjs`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then. A
scenario is carried out by the command under "Proof" of `plan.md`, which reads
the lines of `smith-review/SKILL.md`.

## §test-only-paths

**EARS**: Where `/code-review` is marked `NA:test-only`, `smith-review/SKILL.md`
shall limit that mark to a diff whose every changed file is on a path or
matches a name pattern that the rule lists, and shall list them one by one.

**GWT**:
- Given the paragraph of `smith-review/SKILL.md` that defines the evidence for `/code-review`
- When a reader looks for the files that allow `NA:test-only`
- Then the paragraph names `test/`, `spec/`, `__tests__/`, `fixtures/`, `testdata/`, `*_test.*` and `*.test.*`, and no wider phrase such as "paths such as"

## §test-only-not-wider

**EARS**: If a changed file is `smith-review/scripts/tests/run-all.sh`, the rule
shall not allow `NA:test-only` for a diff that holds it alone.

**GWT**:
- Given a diff that changes only `smith-review/scripts/tests/run-all.sh`
- When the listed paths and patterns are matched against its path
- Then none matches, so `(none)` is evidence that `/code-review` ran

## §caused-finding

**EARS**: When a finding in code the branch does not change is caused by the
change, `smith-review/SKILL.md` shall treat it as a finding of the change, fixed
in the change when it is labelled Critical or Required.

**GWT**:
- Given a change that breaks a caller in a file the branch does not touch, and that finding verified and labelled Critical
- When the "Review scope" paragraph is applied
- Then the finding is fixed in the change, not reported as pre-existing

## §pre-existing

**EARS**: When a finding in code the branch does not change was not caused by
the change, `smith-review/SKILL.md` shall report it as pre-existing with a
follow-up citing its `path:line`.

**GWT**:
- Given a finding in an untouched file that the change did not cause
- When the "Review scope" paragraph is applied
- Then the finding is reported as pre-existing and a follow-up cites its `path:line`

## §unchanged-steps

**EARS**: The stop rule of step 5 and the fix rule of step 4 of
`smith-review/SKILL.md` shall stay as they are at `origin/main`.

**GWT**:
- Given step 5 and step 4 at `origin/main`
- When the change is compared with `origin/main`
- Then the lines of both steps are identical
