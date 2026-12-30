---
status: accepted
date: 2026-12-23
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: ["2026-12-18-plugin-registration"]
superseded-by: []
---

# 2026-12-23-plugin-name-smith — The plugin is named smith

In the context of a plugin that carries the skills and the hooks, facing the name `smith-hooks` that says only hooks and that would prefix every skill as `smith-hooks:smith-«name»`, the decision is to rename the plugin to `smith` in `plugin.json` and in the marketplace entry, adding the map `"renames": {"smith-hooks": "smith"}` to the marketplace, keeping the marketplace name `smith`, the source `./` and the absence of a `version` of [2026-12-18-plugin-registration](../../smith-ctx-claude/hooks.json/adr/2026-12-18-plugin-registration.md), and against keeping the name, to achieve names that describe what is installed, accepting a map that stays in the catalog as history.

**Context.** "Claude Code namespaces every component under" the plugin name (https://code.claude.com/docs/en/plugins-reference, "name"), so the name is part of every skill's invocation: `/smith:ship` with the links of [2026-12-23-skill-links](2026-12-23-skill-links.md), and the bare `/smith-ship` also runs it "unless another command already uses that name" (https://code.claude.com/docs/en/skills, "How a skill gets its command name"). Checked on Claude Code 2.1.355 in a scratch config folder: after the rename, the installed `smith-hooks@smith` showed "Plugin smith-hooks not found in marketplace smith" and failed to load, `claude plugin install smith@smith` succeeded beside it, and `claude plugin uninstall smith-hooks@smith` removed its `enabledPlugins` entry and left `smith@smith`. Alone, the rename takes the guards away from every profile at the pull, since the installed plugin fails to load until the reinstall. The marketplace field `renames` migrates them (https://code.claude.com/docs/en/plugins/host-marketplace, "Migrate users with a renames map"): with `"renames": {"smith-hooks": "smith"}`, `claude plugin list` rewrote `enabledPlugins` to `smith@smith`, and the plugin then loaded under its new name with its skills and hooks, with no install or uninstall. A session in a scratch profile that had `smith-hooks@smith` installed, after its checkout moved to this change, ran the same four hooks under `smith@smith` and rewrote `enabledPlugins` by itself, with no command. The name `smith` passes `claude plugin validate`, whose reserved names start with `claude-` or `anthropic-`.

**Decision drivers.** A name that matches the contents; a short prefix; no hook runs twice during the move.

**Considered options.**

- Rename to `smith`. Pro: the name matches the repository and the prefix is short. Con: the map must stay in the catalog.
- Keep `smith-hooks`. Pro: no profile step. Con: the name is wrong, and skills would read `smith-hooks:smith-ship`.

**Decision outcome.** Chosen option: `smith`. The marketplace carries `"renames": {"smith-hooks": "smith"}`, which Claude Code follows when a session starts, so a profile needs no command, no install and no uninstall, and never runs without its hooks. The map is kept as history and is never edited, only added to.

**Consequences.** [2026-12-18-plugin-registration](../../smith-ctx-claude/hooks.json/adr/2026-12-18-plugin-registration.md) is superseded: its name, `smith-hooks`, no longer exists. Its other parts stand in this record. The profile steps, without an install, are in `smith-ctx-claude/references/HOOKS.md`, "Registration".
