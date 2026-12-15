---
status: superseded
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: ["2026-12-08-block-bare-resume"]
---

# 2026-12-06-bare-resume-ask — A bare resume with several plans asks which

In the context of the session-clear hook listing recent plans when no checkpoint flag matches, facing an agent that picked one plan on a first message of only "resume", the decision is for a rule in the hook's own output that tells the agent to ask which plan to resume when two or more are listed, and against a change in the other tool that writes checkpoints and against a hook that picks the plan itself, to achieve a question instead of a guess, accepting that the rule is an instruction the agent can still ignore.

**Context.** `smith-ctx-claude/scripts/on-session-clear.sh` asks which checkpoint to restore when several flags match the directory. With no matching flag it lists plans as reference and gives no rule. The hook runs before the first message, so it cannot test for the word "resume".

**Decision drivers.** One behaviour for flags and plans; change only this repository; the hook cannot read the message; the smallest change that can be undone.

**Considered options.**

- Add the ask rule to the plan listing. Pro: one sentence in the existing output; covers the case that failed. Con: relies on the agent following it.
- Make the hook choose and load the newest plan. Pro: no question. Con: that is the guess that failed; the existing comment in the hook rejects loading a plan without a flag.
- Change the other tool's skill to list labels and ask. Pro: reaches checkpoints the hook cannot see. Con: another repository; not shippable here.

**Decision outcome.** Chosen option: the ask rule in the plan listing, shown only when two or more plans are listed, because it extends the question the hook already asks for flags to the case where flags are absent.

**Consequences.** The fresh-start output carries one more paragraph when two or more plans are listed. The other tool's side stays open.
