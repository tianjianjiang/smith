---
status: accepted
date: 2026-12-03
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-03-one-reference-format — One reference format: oa:SpecificResource

In the context of references between and out of smith skills, facing anchors, pointers, locators, heading links, line locations and permanent links each in its own form, the decision is for one format based on the W3C Web Annotation oa:SpecificResource and against Software Heritage identifiers and RFC 6920 named information, to achieve one grammar with names from established standards, accepting that integrity is not part of the model.

**Context.** Skills use the words anchor and pointer in several senses, and their references take many forms. Many, if not all, of them can use the same format, with names and definitions from well-established ontologies.

**Decision drivers.** One format where possible; names and definitions from established standards.

**Considered options.**

- W3C Web Annotation `oa:SpecificResource`, https://www.w3.org/TR/annotation-vocab/ , written `«source»[@«state»]#«selector»`, with the fragment of RFC 3986 §3.5, https://www.rfc-editor.org/rfc/rfc3986 . Pro: every reference form reduces to source, optional state and selector. Con: integrity is not part of the model.
- Software Heritage identifiers, https://www.swhid.org/ . Pro: standardized intrinsic identifiers. Con: SHA-1 and an archive the skills do not have.
- RFC 6920 named information, https://www.rfc-editor.org/rfc/rfc6920 . Pro: hashes in names. Con: no fragment component.

**Decision outcome.** Chosen option: W3C Web Annotation `oa:SpecificResource`, because it gives one format where possible, with names and definitions from established standards. One format for every reference. Names: anchor, a section whose fragment carries label, version and hash, after Trusty URIs, https://arxiv.org/abs/1401.5775 ; pointer, `dcterms:references`, https://www.dublincore.org/specifications/dublin-core/dcmi-terms/ ; line location, an `oa:Selector` with the RFC 5147 line scheme, https://www.rfc-editor.org/rfc/rfc5147 ; commit-pinned link, a Memento URI-M or `oa:TimeState`, https://www.rfc-editor.org/rfc/rfc7089 . Only anchors and pointers carry SHA-256; other references pin to a git commit at most.

**Consequences.** A pull-request review comment is an annotation, not a reference; only its target takes the format. A link generated from heading text is not used where an anchor exists.
