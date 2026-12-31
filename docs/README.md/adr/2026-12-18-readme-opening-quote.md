---
status: accepted
date: 2026-12-18
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-18-readme-opening-quote — The README opens with a quotation of Agent Smith

In the context of a README whose opening line is a self-written tagline, facing the need for an opening that is not coined for the page and fits a repository that avoids attributing human traits to software, the decision is for opening with the quotation "There's no escaping reason, no denying purpose." attributed to Agent Smith in *The Matrix Reloaded* (2003), and against the tagline "AI agent skills that follow you everywhere, Mr. Anderson.", to achieve an opening that is checkable against a public source, accepting that the quotation says nothing of the contents.

**Context.** The line is spoken by Agent Smith in *The Matrix Reloaded* and is printed on the Wikiquote page of the film ([Wikiquote: The Matrix Reloaded](https://en.wikiquote.org/wiki/The_Matrix_Reloaded)).

**Decision drivers.** A quotation that can be verified; wording about reason and purpose rather than about a person; no promise of what the repository does.

**Considered options.**

- The quotation. Pro: verifiable; fits the repository's wording. Con: it does not describe the repository.
- The tagline. Pro: names the purpose. Con: self-written, and addresses the reader as a person.

**Decision outcome.** Chosen option: the quotation, with the description of the repository in one or two plain sentences under it.

**Consequences.** `tests/README.md.sh` compares lines 1 to 5 of the README with the title, the quotation and the attribution, word for word.
