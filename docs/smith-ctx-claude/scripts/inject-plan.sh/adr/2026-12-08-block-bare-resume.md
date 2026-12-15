---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: ["2026-12-06-bare-resume-ask"]
superseded-by: []
---

# 2026-12-08-block-bare-resume — The prompt hook blocks an ambiguous bare resume

In the context of a first message of only "resume" or "continue" after `/clear`, facing two or more candidates to restore and an agent that sometimes picked the wrong one, the decision is that `inject-plan.sh` blocks the prompt and the reason shown to the user lists the candidates, and against a sentence in the `SessionStart` output that asks the agent to ask and against the hook choosing for the user, to achieve a choice made by the user that no agent can skip, accepting that a flag and a plan of the same work are listed as two candidates.

**Context.** [2026-12-06-bare-resume-ask](../../on-session-clear.sh/adr/2026-12-06-bare-resume-ask.md) put a rule in the `SessionStart` output because that hook cannot read the first message. The `UserPromptSubmit` hook can read it, and its `block` decision stops the prompt before the agent sees it (https://code.claude.com/docs/en/hooks, "UserPromptSubmit decision control"). The list of recent plans in `on-session-clear.sh` always holds five plans, so its length does not show an ambiguity.

**Decision drivers.** A rule enforced by a hook is stronger than a sentence for the agent. The block applies only where the first message is a bare resume. Candidates are counted by distinct name. The `smith-guidance` rule to ask instead of assuming stays.

**Considered options.**

- Block in `inject-plan.sh` when two or more distinct candidates exist, on the first prompt after `/clear`. Pro: enforced, and the user sees the choices. Con: a flag holds a free-text label and no plan path, so a flag and a plan of the same work count twice.
- Keep the sentence in `on-session-clear.sh`. Pro: no new code. Con: the agent can ignore it, and it counted the five listed plans.
- Choose the newest candidate in the hook. Pro: no question. Con: that is the guess that failed.

**Decision outcome.** Chosen option: block in `inject-plan.sh`. A bare resume is a prompt that is `resume` or `continue` once whitespace and trailing `.`, `!`, `?` are removed and case is ignored. Candidates are the distinct non-empty labels of checkpoint flags still on disk that are fresh within 24 hours, in the same repository and not owned by another session, plus the distinct plan files that pass `classify_plan_scope` and were modified within 24 hours. No block happens when a valid pending-reload flag exists or when the prompt is not the first after `/clear`. The `on-session-clear.sh` paragraph is removed.

**Consequences.** The user types `resume «label»` or `!load-plan «file»` and the prompt then proceeds as any named request. A session without the restart marker is never blocked. Checkpoint flags that `SessionStart` already consumed are not counted, because that hook asks for two or more of them itself. The reason text lives in one function of `lib-plan.sh`.
