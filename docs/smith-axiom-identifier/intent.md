# Intent: the smith-axiom family of always-loaded, upper-level skills

Author: repository owner. Status: proposed on 2026-12-03.

## Problem

Agents lose track of definitions made at different times. The owner's
rule, on 2026-12-03: "pointers must be using meaningful and permanent
anchors defined by always loaded and upper level skills. If those skills
are missing for a lower level skill, that lower level skill should at
least stop and ask."

No such anchors exist yet. Skills point at each other by heading text
(`@smith-python/SKILL.md#before-you-finish` in `smith-dev/SKILL.md`), by
step number or by line number; a heading rename or an inserted line breaks
the pointer silently, and nothing checks that the text a pointer meant is
still the text it reaches. Two always-loaded skills each define their own
locator format (`smith-standards/SKILL.md`, "Name any referenced work",
and `smith-guidance/SKILL.md`, "Give every source and finding a locator"),
and other skills use "anchor" and "pointer" in several senses.

## Proposed outcome

- A family of skills named `smith-axiom-«member»` holds the definitions and
  rules every other skill depends on. The name follows the OWL 2 Web
  Ontology Language Structural Specification, §9,
  https://www.w3.org/TR/owl2-syntax/ : "The main component of an OWL 2
  ontology is a set of axioms — statements that say what is true in the
  domain." Every member is both always loaded and upper level, in the
  owner's words "always loaded AND upper level, not or". Only members of
  this family host anchors.
- The first member, `smith-axiom-identifier`, named after the Information
  Artifact Ontology class identifier (`IAO_0020000`,
  http://purl.obolibrary.org/obo/IAO_0020000), defines:
  - one reference format, the W3C Web Annotation `oa:SpecificResource`
    model written `«source»[@«state»][#«selector»]`
    (https://www.w3.org/TR/annotation-vocab/), with names taken from
    established standards;
  - the anchor `<a name="«label»-v«MAJOR».«MINOR».«PATCH»-sha256-«64 hex»"></a>`
    above a section heading: a readable label and Semantic Versioning
    2.0.0 version (https://semver.org/spec/v2.0.0.html) plus an untruncated
    SHA-256 hash of the section, kept in the anchor itself;
  - the pointer `@«skill»/SKILL.md#«anchor id»`, which cites only an
    anchor of a `smith-axiom-*` skill, never a position, a peer or a lower
    skill;
  - the stop-and-ask rule for a missing anchor or anchoring skill;
  - the bytes the hash is computed over: the section as it is;
  - an agent-neutral POSIX `sh` check that recomputes every anchored
    section's hash, compares it with its anchor and with every pointer,
    and refuses anchors outside the family.
- Delivery follows the strangler fig pattern in three pull requests:
  - expand: this skill, its check and tests, this intent and its
    decision records, the `smith-skills` rule, and the "Always loaded"
    line of `AGENTS.md` as the switch, with `smith-guidance` and
    `smith-standards` unchanged;
  - migrate: the locator rule of `smith-standards` becomes a pointer to
    this skill;
  - contract: the locator rule of `smith-guidance` becomes a pointer with
    that skill's own split, which brings it under budget.
- Until each is migrated, a lower skill's rule on references that
  differs from this skill's yields to it, as this skill states; the known
  ones are the locator rules of `smith-guidance` and `smith-standards`,
  and the statement ends with the migration.
- `smith-skills` gains the authoring rule that a pointer to another skill
  cites an anchor of a `smith-axiom-*` skill.
- Later members take the general definitions and rules now spread over
  `smith-principles`, `smith-standards`, `smith-guidance` and `smith-ctx`,
  and upper classes such as version control, which sits above git.

## Affected users and systems

- Every agent session that loads smith: the "Always loaded" line of
  `AGENTS.md`, read through the `CLAUDE.md` symlink by Claude Code.
- `smith-standards/SKILL.md` and `smith-guidance/SKILL.md`, whose locator
  rules become pointers in the later migrate and contract pull requests,
  and `smith-skills/SKILL.md`, which gains the authoring rule.
- The repository test runner, `tools/test/run.sh`,
  which discovers the check's tests under
  `smith-axiom-identifier/scripts/tests/`.
- Authors of any skill that points to another skill.

## Constraints

- Ready and shipped as soon as possible, delivered incrementally.
- Each always-loaded skill stays under 2,000 tokens (`AGENTS.md`, "Token
  budget").
- SHA-256, untruncated: SHA-1 has practical collisions (SHAttered,
  https://shattered.io/). The hash detects a change to a section;
  authenticity comes from signatures GitHub verifies by accounts with
  the maintain or admin role on the named trusted repository (for a
  web-flow commit, the account that merged its pull request), verified
  by the check's `--signatures` mode before a push; a commit no remote
  holds yet counts only when git reports its signature good (`G`).
- Accepted cost: long pointers, and a typo fix changes every pointer to
  that section.
- The skill and its check stay agent-neutral: no paths or hooks that only
  Claude Code runs.

## Open questions

- Which existing always-loaded content becomes which `smith-axiom-*`
  member, and whether the version-control member comes next.
- How agents other than Claude Code always load a skill; the pi coding
  agent's mechanism is unverified.
- Migration of the existing positional and heading-text pointers, outside
  this first slice.

## 2026-12-10: the check leaves its scratch folder alone

### Problem

`smith-axiom-identifier/scripts/verify-anchors.sh` makes its scratch folder
with `mktemp` and then erases it with `rm -rf` in an exit trap. The repository
allows no erasing command, not even in a trap; temporary paths are left to the
operating system, as the merged changes #364 (stop deleting test scratch
folders on exit) and #365 (let mktemp choose the temporary folder) did for the
tests and the other scripts. This script's trap is the one still left, and an
entry in `smith-ctx-claude/scripts/tests/erasing-calls.allowlist` excuses it.

### Proposed outcome

The check no longer erases anything. Its scratch folder stays in the
operating system's temporary area. The allowlist holds no entry for the
check or for its tests.

### Affected users and systems

Everyone who runs the check by hand, in CI or in preflight; the erasing-calls
scan; the check's test, `tests/smith-axiom-identifier/scripts/verify-anchors.sh`.

### Constraints

The verdicts and exit codes of the check do not change. The interrupt trap
(`HUP INT TERM`, exit 2) stays.

### Open questions

None.

### Out of scope

Erasing calls in other scripts.

## 2026-12-15: anchors in committed documents

### Problem

Documents of this repository cite sections of one another, for example a
spec criterion that points into an intent. Today only the `SKILL.md` of a
`smith-axiom-*` skill holds anchors, and `verify-anchors.sh` refuses any other
anchor. A citation by line range or heading text breaks silently when the cited
document changes, and checking it would mean parsing Markdown text.

### Proposed outcome

- Tracked Markdown under `docs/` may hold anchors in the same form as a skill
  (label, SemVer version, SHA-256 of one heading section).
- A document cites such an anchor as `«path»#«anchor id»`, the path
  repository-relative.
- `verify-anchors.sh` checks these anchors and references: a stale hash, a
  missing anchor and a misplaced anchor fail.
- The pointer target rule for skills stays: `@«skill»/SKILL.md#«anchor id»`
  cites only an anchor of a `smith-axiom-*` skill. A skill file holds no
  document reference.
- A criterion that is cited becomes its own heading.

### Affected users and systems

Authors of documents under `docs/`; agents that read them; the text of
`smith-axiom-identifier/SKILL.md`; the pointers to its changed sections
(`smith-skills/SKILL.md`, `smith-preflight/SKILL.md`); the check and its test.

### Constraints

- The hash covers one heading section, as in
  `adr/2026-12-03-hash-canonical-form.md`; no hash over a line range.
- The skill stays under 2,000 tokens.
- `--signatures` keeps covering skills only.

### Open questions

None.

### Out of scope

- Anchors in Markdown outside `docs/` and outside skills.
- A hash over a line range or the RFC 5147 `md5=` form.
- Migrating existing citations in documents to anchors.
