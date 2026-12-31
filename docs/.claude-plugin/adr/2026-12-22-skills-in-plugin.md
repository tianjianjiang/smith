---
status: accepted
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-skills-in-plugin — The skills of this repository reach Claude Code through its plugin

In the context of offering the skills of this repository to Claude Code in several profiles, facing a skills folder that each profile links by hand to the checkout and a plugin that carries only the hooks, the decision is for the one Claude Code plugin of this repository to carry the skills as well as the hooks, and against a second plugin for the skills and against the link of each profile to the checkout, to achieve one install per profile that offers both and changes with the commit that changes either, accepting that a skill is then named under the plugin's prefix.

**Context.** The plugin of [2026-12-18-plugin-registration](../../smith-ctx-claude/hooks.json/adr/2026-12-18-plugin-registration.md) is loaded in place from the checkout and names only the hooks file. Skills reach Claude Code today through a link from each profile's skills folder to the checkout. A plugin may carry skills next to hooks (https://code.claude.com/docs/en/plugins-reference, "Fields": the `skills` key lists "Directories to scan for skills"), and it names each one "`/plugin-name:skill-name`" (https://code.claude.com/docs/en/skills, "Where skills live").

**Decision drivers.** One install per profile; a skill change and its availability are one commit; no per-profile file that points at a checkout; the layout of the skills does not change, because other agents read the same folders.

**Considered options.**

- The existing plugin carries the skills. Pro: one plugin, one install, one namespace. Con: the plugin's name has to describe more than hooks.
- A second plugin for the skills. Pro: hooks and skills install apart. Con: two installs per profile, and both would have the repository root as their source.
- Keep the link. Pro: nothing changes. Con: one link per profile that drifts and is not part of the repository.

**Decision outcome.** Chosen option: the existing plugin carries the skills.

**Consequences.** A skill is offered as `«plugin»:«skill»`; what that does to names is in `spec.md`. The link of each profile becomes redundant. The always-loaded instructions are not skills and are not carried by the plugin.
