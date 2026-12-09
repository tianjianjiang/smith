---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-comment-regeneration — A flagged block is regenerated, then the user is asked

In the context of the inline-comment rule of `smith-standards/SKILL.md`, facing a rule that told the reader to ask the user how to make code self-explanatory as soon as naming and extraction failed, the decision is for checking each finished block of generated code and regenerating a flagged block twice before asking, and against asking at the first failure and against never asking, to achieve a bounded loop that ends with the user deciding about the information a comment carries, accepting up to two more generations per flagged block.

**Context.** The rule had two lines: change the code by naming or extraction, and when neither works ask the user how to make the code self-explanatory. Neither line says when the check happens or how many attempts precede the question.

**Decision drivers.** The check applies to code that is never saved to a file; the number of attempts is stated, so the reader can follow it; information a comment carries is not lost without the user's say.

**Considered options.**

- Ask at the first failure. Pro: no extra generation. Con: the user answers for cases a rename would settle.
- Regenerate without a limit. Pro: no question. Con: no end, and no way to keep the information.
- Regenerate up to 2 times, then show the comment and ask. Pro: bounded, and the user decides about the information. Con: up to two more generations.

**Decision outcome.** Chosen option: regenerate up to 2 times, then ask. Each finished block of generated code, saved to a file or not, is checked for comments. A flagged block is regenerated without the comment, with the information it carried moved into names or extracted functions. When the block is still flagged after 2 regenerations, the reply shows the flagged comment and asks the user what to do with its information. The lines "Add no inline comments to code" and the allowed exception for config file value documentation stay.

**Consequences.** `smith-standards/SKILL.md` "Inline Comments" and the reminder of `smith-standards/scripts/inline-comment-lint.mjs` carry the decided text; the earlier two lines are gone.
