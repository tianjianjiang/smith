---
status: accepted
date: 2026-12-03
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-03-anchor-form — Anchor: label, SemVer version and SHA-256 hash

In the context of anchors that pointers cite, facing the need to be both readable and verifiable, the decision is for a label, a Semantic Versioning version and an untruncated lowercase-hex SHA-256 hash and against a single integer version and a base64url digest, to achieve anchors a person can read and a script can verify, accepting long anchors and pointers.

**Context.** An anchor must be readable to a person and verifiable against the content it names.

**Decision drivers.** Readable; tamper-evident; a version that says whether a pointer's claim still holds.

**Considered options.**

- `«label»-v«MAJOR».«MINOR».«PATCH»-sha256-«64 lowercase hex»` with Semantic Versioning 2.0.0, https://semver.org/spec/v2.0.0.html . Pro: readable label, a version with defined meaning, a digest that `shasum -a 256` prints. Con: long.
- A single integer version. Pro: short. Con: says nothing about compatibility.
- A base64url digest of 43 characters. Pro: shorter. Con: RFC 6920 §7 warns that mixed case "can easily cause confusion".

**Decision outcome.** Chosen option: `«label»-v«MAJOR».«MINOR».«PATCH»-sha256-«64 lowercase hex»` with Semantic Versioning 2.0.0, because it is readable, tamper-evident and carries a version that says whether a pointer's claim still holds. MAJOR: the meaning changed, so an existing pointer's claim may no longer hold. MINOR: the meaning grew and existing pointers still hold. PATCH: wording only. The hash changes whenever the section's canonical form changes ([2026-12-03-hash-canonical-form](2026-12-03-hash-canonical-form.md)); SHA-1 is excluded for its practical collisions, https://shattered.io/ .

**Consequences.** A typo fix changes the anchor and every pointer to it. The hash detects an unnoticed change; whoever edits a section can recompute it, so the hash alone does not prevent forgery: authenticity comes from signatures GitHub verifies, which `--signatures` checks ([2026-12-03-hash-in-anchor](2026-12-03-hash-in-anchor.md)).
