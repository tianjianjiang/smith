# Spec: the whole repository as one Claude Code plugin

> What is asked for, in `intent.md`; the decisions, in `adr/`; the order of
> work, in `plan.md`. The manifests are `.claude-plugin/plugin.json` and
> `.claude-plugin/marketplace.json`. The hooks file is
> `smith-ctx-claude/hooks.json`, specified in
> `docs/smith-ctx-claude/hooks.json/spec.md`; its section `§manifest` is
> replaced by `§plugin-manifest` below. The tests are
> `tests/.claude-plugin/plugin.json.sh` (`§plugin-manifest`, `§skill-links`,
> `§plugin-skill-count`, `§instructions-from-install`),
> `tests/smith-ctx-claude/scripts/always-loaded.sh` and
> `tests/smith-ctx-pi/scripts/always-loaded.sh` (`§instructions-from-install`),
> `tests/smith-ctx-claude/scripts/lib/skills-invoked.sh`
> (`§qualified-skill-call`), `tests/smith-ctx-claude/scripts/correction-census.sh`,
> `tests/smith-ctx-claude/scripts/lib/typed-ship-or-review.sh` and
> `tests/smith-ctx-claude/scripts/external-write-guard.sh` (`§session-names`),
> `tests/README.md.sh` (`§quick-start-plugin`),
> `tests/smith-ctx-claude/hooks.json.sh` (`§registration-steps`) and
> `tests/smith-skills/SKILL.md.sh` (`§no-skills-link`, `§no-home-link`, `§skill-authoring`).

## §plugin-manifest

**EARS**: `.claude-plugin/plugin.json` shall name the plugin `smith`, name
`smith-ctx-claude/hooks.json` as its hooks file, carry no `version` and no
`skills` key; `.claude-plugin/marketplace.json` shall be named `smith`, list the
plugin `smith` with the source `./`, and carry the map `renames` with the one
entry `smith-hooks` to `smith`
([2026-12-23-plugin-name-smith](adr/2026-12-23-plugin-name-smith.md)).

**GWT**:
- Given the two manifests
- When their fields are read
- Then `plugin.json` has `name` equal to `smith`, `hooks` equal to
  `./smith-ctx-claude/hooks.json`, no `version` and no `skills`; and
  `marketplace.json` has `name` equal to `smith`, a plugin named `smith` whose
  `source` is `./`, and `renames` equal to `{"smith-hooks": "smith"}`; where
  `claude` is on `PATH`, `claude plugin validate` of the repository root exits
  0, so a map that does not resolve is refused.

## §skill-links

**EARS**: The folder `skills/` shall hold, for each tracked folder
`smith-«name»` that holds a `SKILL.md`, one tracked symbolic link `«name»` whose
target is the relative path `../smith-«name»`, and no other entry; and the
`name` in the front matter of that `SKILL.md` shall be `smith-«name»`
([2026-12-23-skill-links](adr/2026-12-23-skill-links.md)).

**GWT**:
- Given the tracked files (`git ls-files -s`)
- When the entries of `skills/` and the folders `smith-*` with a `SKILL.md` are
  paired
- Then each pair holds one link of mode `120000` with the target
  `../smith-«name»`; a skill folder without a link, a link without a folder, an
  absolute target and a `name` that differs from the folder each make the test
  fail naming the entry.

## §plugin-skill-count

**EARS**: Where `claude` is on `PATH`, a plugin installed from a clean copy of
the tracked files into a scratch configuration folder shall list as many skills
as there are tracked `smith-«name»` folders with a `SKILL.md`, and the hook
events of `hooks.json`.

**GWT**:
- Given `claude` on `PATH`, an empty scratch `CLAUDE_CONFIG_DIR` and a copy of
  the tracked files (`git archive`)
- When the copy is added as a marketplace, `smith@smith` is installed, and
  `claude plugin details smith` is read
- Then it lists 55 skills (the tracked folders at the time of writing) and the
  8 hook events; without `claude` the check is skipped and says so. No real
  profile is read or written.

## §qualified-skill-call

**EARS**: When a session transcript holds a successful `Skill` call, the skills
the session has loaded shall include the folder name of the skill: the call
`smith:ship` and `smith:smith-ship` mean `smith-ship`, a base directory that is
a link to `smith-ship` (`«root»/skills/ship`) means `smith-ship`, and the bare
`smith-ship` means itself; a call of another plugin such as `other:ship`, or a
real folder `other/skills/ship`, never means `smith-ship`.

**GWT**:
- Given transcripts with a `Skill` call for each of those forms and its
  successful result, and a delivered text that begins "Base directory for this
  skill: " with a link folder `skills/ship` in a scratch tree
- When `skillsLoadedInSession` reads them
  (`smith-ctx-claude/scripts/lib/skills-invoked.mjs`)
- Then the set holds `smith-ship` for the first four and for the link, and holds
  neither `smith-ship` nor the other plugin's skill as `smith-ship` for
  `other:ship` and for the real folder.

## §session-names

**EARS**: Every other reader of skill names from a session shall read
`smith:ship` and `smith:smith-ship` as `smith-ship`: `correction-census.mjs`,
and the typed command of `lib/typed-ship-or-review.mjs`, where
`<command-name>/smith:ship</command-name>` counts as `/smith-ship` and
`/smith:review` as `/smith-review`; no reader shall count `other:ship`; and a
typed command shall count only when the whole name was typed, followed by white
space or the end of the text, so that `/smith-shipping`, `/smith-review-claude`
and `/smith:ship-x` count for neither.

**GWT**:
- Given a transcript with a `Skill` call `smith:ship`, and human turns that
  start with each typed form
- When `correction-census.mjs` counts the loaded skills and
  `invokedShipOrReview` reads the transcript
  (`tests/smith-ctx-claude/scripts/lib/typed-ship-or-review.sh`)
- Then the census holds `smith-ship`, and `invokedShipOrReview` is true for
  `/smith-ship`, `/smith-ship now`, `/smith:ship`, `/smith:smith-ship` and a
  line break after the name, and the same for review, and false for
  `/smith-shipping`, `/smith-review-claude`, `/smith:ship-x`,
  `/smith:review-claude`, `/other:ship`, `please run /smith:ship` and a turn
  without a human origin.

## §quick-start-plugin

**EARS**: The Claude Code part of the README Quick start shall give the two
commands that add `tianjianjiang/smith` as a marketplace and install
`smith@smith`, the part for pi shall install the package from GitHub, neither
shall clone the repository or link a file, and the Claude Code part shall show
commands as `/smith:ship`, and shall not give a line that links the checkout as
the skills folder.

**GWT**:
- Given the section "Claude Code" of "Quick start" in `README.md`
- When its shell block and text are read
- Then it holds `claude plugin marketplace add` and
  `claude plugin install smith@smith`, no `ln -s` and no `git clone`, the text `/smith:ship` and one sentence that `/smith-ship` also
  works, and no `.claude/skills` link.

## §registration-steps

**EARS**: The section "Registration" of `smith-ctx-claude/references/HOOKS.md`
shall give, in this order, the checkout update, a new session whose guards run
under `smith@smith` with no command, the check that the plugin holds the skills
(`claude plugin details smith@smith`), the move of the skills link of the
profile to the Trash when it is a link, and a second new session; shall say that
no install and no uninstall is needed because of the map `renames`; shall say
that a skill kept on one machine needs its own link in `skills/`, excluded from
git; and `smith-ctx-claude/REFERENCE.md` shall give no link line.

**GWT**:
- Given the section "Registration"
- When the line numbers of `claude plugin details smith@smith` and
  `/usr/bin/trash` are read
- Then the check comes before the removal of the link
  ([2026-12-23-skills-link-retired](adr/2026-12-23-skills-link-retired.md)), and
  the text holds no `claude plugin install smith-hooks` and the word `renames`.

## §no-skills-link

**EARS**: No tracked file outside `docs/`, `tests/`, `tools/`, `evals/` and
`.deprecated/` shall tell a reader to link the checkout as a profile's skills
folder, and none shall run or read a path inside a profile's skills folder, so
that removing the link breaks nothing
([2026-12-23-skill-folder-paths](../smith-preflight/adr/2026-12-23-skill-folder-paths.md)).

**GWT**:
- Given the tracked files outside those folders
- When they are searched for a link command, or any path, whose target is a
  `.claude/skills` folder or a `skills` folder of `CLAUDE_CONFIG_DIR`
- Then nothing is found; a line in `README.md` that links the checkout as the
  skills folder makes the test fail naming the file.

## §instructions-from-install

**EARS**: The plugin shall add `AGENTS.md` and each skill that its "Always
loaded" line names, whole, to the context of a session that starts, is cleared
or is compacted, and to that of every subagent except `Explore`, `Plan`,
`web-fetch` and `fork`; the pi package shall put the same files in the system prompt; each text
shall stay within the 10,000 characters that Claude Code passes on from one hook
output; and `plugin.json` shall carry no key for them
([2026-12-24-instructions-from-install](adr/2026-12-24-instructions-from-install.md)).

**GWT**:
- Given `AGENTS.md`, `hooks.json` and the two scripts `always-loaded.mjs`
- When the registered handlers and the extension run
- Then the handlers of `SessionStart` and of `SubagentStart` deliver exactly the
  files of that line and `AGENTS.md`, each ending with the text of its file and
  within the cap and naming the full path of its file; the section `smith_always_loaded` holds each file whole and
  leaves other sections as they are; a file outside the list is refused by name;
  and `plugin.json` has no key outside `name`, `description`, `repository` and
  `hooks`.

## §no-home-link

**EARS**: No tracked file outside `docs/`, `tests/`, `tools/`, `evals/` and
`.deprecated/` shall name a path below `~/.smith`.

**GWT**:
- Given the tracked files outside those folders
- When they are searched for `~/.smith` and `$HOME/.smith`
- Then nothing is found.

## §skill-authoring

**EARS**: `smith-skills/SKILL.md` shall tell the author of a new skill to add
its link in `skills/`, and, where it describes retiring a skill, to remove it.

**GWT**:
- Given `smith-skills/SKILL.md`
- When it is searched for `skills/`
- Then one sentence names the link of a new skill; the test `§skill-links`
  fails when the author forgets it.
