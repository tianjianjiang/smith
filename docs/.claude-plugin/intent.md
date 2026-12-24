# Intent: the whole repository as one Claude Code plugin

## Problem

Claude Code receives the skills of this repository through a link that each
person creates by hand in each profile, from the profile's skills folder to the
checkout. It receives the hooks through a plugin that names only the hooks file
(`.claude-plugin/plugin.json`). The two reach Claude Code by different
routes: the hooks follow the repository, and the skills depend on a link that is
not part of it. A person with several profiles makes the link once per profile,
and a profile without it has the guards but not the skills.

## Proposed outcome

- One Claude Code plugin carries everything of this repository that Claude Code
  can load: the skills and the hooks, and a command or an agent if the
  repository has one.
- A person installs it once per profile with two commands typed in that
  profile's terminal.
- A change to a skill or to a hook reaches a profile through the commit that
  makes it: with the update commands of a GitHub install, or a pull of the
  checkout.
- No profile keeps the link from its skills folder to the checkout once the
  plugin is installed there; no document tells a reader to create it.
- Each skill is offered once in a profile, and its command reads
  `/smith:ship`; the short `/smith-ship` keeps working.
- What a plugin cannot carry is named, with the way each part is installed.
- The profiles of one person are switched in a stated order that never leaves a
  profile without skills, by steps that the person runs; no agent or test
  changes a profile.

## Affected users and systems

- People who use smith in Claude Code, in one or several profiles.
- `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`.
- The Claude Code lines of `README.md` ("Quick start", "Harness support") and
  of `smith-ctx-claude/REFERENCE.md`, `smith-ctx-claude/references/HOOKS.md`,
  `smith-mode-plan-claude/references/HOOKS.md` and `smith-skills/SKILL.md`,
  which describe the link.
- The checks that read skill names from a Claude Code session
  (`smith-ctx-claude/scripts/lib/skills-invoked.mjs` and its callers).
- The tests of the manifests and of the README.
- Other agents that read the same skill folders are not affected: the layout
  of the skills does not change.

## Constraints

- The skill folders stay where they are, as `smith-«name»/SKILL.md` at the
  repository root.
- A profile is changed only by its person's own commands.
- The plugin keeps the registration of
  [2026-12-18-plugin-registration](../smith-ctx-claude/hooks.json/adr/2026-12-18-plugin-registration.md):
  no `version`. The install is from GitHub, or from a checkout for work on smith
  ([2026-12-24-instructions-from-install](adr/2026-12-24-instructions-from-install.md)).
- The part for pi is in [the intent of its package](../package.json/intent.md).

### What Claude Code does (research, Claude Code 2.1.355, 2026-12-23)

Each line has the official source and, in quotation marks, the line it rests
on. "Live" is a check in a scratch configuration folder, never in a real
profile.

1. **How a plugin declares skills at the repository root.**
   https://code.claude.com/docs/en/plugins-reference, "Fields", key `skills`:
   "Directories to scan for skills, each a directory of `<name>/SKILL.md`
   folders or one folder holding `SKILL.md` directly. `"."` names the plugin
   root. Adds to the default `skills/` scan". "`skills` entries must be
   directories" ("Component path forms"), so a glob is not a form. With
   `"skills": ["."]` a plugin lists the 55 `smith-*` folders as
   `smith:smith-«name»`, and loads every other root folder that holds a
   `SKILL.md`, tracked or not (a scratch copy with one more such root folder
   listed 56 skills). The default folder `skills/` avoids both: a folder
   `skills/` with one tracked relative link per skill, `skills/ship` to
   `../smith-ship`, and no `skills` key. https://code.claude.com/docs/en/plugins/host-marketplace,
   "Share files within a marketplace with symlinks": "the symlink is preserved
   as a relative symlink in the cache, so it keeps resolving to the copied
   target at runtime"; only links that resolve inside the plugin's directory
   are kept. Live, with 55 such links and no `skills` key: 55 skills, the 7
   hook events as before, and a link at the root to a skill outside the
   repository was not loaded. `evals/`, `.deprecated/`, `docs/`, `tests/` and
   `tools/` are not scanned. The whole repository is still copied into the
   plugin cache, since the plugin root is the repository root.
2. **Naming.** https://code.claude.com/docs/en/skills, "Where skills live":
   a plugin skill is available "as `/plugin-name:skill-name`", and the last
   segment is the folder name under `skills/`, so the links give `/smith:ship`.
   The bare `/smith-ship` also invokes a skill "unless another command already
   uses that name" ("How a skill gets its command name"), through its front
   matter `name`, which stays `smith-ship`; `smith:smith-ship` runs it too. The
   `@smith-«name»/SKILL.md` references are file pointers inside the
   repository, not skill names, and do not change. A Skill call for a plugin
   skill carries the qualified name, `smith:ship`, and the text delivered
   after it begins with the base directory `«root»/skills/ship`.
   `smith-ctx-claude/scripts/lib/skills-invoked.mjs` keeps a name whole, so it
   needs to read both forms as `smith-ship`; `correction-census.mjs` strips the
   prefix and so reads `ship`; `typed-ship-or-review.mjs` reads only the typed
   `/smith-ship`. The `skill-router` named in the brief is gone: see "Out of
   scope".
3. **Double load.** https://code.claude.com/docs/en/skills, "Where skills
   live": "A plugin skill and a skill at any of the locations above | Both
   load, because plugin skills are namespaced as `/plugin-name:skill-name`".
   In a session of a scratch profile with this layout it did not: while the
   profile link was in place, `/skills` listed the 55 bare names (`smith-ship`)
   and no `smith:ship`, because both paths reach the same file and only the
   linked one is listed; after the link was removed it listed the 55 names
   `smith:«name»` and no bare name. So the names `smith:«name»` appear only
   after the removal, and the check that the plugin holds the skills before it
   is `claude plugin details smith@smith`. Neither path breaks the other, so
   the safe order is: check the plugin, then remove the link.
4. **Plugin name.** https://code.claude.com/docs/en/plugins-reference,
   "name": "Claude Code namespaces every component under it". Live: after the
   manifests were renamed to `smith`, the installed `smith-hooks@smith`
   reported "Plugin smith-hooks not found in marketplace smith" and failed to
   load; `claude plugin install smith@smith` succeeded beside it;
   `claude plugin uninstall smith-hooks@smith` removed its `enabledPlugins`
   key and kept `smith@smith`. So a rename alone leaves each profile without
   its guards from the checkout's pull until the reinstall. The marketplace
   catalog has a field for it, https://code.claude.com/docs/en/plugins/host-marketplace,
   "Migrate users with a renames map": "add a top-level `renames` map to
   `marketplace.json` so Claude Code migrates existing users instead of
   reporting `Plugin "<name>" not found in marketplace`". Live, with
   `"renames": {"smith-hooks": "smith"}`: `claude plugin list` rewrote
   `enabledPlugins` to `smith@smith`, and `claude plugin details smith` listed
   55 skills and the 7 hook events, with no install or uninstall. The
   marketplace `smith` stays valid.
5. **Install and update.** https://code.claude.com/docs/en/plugins/loading,
   "Versions and updates": "A plugin loaded in place from a marketplace you
   added from a local path loads its current source files at every session
   start, whatever its version string says." For a marketplace added from a
   GitHub repository the same page gives, for a plugin whose source is a
   relative path inside it, "The commit SHA of the installed directory" as the
   version when no `version` is set, and auto-update is "off for most other
   marketplaces" ("Which marketplaces and plugins auto-update"), so a profile
   runs `claude plugin marketplace update smith` and
   `claude plugin update smith@smith` to receive a commit. This is the
   install since
   [2026-12-24-instructions-from-install](adr/2026-12-24-instructions-from-install.md);
   a local checkout is for work on smith.
6. **What a plugin cannot carry.**
   https://code.claude.com/docs/en/plugins/components, "Skills": "Claude Code
   doesn't load a `CLAUDE.md` at the plugin root". The manifest fields
   (plugins-reference, "Fields") have no key for instructions, permissions,
   attribution or `enabledPlugins`. The always-loaded
   instructions therefore arrive through hooks
   ([2026-12-24-instructions-from-install](adr/2026-12-24-instructions-from-install.md)),
   and two things stay outside: the `settings.json` keys of a
   profile (for example the attribution keys that `smith-style` names), and
   the marketplace registration and install (two commands per profile).
7. **Commands and agents.** The repository holds no `commands/` or `agents/`
   folder outside `.deprecated/`. A slash command of smith is a skill whose
   body starts with `# /smith-«name»`, and a plugin runs it as a skill
   (https://code.claude.com/docs/en/plugins/components, "Commands": "Commands
   are the older format ... write new ones as skills"). Nothing is added.

## Open questions

- Is the profile of another account switched by its person, as recorded for
  the hooks, with the steps of `smith-ctx-claude/references/HOOKS.md`? The
  recommended answer is yes.
- Do the names in a session read as decided in
  [2026-12-23-plugin-name-smith](adr/2026-12-23-plugin-name-smith.md) and
  [2026-12-23-skill-links](adr/2026-12-23-skill-links.md)? A live session with
  a sign-in confirms it the first time a profile is switched.

## Out of scope

- The pi half: skills in the pi package (`package.json`, `docs/package.json/`
  and the pi lines of `README.md`) is another change.
- The line "Claude Code Skills Integration" of `AGENTS.md`: already moved out
  of `AGENTS.md` into `smith-ctx-claude/REFERENCE.md`, "Skills Directory
  Integration", by
  [2026-12-08-claude-code-parts-out](../AGENTS.md/adr/2026-12-08-claude-code-parts-out.md).
  `AGENTS.md` holds no link line today (`grep -n "ln -sf" AGENTS.md` prints
  nothing), so nothing is dropped there; the line is dropped from
  `REFERENCE.md`.
- The check `skill-router`: removed by
  [2026-12-08-remove-skill-router](../smith-ctx-claude/scripts/skill-router.mjs/adr/2026-12-08-remove-skill-router.md);
  no file of `smith-ctx-claude/scripts/` is named that. The check that reads
  skill names is `skill-load-gate` through `lib/skills-invoked.mjs`.
- `skill-read-substitution-guard` marks a read of a `SKILL.md` by a path
  marker (`/skills/`, `/.smith/`, `/plugins/cache/smith/`). A GitHub install matches
  the last one and a checkout at `$HOME/.smith` the second; a checkout at
  another path matches none.
- The `smith-serena` paragraph on writes through a directory link: it describes
  Claude Code's behaviour in general and stays true.
- The change of any profile: the person runs the steps.
