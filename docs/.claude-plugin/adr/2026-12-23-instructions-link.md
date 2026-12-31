---
status: superseded
date: 2026-12-23
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: ["2026-12-24-instructions-from-install"]
---

# 2026-12-23-instructions-link — The always-loaded instructions stay a link from the profile to AGENTS.md

In the context of a plugin that cannot carry instruction files, facing the file of always-loaded instructions that each profile links to `AGENTS.md`, the decision is to keep that link as the way the instructions are installed, and against injecting the file from a hook, to achieve unchanged instructions with no new mechanism, accepting one link per profile that the plugin cannot replace.

**Context.** "Claude Code doesn't load a `CLAUDE.md` at the plugin root" (https://code.claude.com/docs/en/plugins/components, "Skills"), and the manifest has no key for instructions (https://code.claude.com/docs/en/plugins-reference, "Fields"). The plugin therefore cannot carry what `AGENTS.md` imports into every session. The same holds for the permission and attribution keys of a profile's `settings.json`: no manifest key names them.

**Decision drivers.** The always-loaded set must stay always loaded; no new mechanism is added without need.

**Considered options.**

- Keep the link of the profile's `CLAUDE.md` to `AGENTS.md`. Pro: it works today. Con: one link per profile.
- A `SessionStart` hook that injects `AGENTS.md`. Pro: the plugin would carry it. Con: a new hook with its own failure modes, and the file would no longer load as instructions.

**Decision outcome.** Chosen option: keep the link. The README Quick start keeps its line for it.

**Consequences.** Instructions are installed by the link, skills and hooks by the plugin. A change to the always-loaded set needs no plugin update because the link points at the checkout.
