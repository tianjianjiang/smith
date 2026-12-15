---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-context-layer-split — Split context management by harness

In the context of the always-loaded `smith-ctx` skill, facing text that names one harness and says who executes a reset, the decision is to keep `smith-ctx` general with no harness name, to hold Claude Code mechanics and the profile guard in `smith-ctx-claude`, and to add the member `smith-ctx-orca` for starting a successor session in an Orca host, and against keeping a "Platform Reference" section in the general skill and against putting Orca commands in `smith-ctx-claude`, to achieve general rules that hold for every harness and harness text that loads only where it applies, accepting one more skill in the family.

**Context.** `smith-ctx` held a "Platform Reference" section for Claude Code and a line saying that the user executes a reset. The reset is done differently in each harness. An Orca host starts a successor with `orca agent launch`, for Claude Code, pi and other agents alike, so that text is neither general nor Claude Code only.

**Decision drivers.** A general skill names no harness; a harness member names the general rule and not the reverse; text loads where it applies; the member name follows the family form of `smith-skills`.

**Considered options.**

- Keep "Platform Reference" in `smith-ctx`. Con: the always-loaded skill names a harness.
- Put the Orca launch in `smith-ctx-claude`. Con: it holds for agents other than Claude Code.
- Move Claude Code text to `smith-ctx-claude` and add `smith-ctx-orca`.

**Decision outcome.** Chosen option: the third. `smith-ctx` keeps the rule that a reply suggesting a context reset lists what the handoff keeps, and the line "User executes command, agent continues with focused context" is removed. Who executes a reset and how is stated in the member skills: `/clear` or the Stop hook's launcher in `smith-ctx-claude`, `orca agent launch` in `smith-ctx-orca`. The profile guard, built elsewhere, is stated in `smith-ctx-claude` where it describes a reset. The handoff list says "Verbose tool output" again.

**Consequences.** `smith-ctx` is smaller. The Claude Code lines it held were already stated in `smith-ctx-claude`, so nothing is added there beyond the reset paragraph. The catalog lists one more skill.
