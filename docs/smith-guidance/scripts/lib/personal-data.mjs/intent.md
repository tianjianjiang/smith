# Intent: a harness-neutral core for personal-data-guard

## Problem

The decision whether the input of a tool call carries a string of the user's protected personal data lives inside a Claude Code hook script, next to the
code that reads the hook's JSON input and writes its output. Pi has no such
hook, so the same rule cannot be enforced there from the same code.

## Proposed outcome

- `smith-guidance/scripts/lib/personal-data.mjs` makes that decision and says what to do instead; it knows no
  harness.
- The Claude Code hook `smith-ctx-claude/scripts/personal-data-guard.mjs` becomes an adapter over it, with the same
  decisions and reasons as before.
- A pi extension, `smith-ctx-pi/scripts/personal-data-guard.mjs`
  (`docs/smith-ctx-pi/scripts/personal-data-guard.mjs/`), is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-guidance/scripts/lib/personal-data.mjs` (new), `smith-ctx-claude/scripts/personal-data-guard.mjs` (adapter), `tests/smith-ctx-claude/scripts/personal-data-guard.sh`
  (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the rule that an agent never uses the user's personal data (`smith-subagents/SKILL.md`); the decision of this module does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule forbids.

## 2026-12-30: the public signature may be written to a file

<a name="public-signature-v0.1.0-sha256-c3e24d09f16b39fde18500f9c016436dfcc922082b9197dfc837955fb781cdfb"></a>
### Public signature

The public signature is the user's git name together with the user's GitHub no-reply address, written as `«name» <«address»>`. The name and address are the values of `user.name` and `user.email` that git has in force in the working directory, and the address ends in `@users.noreply.github.com`. It stands in every public commit made with that identity, so it is public information and not personal data. The authors line of a decision record and a `Signed-off-by:` trailer are uses of it.

### Problem

By the conventions for decision records, a record names its authors as git writes them. The guard blocks tool calls that spell out git's name or address, so an agent cannot write the public signature, and many records name no author.

### Proposed outcome

An agent can write the public signature to any file. The guard leaves the signature out of its judgment there and judges everything else as before. The guidance against storing personal data says that the signature is not personal data.

The sections above describe the move to the core. They no longer hold where they say that the decisions stay the same, which change for the public signature only, that the reasons stay the same, which now name the signature, that the test of the Claude Code hook is unchanged, or that a change of what the rule forbids is out of scope.

### Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- The guard in both harnesses, and the texts that describe it.
- The guidance against storing personal data.

### Constraints

- Nothing new to configure, and no way to opt out.
- The guard treats the signature the same way in both harnesses.
- The guard stays a guard against carelessness, not against intent.

### Open questions

None.

### Out of scope

- Who may add a `Signed-off-by:` trailer to a commit message. That is not decided here.
- The instructions that every subagent prompt carries. They stay as they are.
- Filling the empty authors lines of merged records.

### Success criteria

- An agent in Claude Code or pi can write or edit a file so that it holds the public signature.
- A call that holds the public signature anywhere but in the text that a tool for writing or editing files puts into a file is blocked.
- A protected string that is not part of a public signature is judged as before, the name alone and the address alone included.
