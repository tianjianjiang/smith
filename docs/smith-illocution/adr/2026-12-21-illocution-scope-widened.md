---
status: accepted
date: 2026-12-21
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-21-illocution-scope-widened — smith-illocution covers every message written for a reader

In the context of `smith-illocution`, which holds three rules for the in-band progress of async runs, and of rules against repeated facts, repeated questions and bare citations that sit only in `smith-slack`, facing a choice of home for rules that apply to every message written for a reader, the decision is to widen the scope of `smith-illocution` to drafts the user sends, reports to the user and updates from async, background and agent runs, and against a rule in `smith-slack`, against a rule in `smith-standards` and against a new skill, to achieve one home whose name already comes from speech-act theory, accepting that the skill now loads on more situations and that its `description` must name all of them.

**Context.** [2026-12-16-illocution-skill-name](2026-12-16-illocution-skill-name.md) chose the name from speech-act theory. FIPA SC00037J ([archived copy](https://web.archive.org/web/20240617075603/http://www.fipa.org/specs/fipa00037/SC00037J.html)) §3.8, `inform`, holds that the sender "does not already believe that the receiver has any knowledge of the truth of the proposition". Leaving out what the reader knows applies that condition. Asking each question once applies it to `request` (§3.19). Plain words before a citation let an `inform` reach its rational effect, which the reader reaches only by understanding it.

**Decision drivers.** The name was chosen on speech-act theory. One home for one concern. The always-loaded cost stays at one line.

**Considered options.**

- Widen `smith-illocution`. Pro: the concept already fits, no new skill.
- Keep the rules in `smith-slack`. Con: they apply to a message in any channel.
- Put the rules in `smith-standards`. Con: an always-loaded skill grows by three bullets.
- A new skill. Con: a second skill for the same concept.

**Decision outcome.** Chosen option: the first. `smith-illocution/SKILL.md` gains the section "Every Message" with three rules, and its in-band rules keep their words under their own heading.

**Consequences.** The `description` names three cases in one "Use when" clause. A skill loads by its `description`, so an ordinary reply may not trigger it, which [2026-12-21-message-rule-pointers](2026-12-21-message-rule-pointers.md) addresses.
