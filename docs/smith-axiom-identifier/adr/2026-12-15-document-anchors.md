---
status: accepted
date: 2026-12-15
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-15-document-anchors — Anchors in tracked Markdown under docs/

In the context of committed repository documents such as intent.md and spec.md that cite sections of one another, facing the rule that only smith-axiom-* skills host anchors, the decision is for anchors in tracked Markdown under docs/, in the form of [2026-12-03-anchor-form](2026-12-03-anchor-form.md), cited as «path»#«anchor id», and against line-range citations checked by parsing Markdown, a hash over a line range and anchors in all tracked Markdown outside skills, to achieve cited sections whose drift a check detects from a hash, accepting that a cited criterion needs its own heading.

**Context.** [2026-12-03-pointer-target-rule](2026-12-03-pointer-target-rule.md) places anchors only in `smith-axiom-*` skills, and [2026-12-03-axiom-family-name](2026-12-03-axiom-family-name.md) says that only members of the family host anchors. Both options of the first record are skills; documents were not considered. A document that cites a section of another document by line range or heading text breaks silently when that document changes.

**Decision drivers.** Drift of a cited section is detected from a hash, not from parsing Markdown text; one anchor form for skills and documents; a skill's pointers keep targets that are always in context.

**Considered options.**

- Anchors in tracked Markdown under `docs/`, hash over one heading section. Pro: the hash and the check already exist; the scope is a path prefix. Con: a cited criterion needs its own heading.
- Anchors in all tracked Markdown outside skills. Con: reaches files that agents load as instructions, and the check must tell skill files from others.
- Line-range citations (`#line=«start»,«end»`) checked by parsing Markdown list and heading lines. Con: no hash, so an edit inside the range goes unseen, and the parser depends on Markdown text.
- A hash over a line range, or the `md5=` form of RFC 5147. Con: RFC 5147 §3.1, https://www.rfc-editor.org/rfc/rfc5147 , defines integrity checks over the whole entity, and RFC 7763 §3.1, https://www.rfc-editor.org/rfc/rfc7763 , gives text/markdown only the `line` parameter; no RFC defines a hash over a part.

**Decision outcome.** Chosen option: anchors in tracked Markdown under `docs/`, because the hash of one heading section ([2026-12-03-hash-canonical-form](2026-12-03-hash-canonical-form.md)) then detects drift without parsing Markdown text. A document cites such an anchor as `«path»#«anchor id»`, the path repository-relative. The pointer target rule of [2026-12-03-pointer-target-rule](2026-12-03-pointer-target-rule.md) stays for skills: `@«skill»/SKILL.md#«anchor id»` cites only an anchor of a `smith-axiom-*` skill; what that record and the family record no longer cover is the placement of anchors, which now includes `docs/`. A skill file holds no document reference, since a document is not always loaded. No hash over a line range and no `md5=`.

**Consequences.** A stale hash, a reference to a missing anchor and an anchor outside `smith-axiom-*` skills and `docs/` fail the check. `--signatures` keeps covering skills only; in a document the hash alone detects drift. A criterion that is pointed to becomes its own heading.
