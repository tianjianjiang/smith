# Spec: personal-data.mjs core

> The why is in `intent.md`. The code is `smith-guidance/scripts/lib/personal-data.mjs`; the tests are the
> unchanged `tests/smith-ctx-claude/scripts/personal-data-guard.sh` and the pi test of the extension named in
> `intent.md`.

## §verdict

**EARS**: When the module is given the command or call it judges, it shall
return `{ decision: "deny", reason, summary }`, `{ decision: "advise", message }` when some protection is not in force, or `null`.

**GWT**:
- Given a tool input holding the string that `git config user.email` gives
- When `judgePersonalData` runs with the working directory, no configuration file and a source note
- Then it returns `deny` whose reason ends with the source note.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as
before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/personal-data-guard.sh`, unchanged, and a capture of the hook on a fixed list of
  inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-guidance/scripts/lib/personal-data.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR`
  and `CLAUDE_PROJECT_DIR`.

## 2026-12-30: the public signature may be written to a file

The public signature is defined in `docs/smith-guidance/scripts/lib/personal-data.mjs/intent.md#public-signature-v0.1.0-sha256-c3e24d09f16b39fde18500f9c016436dfcc922082b9197dfc837955fb781cdfb`. The file-write tools are `Write` and `Edit` in Claude Code, and `write` and `edit` in pi. The scenario of `§verdict` holds except for a signature that `§public-signature` leaves out. `§claude-unchanged` compared the hook before and after the move to the core only, and the Claude Code test is no longer unchanged.

### §public-signature

**EARS**: When a file-write tool writes text that holds the public signature, the module shall not count the protected strings that are part of the signature, as if a line break stood in its place. A longer protected string that only overlaps the signature counts. A signature directly after a letter or a digit does not count as one.

**GWT**:
- Given a name and a GitHub no-reply address that git has in force, both also listed in `protectedIdentifiers`
- When a file-write tool writes a file that holds the signature, in the authors line of a decision record, in a `Signed-off-by:` line or inside a sentence, and no other protected string
- Then the call is not blocked.

### §all-else-judged

**EARS**: If a call holds a protected string that is not part of a public signature in the text that a file-write tool writes, then the module shall return `deny`.

**GWT**:
- Given a protected name and a protected GitHub no-reply address that git has in force, and a second protected address
- When the signature stands in a shell command, a URL, a subagent prompt, a search, the old text of an edit or the path of the file, or the written text holds the name alone, the address alone, the name with the second address, the signature directly after a letter or directly after a digit, a longer address that contains the address, or a longer protected name that ends in the name
- Then the call is blocked.

### §written-text-named-by-adapter

**EARS**: When a call uses a file-write tool, the adapter shall give the module the key that holds the written text at any depth of the input.

**GWT**:
- Given each file-write tool
- When the adapter calls the module
- Then it passes `content` for `Write` and `write`, `new_string` for `Edit` and `newText` for `edit`, and for any other tool it passes no key.

### §refusal-names-signature

**EARS**: When the module blocks a call, the reason shall say that the public signature is not personal data and where it may stand, with placeholders for the name and address.

**GWT**:
- Given a blocked call
- When the reason is read
- Then it shows the form of the signature and holds no protected string.
