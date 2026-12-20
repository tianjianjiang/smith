# Intent: automatic registration of the Claude Code hooks

## Problem

The hooks of smith take effect in Claude Code only once someone registers
each one by hand in a profile's settings file. A person who keeps several
profiles repeats that for every profile and again for every hook that is
added, renamed or retired. The profiles drift: one holds a hook the others
lack, and a hook whose script was retired stays registered until someone
finds it. The one registration block in `smith-ctx-claude/references/HOOKS.md`
does not list every hook, so a person who follows only that block misses
several.

## Proposed outcome

- Adding, renaming or retiring a hook is a change in this repository, and
  nothing else: after the change is merged and the primary checkout is
  brought up to date, every profile that installed the registration once runs
  the new set of hooks.
- A hook never runs twice because it is registered in two places.
- A retired hook leaves with the commit that retires its script; no profile
  keeps an entry that names a script the repository no longer has.
- The registration order of the repository is kept: an entry never goes live
  before the script it names is on the branch the entry resolves to.
- A person installs the registration once per profile, with a command typed in
  a terminal of that profile. No agent and no test runs it against a profile.
- The hooks that earlier manual registration left in a profile are removed once,
  by a command whose effect on the settings file is shown before the file is
  replaced and which keeps a backup.

## Affected users and systems

- People who run Claude Code with smith, on one profile or several.
- `smith-ctx-claude/hooks.json` (new), `.claude-plugin/plugin.json` (new),
  `.claude-plugin/marketplace.json` (new), the "Registration" section of
  `smith-ctx-claude/references/HOOKS.md`, the README "Hooks" section, and the
  statements about registration in `smith-ctx-claude`, `smith-git`,
  `smith-standards`, `smith-serena` and `smith-mode-plan-claude`, and one
  line of `smith-tools/SKILL.md` that the change makes wrong.
- The tests `tests/smith-ctx-claude/hooks.json.sh`.

## Constraints

- The pi side is independent: it reads no Claude Code file, folder or
  variable and the change shares no file with it (`docs/package.json/`).
- A profile of another account stays separate: nothing in the repository
  runs against a profile's settings file or configuration folder.
- Claude Code's own documentation and behaviour decide what can be
  registered and how; the evidence is in the ADR.

## Open questions

- Whether the maintainer gives a standing yes for an agent to run the one-time
  steps over the profiles of other accounts. Until then each step is typed by
  the person in that profile's terminal.
- The `timeout` values of seven handlers read like milliseconds (`5000`,
  `10000`, `30000`) while Claude Code counts seconds
  (https://code.claude.com/docs/en/hooks, "Common fields", retrieved
  2026-12-18). The registration kept them as the profiles held them. Decided
  on 2026-12-20: each is written in seconds, ten times the longest
  measured run of its script, or 600 where none was measured
  ([2026-12-20-timeouts-in-seconds](adr/2026-12-20-timeouts-in-seconds.md),
  `proposed`).

## Out of scope

- Registration of Claude Code hooks that a project or a person writes
  themselves.
- A step in the ship procedure that reads every settings file before a merge
  of a hook change. With the registration in the repository, a hook change and
  its registration are one commit, so there is no settings file to read.
- Registration of the pi extensions (`docs/package.json/`).
- Hook behaviour: no hook script changes.
- Managed settings and launcher environment variables as ways to register
  (considered in the ADR).
