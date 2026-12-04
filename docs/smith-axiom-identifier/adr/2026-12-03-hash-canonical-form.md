---
status: accepted
date: 2026-12-03
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-03-hash-canonical-form — The anchor hash covers the section's raw bytes

In the context of hashing an anchored section, facing editors that differ in line endings and trailing whitespace, the decision is for the section's exact bytes within fixed bounds and against normalising whitespace or line endings, to achieve a hash with no blind spot, accepting that a whitespace-only edit changes the anchor and every pointer to it.

**Context.** A digest is defined only over a fixed byte form, as Trusty URI modules and RFC 5147 §3.1, https://www.rfc-editor.org/rfc/rfc5147 , define theirs. An earlier default stripped trailing whitespace and carriage returns.

**Decision drivers.** Anything a normalisation removes is a change the hash cannot see; a change to one section never changes a sibling section's hash.

**Considered options.**

- Raw bytes: from the heading line below the anchor to the line before the next heading of the same or higher level, headings inside fenced code blocks (per CommonMark) not counted, every anchor line in the range left out, the rest hashed as it is. Pro: no blind spot. Con: a whitespace-only edit changes the anchor.
- The same bounds, with trailing whitespace and carriage returns stripped. Pro: editor-neutral. Con: changes to those bytes go unseen; a Markdown hard line break is two trailing spaces.
- Leaving out only the section's own anchor line. Pro: every other byte is covered. Con: editing the next section changes this section's hash through the next anchor's line.

**Decision outcome.** Chosen option: raw bytes, for the anchors of [2026-12-03-anchor-form](2026-12-03-anchor-form.md), because anything a normalisation removes is a change the hash cannot see. Formatting such as trailing whitespace is left to linters.

**Consequences.** A nested subsection is part of its enclosing section, so editing it changes both anchors. Removing a nested anchor leaves the enclosing hash unchanged.
