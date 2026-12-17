# Intent: a harness-neutral core for gh-stack-guard

## Problem

The decision whether a shell command hand-rolls a stacked pull request while the native `gh stack` extension is installed lives inside a Claude Code hook script, next to the
code that reads the hook's JSON input and writes its output. Pi has no such
hook, so the same rule cannot be enforced there from the same code.

## Proposed outcome

- `smith-gh-pr/scripts/lib/gh-stack.mjs` makes that decision and says what to do instead; it knows no
  harness.
- The Claude Code hook `smith-ctx-claude/scripts/gh-stack-guard.mjs` becomes an adapter over it, with the same
  decisions and reasons as before.
- A pi extension, `smith-ctx-pi/scripts/gh-stack-guard.mjs`
  (`docs/smith-ctx-pi/scripts/gh-stack-guard.mjs/`), is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-gh-pr/scripts/lib/gh-stack.mjs` (new), `smith-ctx-claude/scripts/gh-stack-guard.mjs` (adapter), `tests/smith-ctx-claude/scripts/gh-stack-guard.sh`
  (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the stacked pull request rules of `smith-gh-pr/SKILL.md`; the decision of this module does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule forbids.

## 2026-12-17: a command behind a wrapper

### Problem

The module takes a command for `git` or `gh` only when that word comes first.
So `timeout 30 git rebase --onto …`, a raw-SHA push or a `gh pr create --base …`
behind `timeout`, `exec` or `nice` is not seen.

### Proposed outcome

A command behind a wrapper that the shared reader looks through is judged like
a bare one, with the same decisions and texts.

### Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-gh-pr/scripts/lib/gh-stack.mjs`, the shared reader in
  `smith-git/scripts/lib/git-command-tokenizer.mjs`, and both adapters.

### Constraints

- No text that the guard shows changes.
- Nothing the guard asks about or advises on today stops being so.

### Open questions

None.

### Out of scope

- A command nested so deeply that the reader gives up: the guard behaves as it did.
