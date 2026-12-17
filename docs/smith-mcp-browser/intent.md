# Intent: the browser MCP skill lists only places Claude Code reads

## Problem

`smith-mcp-browser/SKILL.md` tells a reader to look for a browser selection
in four files, two of which are `~/.claude/settings.json#mcpServers` and a
project `.claude/settings.json#mcpServers`. Those two rows were never
verified. Claude Code documents local and user scope in `~/.claude.json` and
project scope in `.mcp.json` ("MCP installation scopes",
https://code.claude.com/docs/en/mcp.md, retrieved 2026-12-09). Measured with
Claude Code 2.1.340 on 2026-12-09, with `claude -p ... --setting-sources
project --model haiku` in a fresh folder: an `mcpServers` block in a project
`.claude/settings.json` was not loaded (init message `mcp_servers` was `[]`),
and the same block in `.mcp.json` was (listed with source `project`). The
two rows send a reader to files that cannot hold a registration.

The skill also lists the values of `PLAYWRIGHT_MCP_BROWSER` without
`moz-firefox`. Playwright MCP 0.0.86 accepts it and drives the installed
Firefox over WebDriver BiDi. It is not in the Playwright MCP documentation
(README `--browser` lists `chrome`, `firefox`, `webkit`, `msedge`; the
playwright.dev pages Browsers, Release notes and BrowserType do not mention
it; checked 2026-12-09). It was run on 2026-12-09: a stdio MCP client started
`@playwright/mcp` 0.0.86 with `--browser moz-firefox --headless --isolated`,
`browser_navigate` to a data URL returned its title, and `/Applications/Firefox.app`
162.0 ran headless. The project treats the Firefox BiDi path as non-public
(open issue https://github.com/microsoft/playwright/issues/37277).

## Proposed outcome

- The configuration table of `smith-mcp-browser/SKILL.md` has two rows, the
  project `.mcp.json` and `~/.claude.json#mcpServers`, renumbered, and the
  text that named the removed rows follows.
- The skill gives the Claude Code documentation and the measurement as the
  reason `settings.json` is no place for a registration.
- The skill lists `moz-firefox` among the `PLAYWRIGHT_MCP_BROWSER` values,
  says what it drives, says it is undocumented, and cites the source and the
  open issue.

## Affected users and systems

- Readers of `smith-mcp-browser/SKILL.md`, in the pre-flight check of which
  browser a server will launch.
- No script, test or setting changes.

## Constraints

- Every external claim carries its retrieval or check date.
- The `settings.json` `env` block stays: it is a documented place for
  `PLAYWRIGHT_MCP_BROWSER`, unlike `mcpServers`.

## Open questions

None.

## Out of scope

- Verifying that each browser profile of the owner launches the browser it
  selects, by launching it once and reading the process list and the install
  hook log. Nothing remains to build: on 2026-12-09 all five profiles set
  `PLAYWRIGHT_MCP_BROWSER`, three to `moz-firefox` and two to `msedge`, and
  none has the Firefox install hook any more, so there is no hook log to
  check. No profile file is read or changed here.
- Any claim that Playwright MCP supports `moz-firefox` beyond what the source
  and the run above show.

## 2026-12-17: browser hand-off pre-checks and during-hand-off discipline

### Problem

The "Interactive Login: Hand Off, Don't Guess" section tells the agent to
hand the keyboard to the user and to verify after the user's "done", but
says nothing about confirming the driven window before handing off or
about not calling browser tools while the user has the keyboard. In an
incident the MCP server had no live connection when the user solved the
challenge, and the solved state was lost.

### Proposed outcome

- A bullet "Confirm the connection before handing off" in the
  "Interactive Login" section.
- A bullet "No browser tool calls during a hand-off" in the same section.
- A retry clause extending "Verify, don't assume".
- An updated "On a login wall" checklist line.

### Affected users and systems

- Every session that uses browser MCP tools.

### Constraints

- The text names no harness, tool or product command beyond those the
  section already names.

### Open questions

None.

### Out of scope

- Delegation-specific rules: those belong in `smith-subagents`.
- Harness-specific worker channels: those belong in `smith-ctx-claude` and
  `smith-ctx-orca`.
