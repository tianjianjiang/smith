---
status: proposed
date: 2026-12-15
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-15-successor-after-checkpoint — Start the successor after the Reload block, from smith-ctx-orca

In the context of handing a session's work to a new session in an Orca host, facing the open question whether `/smith-checkpoint` should gain a handover step, the decision is to leave `smith-checkpoint` without one and to say in `smith-ctx-orca` that the successor starts after the checkpoint's Reload block, and against a handover step in `smith-checkpoint`, to achieve a general checkpoint skill that names no harness command and a harness member that names the general rule, accepting that a host without a member skill has no written handover.

**Context.** The procedure of `smith-checkpoint/SKILL.md` ends with writing the checkpoint and outputting the Reload block. Starting a session is a command of one host, and the commands of a host belong in the member skill of that host.

**Decision drivers.** A general skill names no harness command; the harness member names the general rule and not the reverse; the least change.

**Considered options.**

- A handover step in `smith-checkpoint`. Con: it names a host command in a general skill.
- A step in `smith-ctx-orca` after the Reload block.
- No written handover.

**Decision outcome.** Chosen option: the second. `smith-ctx-orca/SKILL.md` runs `orca agent launch --agent «the same agent» --worktree current` after the Reload block is output, with the Reload block's resume instruction as the prompt.

**Consequences.** `smith-checkpoint/SKILL.md` does not change. Status stays `proposed` until confirmed.
