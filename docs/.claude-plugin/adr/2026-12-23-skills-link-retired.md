---
status: accepted
date: 2026-12-23
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-23-skills-link-retired — The link from a profile's skills folder to the checkout is removed after the plugin is installed

In the context of a plugin that now carries the skills ([2026-12-22-skills-in-plugin](2026-12-22-skills-in-plugin.md)), facing a link in each profile that reaches the same skills a second way, the decision is to remove that link in every profile once the plugin is installed there, and to leave it out of the README and of the skill reference, and against keeping it as a fallback, to achieve one way to each skill and no per-profile link to maintain, accepting that the names `smith:«name»` appear in a profile only after its link is removed.

**Context.** The documentation says that a skill reachable through a skills folder and through a plugin loads twice: "Both load, because plugin skills are namespaced as `/plugin-name:skill-name`" (https://code.claude.com/docs/en/skills, "Where skills live"). A session in a scratch profile on Claude Code 2.1.355 showed otherwise for this layout: with the profile link in place both paths reach the same file, and only the linked one was listed, as 55 bare names such as `smith-ship` and no `smith:ship`; once the link was removed the session listed 55 names `smith:«name»` and no bare name. The link and the plugin do not conflict, so installing the plugin never breaks a profile that still has the link.

**Decision drivers.** A profile never has fewer skills than before; each skill is reached one way; the order is the one used for the hooks, install first and remove after ([2026-12-18-plugin-registration](../../smith-ctx-claude/hooks.json/adr/2026-12-18-plugin-registration.md)).

**Considered options.**

- Check that the plugin holds the skills, then remove the link. Pro: no moment without skills; a failed install leaves the link working. Con: `smith:«name»` is listed only after the removal, so the check before it is `claude plugin details smith@smith`, not `/skills`.
- Remove the link first. Pro: the names are the new ones at once. Con: a failed install leaves the profile without skills.
- Keep the link permanently. Pro: nothing to do. Con: the profile never lists `smith:«name»` and keeps a link outside the repository.

**Decision outcome.** Chosen option: install, check, then remove. The removal is a move to the Trash of the link only, never of its target, so it can be undone. The steps are in `smith-ctx-claude/references/HOOKS.md`, "Registration".

**Consequences.** Until the link is removed in a profile, that profile lists the skills by their bare names and not as `smith:«name»`. A profile whose skills folder is a real folder and not a link is not touched by these steps. The README Quick start and `smith-ctx-claude/REFERENCE.md` no longer give the link line.
