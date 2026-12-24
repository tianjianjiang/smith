# Plan: the whole repository as one Claude Code plugin

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decisions, in `adr/`.

## Files that change

- `.claude-plugin/plugin.json`: `name` becomes `smith`, `description` says
  skills and hooks. No `version`, no `skills` key.
- `.claude-plugin/marketplace.json`: the description and the plugin entry
  become `smith`; the marketplace name and the source `./` stay; the map
  `"renames": {"smith-hooks": "smith"}` is added and is never edited, only
  added to.
- `skills/` (new): one tracked relative link per skill, `skills/ship` to
  `../smith-ship`, 55 of them.
- `README.md`, "Quick start" Claude Code: the line that links the checkout as
  the skills folder leaves; two lines add the marketplace and install
  `smith@smith`; the text and the smoke test show `/smith:ship` and say once
  that `/smith-ship` also works. "Harness support", Claude Code row: skills and
  guards both come from the plugin `smith`. Only the Claude Code lines are
  touched; the pi lines belong to another change.
- `smith-ctx-claude/REFERENCE.md`, "Skills Directory Integration": the link line
  and the sentence on where Claude Code discovers skills give way to the plugin
  install and the names `smith:ship`; the Skill-tool paragraph stays.
- `smith-ctx-claude/references/HOOKS.md`, "Registration": the plugin is `smith`,
  carries skills and hooks; the profile steps below; the sentence that names the
  skills link as the primary checkout names the plugin loaded in place.
- `smith-mode-plan-claude/references/HOOKS.md`, "Copy the Skills": the two
  `ln -sf` lines give way to a pointer to the install of the plugin.
- `smith-skills/SKILL.md`: the sentence that says discovery works because the
  checkout is linked as the skills folder says that the plugin carries the
  skills; one more item under "When creating skill files" names the link in
  `skills/`. `.deprecated/README.md`: one sentence that the link goes when a
  skill is retired. Skill text; the owner reviews the sentences.
- `smith-ctx-claude/scripts/lib/skill-name.mjs` (new): the rule that reads a
  session's skill name or base directory as the folder name. Used by
  `lib/skills-invoked.mjs`, `correction-census.mjs` and
  `lib/typed-ship-or-review.mjs`.
- `docs/smith-ctx-claude/hooks.json/spec.md`: `§manifest` says that
  `§plugin-manifest` of this folder replaces it.
  `docs/smith-ctx-claude/hooks.json/adr/2026-12-18-plugin-registration.md`:
  `status: superseded`, `superseded-by` names `2026-12-23-plugin-name-smith`,
  now that record is accepted.
- Tests: `tests/.claude-plugin/plugin.json.sh` (new),
  `tests/smith-ctx-claude/hooks.json.sh` (the name and marketplace lines move to
  the new test), `tests/README.md.sh`,
  `tests/smith-ctx-claude/scripts/lib/skills-invoked.sh`,
  `tests/smith-ctx-claude/scripts/correction-census.sh` and
  `tests/smith-ctx-claude/scripts/external-write-guard.sh`.
- `docs/.claude-plugin/`: these documents.

`AGENTS.md` does not change: it holds no link line (see "Out of scope" of
`intent.md`).

## Order of work

1. Commit these documents.
1a. The change of the profile paths merges first: every path that runs or reads
   a script through a profile's skills folder moves to the folder of the skill
   ([2026-12-23-skill-folder-paths](../smith-preflight/adr/2026-12-23-skill-folder-paths.md)).
   No link is removed in any profile before it has merged. This branch is
   rebased onto it.
2. Write the tests of `spec.md` first and run them: each fails against the
   current manifests, README, links and readers of skill names.
3. Add the links, change the manifests, then the texts, then the readers of
   skill names, until the tests pass.
4. Run the affected tests, then `sh tools/test/run.sh --all`, then
   `claude plugin validate .`.
5. Ship with `/smith-ship`.
6. After the merge and the fast-forward of the primary checkout, the person of
   each profile runs the steps under "Profile steps" (not part of the change;
   no agent or test touches a profile).

## Profile steps

Written in `smith-ctx-claude/references/HOOKS.md`, "Registration". For each
profile, in a terminal of that profile (set `CLAUDE_CONFIG_DIR` first for a
profile other than the default). The change of 1a must have merged first.

1. Bring the primary checkout to the merge commit (`git pull --ff-only`).
2. Start a new session. The map `renames` moves the profile to `smith@smith` by
   itself, the same four hooks run, and the guards never stop; no command is
   needed. `claude plugin list` then shows `smith@smith` enabled and no
   `smith-hooks`, `claude plugin details smith@smith` lists the skills and the
   hook events, and `/hooks` lists each handler once. While the profile link
   exists, `/skills` lists the bare names (`smith-ship`) and not
   `smith:ship`: both paths reach the same file and only the linked one is
   listed.
3. If the profile's skills folder is a link to the checkout (`test -L`), move
   it to the Trash with `/usr/bin/trash`, never its target. A link that points
   at another profile's link is moved before the link it points at, so that
   no link is left dangling. If the folder is a real folder, stop and report.
4. Start a new session: `/skills` lists each skill as `smith:«name»` and no bare
   name; run the smoke test of the README.

A skill that one machine keeps only for itself needs its own link in `skills/`,
excluded from git (`.git/info/exclude`).

Undo of step 3: put the link back with `ln -s`. Undo of the change: after a
plain revert, `smith@smith` is "not found in marketplace smith", no hook runs
in any profile and a marketplace update does not help. The reverted marketplace
must carry `"renames": {"smith": "smith-hooks"}`; the next session then runs all
the hooks as `smith-hooks@smith` without a command. A profile whose skills link
was removed needs it back, because the reverted plugin has no `skills/` folder.

## Risks

- A path that runs a script through the profile's skills folder fails once the
  link is gone; 1a removes them first. A link that points at another profile's
  link is removed before its target.
- A live session with a sign-in was not available in the checks here. The names
  rest on the documentation and on the runs of the coordinator: the Skill call
  carries `smith:ship`, the base directory ends in `skills/ship`, and
  `/smith-ship` still runs; the first profile that is switched confirms them.
- Until a profile's link is removed it lists the bare names and not
  `smith:«name»`; a check of `/skills` before the removal looks like a failure
  and is not: `claude plugin details smith@smith` is the check that the plugin
  holds the skills.
- A skill added without its link is not offered by the plugin;
  `§skill-links` fails the change that forgets it.
- A link that points outside the repository is not loaded by Claude Code, and
  the test refuses an absolute target.
- A skill that a machine keeps only for itself needs its own link in `skills/`,
  excluded from git; without it the plugin does not offer that skill.
- `README.md` is edited by the pi change at the same time. Only the Claude Code
  lines are touched here; rebase if the other change lands first.

## Proof

- `sh tests/.claude-plugin/plugin.json.sh` prints `PASS`, and before the
  manifests and the links change it fails on `§plugin-manifest` and
  `§skill-links`.
- `claude plugin validate .` at the repository root exits 0 with the warnings it
  gives today (no `version`, no `author`) and no new one.
- In a scratch `CLAUDE_CONFIG_DIR`, with a copy of the tracked files
  (`git archive`): `claude plugin marketplace add «copy»` and
  `claude plugin install smith@smith` succeed, and
  `claude plugin details smith` lists as many skills as tracked
  `smith-*/SKILL.md` (`git ls-files 'smith-*/SKILL.md' | wc -l`, 55 today) and
  7 hook events; a link at the root to a skill outside the repository adds none.
- In a scratch `CLAUDE_CONFIG_DIR` with the earlier commit installed as
  `smith-hooks@smith`: after the manifests change and
  `claude plugin marketplace update smith`, `claude plugin list` leaves
  `smith@smith` enabled and no `smith-hooks` key in the settings.
- `sh tests/smith-ctx-claude/scripts/lib/skills-invoked.sh`,
  `correction-census.sh` and `external-write-guard.sh` print `PASS` and include
  the cases of `smith:ship`, `smith:smith-ship`, `other:ship` and the link
  folder.
- `sh tests/README.md.sh` prints `PASS`.
- `grep -rn 'claude/skills' README.md AGENTS.md smith-ctx-claude/REFERENCE.md`
  prints nothing.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
