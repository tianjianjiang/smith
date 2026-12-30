---
status: proposed
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-verify-mode — Run the extension in frozen mode, not the offline mode

In the context of a CI check of `actions.lock`, facing two read-only modes of `gh actions-lock`, the decision is `--verify`, and against `--verify-local`, to achieve a check that also catches a tag moved upstream and a locked commit that no longer exists, accepting that the job reads the action repositories over the network.

**Context.** `gh actions-lock --help` describes `--verify` as the frozen check for CI and `--verify-local` as an offline coverage check that "does not check that the entries are trustworthy". The extension's README states that `--verify-local` cannot see a moved tag or a missing commit.

**Decision drivers.** Catch tampering, not only drift; no token beyond the default one; read-only.

**Considered options.**

- `--verify`. Pro: checks provenance as the runner will. Con: needs network and the job token.
- `--verify-local`. Pro: offline, no token. Con: coverage only, a pull request that points an entry at a foreign commit passes.
- `--no-fix`. Pro: also read-only. Con: a report mode, not the documented CI mode.

**Decision outcome.** Chosen option: `--verify`, the default of the action in [2026-12-22-verify-action](2026-12-22-verify-action.md), so the step sets no `args`. The default `github.token` with `contents: read` reads public actions, which is all this repository uses.

**Consequences.** If a workflow later uses a private action of another repository, `--verify` fails without a wider token; the offline mode is then the fallback.
