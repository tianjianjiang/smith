# Spec: smith-axiom-identifier scripts

Authoritative code: `smith-axiom-identifier/scripts/verify-anchors.sh`. Test:
`tests/smith-axiom-identifier/scripts/verify-anchors.sh`. The erasing-calls
rule lives in `smith-ctx-claude/scripts/tests/erasing-calls.test.sh` and its
`erasing-calls.allowlist`.

## NE-1 The check erases nothing

The check shall call no erasing command, in a trap or elsewhere, and shall
leave its scratch folder to the operating system.

- Given a checkout of the repository and a `PATH` whose first entry holds a
  recording stand-in for the erasing command
- When `verify-anchors.sh` checks a repository whose anchors are correct
- Then it exits 0 and the stand-in's log is empty.

## NE-2 The allowlist holds no entry for the check

The erasing-calls allowlist shall hold no line for
`smith-axiom-identifier/scripts/verify-anchors.sh` or for its test.

- Given the allowlist after this change
- When `sh smith-ctx-claude/scripts/tests/erasing-calls.test.sh` runs
- Then it prints `erasing-calls: PASS` and reports no stale entry.

## DA-1 A document anchor with a correct hash passes

While a tracked Markdown file under `docs/` holds an anchor whose hash matches
its section, the check shall accept it.

- Given a checkout whose `docs/demo/intent.md` holds a correct anchor above a
  heading
- When `verify-anchors.sh` checks it
- Then it exits 0.

## DA-2 A stale document anchor fails

If the section under a document anchor changed after the anchor was written,
the check shall fail with `does not match its section`.

- Given the checkout of DA-1 with the section's text edited
- When the check runs
- Then it exits 1 and prints a finding that the anchor does not match its
  section.

## DA-3 A document reference to a missing anchor fails

If a document cites `«path»#«anchor id»` and the file does not hold that anchor,
the check shall fail with `document reference «path» lacks the anchor «id»`; a
citation with a malformed id fails as `malformed document reference`.

- Given a document that cites `docs/demo/intent.md#«id»` with a wrong hash
- When the check runs
- Then it exits 1 and prints `lacks the anchor`.

## DA-4 Anchors outside skills and docs/ fail

An anchor in a tracked Markdown file that is neither the `SKILL.md` of a
`smith-axiom-*` skill nor under `docs/` shall fail the check.

- Given a correct anchor in `notes/intent.md`
- When the check runs
- Then it exits 1 and prints `outside a smith-axiom-* skill's SKILL.md and the
  docs/ folder`.

## DA-5 A skill never cites a document anchor

A skill file shall hold no document reference, and a pointer
`@«skill»/SKILL.md#…` into a skill that is not `smith-axiom-*` shall still fail.

- Given a `SKILL.md` that cites a correct `docs/demo/intent.md#«id»`, and
  another that points to an anchor of a lower skill
- When the check runs
- Then it exits 1 and prints `a skill file holds the document reference` for
  the first and `is not a smith-axiom-* skill` for the second.
