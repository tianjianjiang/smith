---
status: proposed
date: 2026-12-09
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-09-ship-review-exemption — The fixed-in exemption keeps its typed-command check in the Claude Code adapter

In the context of the retired transcript reply check, facing `invokedShipOrReview`, which the exemption for the reply `fixed in «SHA»` in a bot-only thread still uses, the decision is for keeping it, with `isHumanTurn`, in a Claude Code library and handing it to the core as an option, and against retiring the exemption and against trusting a turn without `origin`, to achieve unchanged behaviour of that exemption where `origin` exists, accepting that a session without `origin` gets the dialog for such a reply.

**Context.** `invokedShipOrReview` is called only by the exemption, which `@smith-guidance` "External writes" names as a mechanic of an approved transaction. A typed `/smith-ship` command is a transcript event; the core must not read transcripts.

**Decision drivers.** Keep what still serves another purpose; fail towards the dialog.

**Considered options.**

- Retire the exemption: every such reply goes through the dialog. Con: it changes a ruled mechanic.
- Trust a turn without `origin`. Con: another agent's mail would then count as a typed command.
- Keep the check; the adapter passes it in.

**Decision outcome.** Chosen option: the third. `smith-ctx-claude/scripts/lib/typed-ship-or-review.mjs` holds `invokedShipOrReview` and `isHumanTurn`; the core takes a function `shipOrReviewTyped` and applies the exemption only when one is given.

**Consequences.** Under stream-json the reply asks like any write. A harness without a transcript passes no function and gets the dialog for every reply.
