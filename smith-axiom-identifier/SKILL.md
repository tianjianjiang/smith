---
name: smith-axiom-identifier
description: Reference format, anchors and pointers for smith skills, which say how a text names a file, line, section or page so a reader can open and verify it. Always active. Use when citing a source or finding, writing a locator, anchor or pointer, pointing one skill at another, or following a pointer.
---

# Identifiers and References

**Scope:** Reference format, locators, anchors, pointers and their check
**Prerequisites:** None

<a name="reference-format-v0.1.0-sha256-75851a53299ab16a695e2550d4b38e0a30a9a58b0d02406162031ac3ca30127a"></a>
## Reference Format

- Write every reference as a URI reference (RFC 3986,
  https://www.rfc-editor.org/rfc/rfc3986) in the form
  `«source»[@«state»][#«selector»]`, the W3C Web Annotation
  `oa:SpecificResource` (https://www.w3.org/TR/annotation-vocab/):
  - source (`oa:hasSource`): a repository-relative path or a URL
  - state (`oa:hasState`): an optional git commit
  - selector (`oa:hasSelector`): a fragment identifier
- Names:
  - locator: any reference a reader can open
  - line location: a selector by line, in the RFC 5147 line scheme
    `#line=«start»,«end»` (https://www.rfc-editor.org/rfc/rfc5147)
  - commit-pinned link: a Memento URI-M or `oa:TimeState` (RFC 7089,
    https://www.rfc-editor.org/rfc/rfc7089)
  - anchor: a section whose fragment identifier carries a label, a
    version and a hash, after Trusty URIs
    (https://arxiv.org/abs/1401.5775)
  - pointer: a reference whose selector is an anchor id
    (`dcterms:references`,
    https://www.dublincore.org/specifications/dublin-core/dcmi-terms/)
- Only anchors and pointers carry a hash; other references pin to a git
  commit at most

<a name="locator-v0.1.0-sha256-5f2a4216646e1d9ba243e7540b8be7c5333685301a23944a74d52d1e22e1ee76"></a>
## Locator

- A locator is a URL, a file path or a line location
- A locator cited as evidence is permanent, not necessarily online: in a
  committed file, a commit-pinned public URL; elsewhere also an absolute
  path to a file not rewritten after it is cited
- Write a line location as an RFC 5147 line selector,
  `«source»#line=«start»,«end»`, zero-based (`#line=10,20`: lines 11-20)
- Cite, instead of embedding, what the reader can open; restate what
  they cannot
- In a skill file, use a URL or a repository-relative file path only; a
  commit appears only inside a commit-pinned URL cited as evidence; no
  date and no issue, pull-request or ticket reference
- Outside skill files a commit, issue, pull request or ticket also works;
  a published work may add author and year
- Evidence URLs outside skill files carry their retrieval date

<a name="anchor-v0.2.0-sha256-e087c0b2e764bb399de4f0775d361fdbe2a947c1bca6d14ef420e52f4b1cc619"></a>
## Anchor

- Write an anchor on its own line directly above a section heading:
  `<a name="«label»-v«MAJOR».«MINOR».«PATCH»-sha256-«64 lowercase hex»"></a>`
- The label names the section's term or rule in lowercase hyphenated words
- The version follows Semantic Versioning 2.0.0
  (https://semver.org/spec/v2.0.0.html):
  - MAJOR: the meaning changed, so an existing pointer's claim may no
    longer hold
  - MINOR: the meaning grew, and existing pointers still hold
  - PATCH: wording only
  - Until the skill's or document's first merge into the default
    branch, every anchor stays at v0.1.0 and only its hash follows edits
- The hash, the untruncated SHA-256 of the section's exact bytes,
  detects any change to it and lives in the anchor, with no lock file
- Trust, for a skill's anchors: a commit on a remote counts when GitHub
  verifies it, the trusted repository (`GITHUB_REPOSITORY`, else the gh
  default) holds it, and its committer (for web-flow, its merger) has the
  maintain or admin role there; local work needs `G`. Merge by squash
  after a signed rebase
- Anchors stand only in the `SKILL.md` of a `smith-axiom-*` skill and in
  tracked Markdown under `docs/`
- The hash covers one heading section, so a criterion that is pointed to
  has its own heading

<a name="pointer-v0.2.0-sha256-3240234306da72e645cf0677adfeb3d95a1a1c443c9a6a991d4340357e6b7501"></a>
## Pointer

- Write a pointer to a skill as `@«skill»/SKILL.md#«anchor id»` with the
  full anchor id, in backticks so no agent imports it as a file
- Point to a skill only at an anchor of one that is always loaded and
  upper level, both: a `smith-axiom-*` skill. Upper level means above
  concrete tools, as version control is above git
- Never point to a position (step or line number), a peer or a lower
  skill
- A document cites an anchor of a document as `«path»#«anchor id»`, with
  the repository-relative path; a skill file never does
- On a MAJOR change, re-read each pointer's claim before updating its id
- A reference to a whole skill without a selector
  (`@smith-python/SKILL.md` in a Related list) is a locator, not a
  pointer, and stays allowed; a selector into another skill's section,
  such as a heading link, is what a pointer replaces

<a name="missing-anchor-v0.1.1-sha256-04d4fed4bb2199d54d945c383f652edbe6f0bc69d8d8cf70ec4bc31fc6d4a273"></a>
## Missing Anchor

- When a pointer's skill or anchor is missing, or its hash does not match
  the section, stop and ask the user before acting on the pointing rule;
  never substitute a similar heading or a remembered definition
- A file with pointers to skills carries this line once, above its first
  pointer:
  `Pointers in this file need the smith-axiom skills; if one is not loaded, stop and ask the user.`

<a name="hash-canonical-form-v0.1.0-sha256-62477f397e29cf117bc8f39be3ca6e19b79f5bd1d8c5f828432c832b8ee1139c"></a>
## Hash Canonical Form

- The section runs from the heading below the anchor to the line before
  the next heading of the same or higher level, headings in code fences
  excepted
- Leave out every anchor line outside fenced code blocks, its own included
- Hash the remaining bytes as they are: no whitespace or line-ending
  normalisation

<a name="running-the-check-v0.1.0-sha256-7b7b6035cbf143590e811261e5b6cfbfd03e8049727ca60a3ef712cdc11e6d06"></a>
## Running the Check

- Check tracked Markdown offline; before a push, add `--signatures`:

```shell
sh smith-axiom-identifier/scripts/verify-anchors.sh
```

- Exit status: 0 no problem; 1 a rule is broken; 2 the check cannot run
  or verify. `verify-anchors.sh --help` lists every case
- Print a section's hash to write an anchor:

```shell
sh smith-axiom-identifier/scripts/verify-anchors.sh --hash «file» «heading line»
```

## Transition

- Until migrated, a lower skill's differing rule on references yields to
  this skill's; known: the locator rules of `smith-guidance` and
  `smith-standards`

## Related

- `docs/smith-axiom-identifier/` - Intent and decision records

## Before You Finish

- After editing an anchored section, update hash, version and pointers,
  then run the check
