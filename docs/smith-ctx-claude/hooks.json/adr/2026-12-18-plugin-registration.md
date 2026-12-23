---
status: superseded
date: 2026-12-18
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: ["2026-12-23-plugin-name-smith"]
---

# 2026-12-18-plugin-registration — The Claude Code hooks register through one plugin loaded from the primary checkout

In the context of registering the Claude Code hooks of this repository in several profiles, facing manual entries that drift between profiles and keep retired scripts, the decision is for one Claude Code plugin whose hooks file `smith-ctx-claude/hooks.json` is committed with the scripts and which each profile installs once from the primary checkout, and against a script that writes each profile's settings file, against a managed settings file, and against a launcher environment variable, to achieve registration that changes with the commit that changes a hook, accepting a one-time install and a one-time cleanup of earlier entries in every profile.

**Context.** Hooks take effect only where a settings file registers them, and each profile has its own settings file and its own plugin folder (https://code.claude.com/docs/en/settings, "CLAUDE_CONFIG_DIR", retrieved 2026-12-18). A plugin's hooks file is read from the plugin root and its commands start at `${CLAUDE_PLUGIN_ROOT}` (https://code.claude.com/docs/en/plugins-reference). A marketplace added from a local path with a plugin source `./` loads the plugin in place (https://code.claude.com/docs/en/plugins/loading, "In-place and copied plugins"); checked on Claude Code 2.1.347 in a scratch plugin root: the plugin ran from the checkout, an edit of its hooks file reached the next session, and a hook fired once. A handler registered in a plugin and the same handler in a settings file both run (https://code.claude.com/docs/en/hooks, "runs once" applies to settings files only). The report of a plugin's hooks firing twice when both its marketplace copy and its cache copy load (https://github.com/anthropics/claude-code/issues/24115) was closed as not planned and locked, with no fix recorded; the check above did not reproduce it for a local-path marketplace. Claude Code records an install as a copy in its plugin cache at the commit, yet the hooks ran from the checkout, a committed change reached the next session without `claude plugin update`, and `update` replaced the cached copy and marked the old one with `.orphaned_at` (https://code.claude.com/docs/en/plugins/loading, "Find plugins on disk": a background cleanup removes it after 14 days). `claude plugin validate` accepts a plugin at the repository root and a hooks file outside a `hooks/` folder named by `plugin.json`.

**Decision drivers.** A hook change and its registration are one commit; an entry never names a script absent from the checkout it resolves to; retirement leaves nothing behind; no script of the repository edits a profile's settings file; each profile installs by a command its person types in that profile.

**Considered options.**

- A plugin loaded from the primary checkout. Pro: registration in the repository, retirement is a deleted line, the update is the checkout's fast-forward. Con: one install per profile, and entries of the manual era stay until removed once.
- A registrar script that merges the entries into each profile's settings file. Pro: no plugin. Con: every added, renamed or retired hook needs a run in every profile, and the script writes settings files that also hold credentials.
- A managed settings file for the machine. Pro: one file for all profiles. Con: needs administrator rights, acts on every profile by policy, and leaves the manual entries.
- The plugin directory through a launcher variable. Pro: nothing written to a settings file. Con: the launchers are outside the repository, and the manual entries still need removing.

**Decision outcome.** Chosen option: the plugin. `.claude-plugin/plugin.json` names `smith-ctx-claude/hooks.json` and carries no `version`, so the version Claude Code records is the commit; `.claude-plugin/marketplace.json` lists it with the source `./`. A test keeps every entry pointing at an existing script.

**Consequences.** A new hook goes live in the next session after the primary checkout is brought to the merge commit, with no update command, which keeps the rule that an entry never precedes its script. A person installs the plugin once per profile and removes earlier entries once with the filter in `smith-ctx-claude/references/HOOKS.md`; until then a hook may run twice. A profile of another account is changed only by its person's own command. The plugin root is the repository root, so the plugin also carries files that are not hooks; Claude Code loads only the hooks file named. A future change of Claude Code's plugin loading would supersede this record.
