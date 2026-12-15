# Plan: smith-axiom-identifier scripts

Source: `intent.md` (section 2026-12-10) and `spec.md` in this folder.

## Files that change

- `smith-axiom-identifier/scripts/verify-anchors.sh`
- `tests/smith-axiom-identifier/scripts/verify-anchors.sh`
- `smith-ctx-claude/scripts/tests/erasing-calls.allowlist`
- this folder

## Order of work

1. Documents and the test of NE-1 in one commit with the change; the test was
   run first against the old script and failed on the recorded erasing call.
2. Remove the exit trap and the three allowlist lines; the tool lists of the
   test drop the erasing program they linked in; the test case that required
   the check to remove its scratch folder now requires that the folder is made
   in `TMPDIR` and left there.

## Risks

- A scratch folder remains in the temporary area after each run; the
  operating system purges it.

## Proof

- `sh tests/smith-axiom-identifier/scripts/verify-anchors.sh`: the last line
  reads `verify-anchors: all tests pass`; before the change it printed
  `FAIL: the check erased: -rf …`.
- `sh smith-ctx-claude/scripts/tests/erasing-calls.test.sh`: prints
  `erasing-calls: PASS`.

## Definition of done

What the repository requires of every change: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt.

## 2026-12-15: anchors in committed documents

Source: the section of the same date in `intent.md`; requirements DA-1 to DA-5
in `spec.md`; decision `adr/2026-12-15-document-anchors.md`.

### Files that change

- `smith-axiom-identifier/SKILL.md` (Anchor, Pointer, Missing Anchor sections)
- `smith-skills/SKILL.md` and `smith-preflight/SKILL.md` (ids of changed anchors)
- `smith-axiom-identifier/scripts/verify-anchors.sh`
- `tests/smith-axiom-identifier/scripts/verify-anchors.sh`
- `evals/smith-axiom-identifier/SKILL.md/` (two behaviour cases, not run)
- this folder

### Order of work

1. Documents and the ADR in one commit.
2. Rule text: edit the sections, bump anchor and pointer to v0.2.0 and
   missing-anchor to v0.1.1, update every pointer to them.
3. Tests of DA-1 to DA-5, run against the old script (they fail), then the
   check; both in one commit.

### Risks

- The skill is at 1,977 tokens of a 2,000 budget; later additions need room.
- A document reference is recognised by the `-sha256-` marker in its selector,
  so a heading link without a hash is not treated as a reference.

### Proof

- `sh tests/smith-axiom-identifier/scripts/verify-anchors.sh` ends with
  `verify-anchors: all tests pass`; against the script before the change the
  new cases print `FAIL:`.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
- Tokens of `smith-axiom-identifier/SKILL.md` (cl100k_base) stay below 2,000.

### Definition of done

As above: the quality gates of `smith-dev`, a `smith-preflight` GO, and a
converged `smith-review` with its receipt.
