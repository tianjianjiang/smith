---
status: accepted
date: 2026-11-28
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-28-permanent-evidence-locators — Evidence locators are permanent

In the context of locators cited as evidence, facing the question whether they must be reachable online, the decision is for permanent locators and against online reachability as the test, to achieve evidence a reader can still open later, accepting that a local path serves only readers of that machine.

**Context.** Evidence was cited with URLs that change and with paths that later files overwrite. Evidence persisted into a public repository needs a public and permanent link.

**Decision drivers.** A cited locator keeps naming the same content; a public repository carries no private paths.

**Considered options.**

- Permanent locators: a commit-pinned URL, or an absolute path to a file not rewritten after it is cited. Pro: the cited content does not move. Con: a local path opens only on its machine.
- Online reachability as the test. Pro: anyone can open it. Con: a live page changes after it is cited.

**Decision outcome.** Chosen option: permanent locators, because a cited locator keeps naming the same content. A locator cited as evidence is permanent. In committed files it is a commit-pinned public URL; elsewhere, such as in a conversation, an absolute path to a file not rewritten after it is cited also counts. Line locations use the RFC 5147 line selector, https://www.rfc-editor.org/rfc/rfc5147 . A locator replaces embedded content when the reader can open the source; the content is restated when the reader cannot.

**Consequences.** Committed files never carry home-directory paths; conversation evidence may.
