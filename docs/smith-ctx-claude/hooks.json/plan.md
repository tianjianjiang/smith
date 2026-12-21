# Plan: automatic registration of the Claude Code hooks

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decisions, in `adr/`.

## Files that change

- `smith-ctx-claude/hooks.json` (new): every hook handler, from the entries
  the profiles hold today, with `${CLAUDE_PLUGIN_ROOT}` paths and with
  `link-worktree-memories.sh` added.
- `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` (new).
- `tests/smith-ctx-claude/hooks.json.sh` (new) and the fixture
  `tools/test/fixtures/smith-ctx-claude/hooks.json/settings.json` (new).
- `smith-ctx-claude/references/HOOKS.md`: "Registration" says how the plugin is
  installed and how earlier manual entries are removed; the single JSON block
  that duplicated the registration leaves.
- The statements that registration is manual or user-global, which the change
  makes wrong: `README.md` "Hooks", `smith-ctx-claude/REFERENCE.md`,
  `smith-ctx-claude/SKILL.md`, `smith-git/SKILL.md`,
  `smith-git/references/HOOKS.md`, `smith-standards/references/HOOKS.md`,
  `smith-serena/references/HOOKS.md`, `smith-mode-plan-claude/references/HOOKS.md`
  and `smith-tools/SKILL.md`.
- `docs/smith-ctx-claude/hooks.json/`: these documents.

## Order of work

1. Commit these documents.
2. Write `tests/smith-ctx-claude/hooks.json.sh` with its fixture; run it; it
   fails because `hooks.json` and the manifests do not exist.
3. Add `hooks.json` and the two manifests until the test passes.
4. Change the texts listed above.
5. Run the repository's test runner and `claude plugin validate`.
6. Ship with `/smith-ship`.

## Risks

- A guard behaves differently when its path starts at the plugin root instead of
  at a home folder. Checked once in a scratch plugin root: a model-less run of
  `claude -p` with the plugin loaded ran seven hooks once each, from the
  checkout path.
- Claude Code could load a plugin from two places and run each hook twice
  (https://github.com/anthropics/claude-code/issues/24115, closed as not
  planned and locked). A marketplace added from a local path was observed to run
  a hook once; the ADR records the check, and a profile that sees a hook twice
  has an earlier manual entry left, which the cleanup removes.
- A profile that keeps both its earlier manual entries and the plugin runs every
  hook twice; the cleanup in `HOOKS.md` is the remedy and is shown before use.
- Claude Code records the install as a copy in its plugin cache at the commit;
  the hooks run from the checkout, so a hook change reaches the next session
  without `claude plugin update` (checked in a scratch plugin root), and the
  update only replaces the cached copy.
- The `SKILL.md` lines this change edits (`smith-tools`, `smith-git`,
  `smith-ctx-claude`, `smith-ctx-pi`) correct statements the change makes false
  and add no instruction or pointer line, so no behaviour case is written for
  them.
- The `timeout` values that read like milliseconds were carried over unchanged;
  the section dated 2026-12-20 changes them.

## Proof

- `sh tests/smith-ctx-claude/hooks.json.sh` prints `PASS: hooks.json`; before the
  files exist it fails.
- `claude plugin validate .` at the repository root exits 0 and lists 44
  `hooks:` lines, one per handler.
- In a scratch plugin root, `claude plugin marketplace add «checkout»` and
  `claude plugin install smith-hooks@smith` succeed, and
  `claude -p … --debug-file «file»` shows each plugin hook that fired exactly
  once.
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

## 2026-12-20: timeouts in seconds

Files that change: `smith-ctx-claude/hooks.json` (seven `timeout` values, in
seconds: 5, 30, 5, 5, 60, 10 and 600, and a `timeout` of 30 for
`on-session-compact.sh`, which had none; the table of the ADR),
`tests/smith-ctx-claude/hooks.json.sh` (the check of `§timeout-seconds`), and
these documents (`adr/2026-12-20-timeouts-in-seconds.md`, `spec.md`,
`intent.md`).

Order of work: write the check, run it and see it name the seven handlers,
measure each script, change the values, run the check again.

Risks: a handler slower than its figure is cancelled. The successor launch of
`enforce-clear.sh` was not measured, so it keeps 600.

Proof: `sh tests/smith-ctx-claude/hooks.json.sh` prints `PASS: hooks.json`, and
before the values change it prints the seven handlers.

The definition of done above applies unchanged.
