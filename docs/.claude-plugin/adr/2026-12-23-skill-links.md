---
status: accepted
date: 2026-12-23
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-23-skill-links — The plugin reaches the skills through tracked links in skills/

In the context of a plugin whose skills sit as `smith-«name»/SKILL.md` folders at the repository root and whose commands should read `/smith:ship`, facing a default scan of a `skills/` folder that does not exist and a prefix that doubles when the folder name is used, the decision is a folder `skills/` that holds one tracked relative link per skill, `skills/ship` to `../smith-ship`, with `plugin.json` carrying no `skills` key, and against declaring the repository root, against renaming each skill by its front matter and against renaming the folders, to achieve commands and skill names of the form `smith:ship` while the skill folders, their `name` and every pointer stay as they are, accepting one link to add for each new skill and to remove for each retired one.

**Context.** Claude Code names a plugin skill "as `/plugin-name:skill-name`" (https://code.claude.com/docs/en/skills, "Where skills live"), and the last segment is the folder name in the plugin's default `skills/` folder. Links inside the plugin's own directory are kept: "the symlink is preserved as a relative symlink in the cache, so it keeps resolving to the copied target at runtime", and only links that resolve inside the plugin directory are preserved (https://code.claude.com/docs/en/plugins/host-marketplace, "Share files within a marketplace with symlinks"). Checked on Claude Code 2.1.355 in a scratch config folder with 55 such links and the manifests of this change: the plugin listed 55 skills, the 7 hook events loaded as before, and a link at the repository root to a skill outside the repository was not loaded.

**Decision drivers.** The skill folders stay where other agents and the tests read them; the commands are short; a root folder that holds a `SKILL.md` for another purpose, tracked or not, never becomes a skill.

**Considered options.**

- Links in `skills/`. Pro: short names, no move, and only what the folder lists loads. Con: a link to keep in step with each skill; a test fails for a skill without a link and for a link without a skill.
- `"skills": ["."]` in `plugin.json`. Pro: no links. Con: the skills are listed as `smith:smith-ship`, and every root folder that holds a `SKILL.md`, tracked or not, loads.
- `name: ship` in the front matter of each skill. Pro: `/smith:ship` works. Con: the list still shows `smith:smith-ship`, `/smith-ship` stops working, and pi would show `/skill:ship`.
- Renaming the skill folders. Pro: short names everywhere. Con: every path, pointer and test changes, and pi loses the prefix.

**Decision outcome.** Chosen option: the links. An earlier record of the pi package rejected linking skill roots into a skills folder because the links brought in the skills of other repositories and dirtied the checkout. That does not apply here: these links are tracked, relative and point only inside this repository, so no other repository's skill can enter and the checkout stays clean. A skill that one machine keeps only for itself gets its own link in `skills/`, excluded from git.

**Consequences.** A new skill needs its link in the same change, a retired skill loses it, and `tests/.claude-plugin/plugin.json.sh` checks both directions. A skill is invoked as `smith:ship`; `smith:smith-ship` and the bare `/smith-ship` also run it, and a session name such as `smith:ship` or a base directory ending in `skills/ship` stands for the folder `smith-ship`.
