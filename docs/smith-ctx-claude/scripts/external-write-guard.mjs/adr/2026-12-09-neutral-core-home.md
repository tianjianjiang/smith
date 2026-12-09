---
status: accepted
date: 2026-12-09
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-09-neutral-core-home — The core lives in smith-guidance; each harness has an adapter in its own family member

In the context of splitting the external-write guard into a harness-neutral core and adapters, facing a pi adapter that must not depend on a Claude Code member skill, the decision is for placing the core under `smith-guidance/scripts/lib/`, keeping the Claude Code adapter in `smith-ctx-claude`, and placing the pi adapter in a new family member `smith-ctx-pi`, and against keeping the core in `smith-ctx-claude` and against a new skill that holds only the core, to achieve adapters that share one core without sharing a harness, accepting that four libraries move.

**Context.** `smith-guidance/SKILL.md` holds the rule "External writes" and is loaded for every harness. `smith-ctx` is the family root of the context skills, with `smith-ctx-claude` as the Claude Code member; harness-specific mechanics belong in that harness's member ([2026-12-03-hierarchical-names](../../../../smith-skills/adr/2026-12-03-hierarchical-names.md), [2026-12-06-family-roots-and-scope](../../../../smith-skills/adr/2026-12-06-family-roots-and-scope.md)). The shared libraries `smith-git/scripts/lib/git-command-tokenizer.mjs` and `hook-utils.mjs` are already neutral.

**Decision drivers.** Change least; the rule and its mechanics sit together; no new skill name without approval.

**Considered options.**

- Keep the core in `smith-ctx-claude` and let pi import it. Con: a pi adapter depends on a Claude Code member.
- A new skill for the core. Con: a new name, and a root with one file.
- Put the core beside the rule in `smith-guidance/scripts/lib/`.

**Decision outcome.** Chosen option: the third. `write-payload.mjs`, `write-signatures.mjs`, `gh-command.mjs` and `gh-writes.mjs` move there with their history; `external-write.mjs`, `write-preview.mjs` and `write-approval.mjs` are the core's interface. The pi adapter goes under `smith-ctx-pi/scripts/` in the second layer of the stack.

**Consequences.** Two hooks of `smith-ctx-claude` (`attribution-guard.mjs`, `skill-load-gate.mjs`) change an import path. `smith-guidance` gains a `scripts` folder; it is not loaded as text, so its token budget is unchanged.
