# Intent: hook input of the wrong shape is reported

Status: proposed on 2026-12-06.

## Problem

`readHookInput` in `smith-git/scripts/lib/hook-utils.mjs` tells the reader on
standard error when hook input cannot be read or is not valid JSON. Valid
JSON of the wrong shape (`null`, `[]`, `5`, `"text"`) passes without a word:
the function returns it, and each hook then finds no `tool_name` and does
nothing, so a harness that sends the wrong thing looks the same as a hook
that has nothing to say.

`smith-ctx-claude/scripts/askuserquestion-arity.mjs` keeps its own copy of
`readHookInput` that reports nothing at all, not even unreadable input.

## Proposed outcome

- `readHookInput` reports on standard error input that is valid JSON but not
  a JSON object, and returns nothing for it, as it already does for
  unreadable input.
- `askuserquestion-arity.mjs` uses the shared function, so it reports the
  same cases and no second copy exists.

## Affected users and systems

The hooks that import `readHookInput` from
`smith-git/scripts/lib/hook-utils.mjs` (`smith-git/scripts/hooks/`,
`smith-ctx-claude/scripts/`), and `askuserquestion-arity.mjs`. A person
reading a hook's standard error gets a reason where there was none.

## Constraints

- A hook still never blocks because of its own input problem: exit status
  and standard output do not change.
- The existing note for unreadable input keeps its exact text; tests of
  other hooks assert it.

## Open questions

None.

## Out of scope

- Checking the fields inside an object (`tool_name`, `tool_input`): each hook
  owns the shape of the fields it reads.
- Items already done at `origin/main`: none. At `origin/main`
  `readHookInput` returns the parsed value unchanged and
  `askuserquestion-arity.mjs:12-18` still has the silent private copy.
