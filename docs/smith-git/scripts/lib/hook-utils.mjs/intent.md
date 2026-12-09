# Intent: hook input of the wrong shape is reported

Status: proposed on 2026-12-06; amended on 2026-12-09 (see "Amendment: a failed read ends the hook with status 1").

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

- A hook never blocks because of its own input problem: a failed read is
  never exit status 2 (see the amendment below for the status it is).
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

## Amendment: a failed read ends the hook with status 1

### Problem

A note on standard error that the hook then follows with exit status 0 is
read by nobody: Claude never sees the standard error of a hook that exits 0
(https://code.claude.com/docs/en/hooks, "Exit code 0", read 2026-12-09). A harness that sends unreadable or wrong-shape input
therefore leaves no trace in the transcript, and the call looks checked.

### Proposed outcome

- `readHookInput` ends the process with exit status 1 after the note, for
  every input it cannot read or that is not a JSON object. Claude Code
  treats status 1 as a non-blocking error: the call proceeds and the
  transcript shows the hook as failed, with the note under it
  (https://code.claude.com/docs/en/hooks, "Exit code output", read
  2026-12-09).
- This holds for every guard that reads its input through
  `readHookInput`, on every hook event it is registered for.
- A guard that wraps another guard's exit status keeps that status for this
  case: `smith-ctx-claude/scripts/attribution-guard.sh` turns every other
  non-zero status into 2 and would turn a malformed input into a block.

### Affected users and systems

The 21 guards that import `readHookInput`: 16 in `smith-ctx-claude/scripts/`,
4 in `smith-git/scripts/hooks/`, 1 in `smith-serena/scripts/`. All of them
returned without a decision on `null`, so none of them relied on `null` for
anything but a silent allow; they now end with status 1 instead of 0.
A person reading the transcript sees "hook failed" where there was nothing.

### Constraints

- Exit status 2 is never used for this case, and no guard gives a decision
  (allow, ask, deny) it did not give before: a failed read still lets the
  call proceed.
- The notes keep their exact text; tests assert it.
- A hook registered with the `onFailure: "block"` option of Claude Code
  would turn status 1 into a block; this repository registers none
  (`git grep onFailure` finds nothing).

### Open questions

None.

### Out of scope

- Removing the `if (!input)` checks that the callers keep: they are
  unreachable for a failed read now and harmless.
- Items already done at `origin/main`: the wrong-shape note and the shared
  reader in `askuserquestion-arity.mjs` (the first part of this document).
