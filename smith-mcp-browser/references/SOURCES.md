# smith-mcp-browser — sources

Evidence behind rules in `smith-mcp-browser/SKILL.md`.

## Claude Code reads `mcpServers` from `~/.claude.json` and `.mcp.json` only

- Documentation, retrieved 2026-12-09: https://code.claude.com/docs/en/mcp.md,
  section "MCP installation scopes": local and user scope in `~/.claude.json`,
  project scope in `.mcp.json`.
- Measured on 2026-12-09 with Claude Code 2.1.340, in a fresh `git init` folder
  from `mktemp -d`, one call each of
  `claude -p "say ok" --setting-sources project --model haiku --output-format stream-json --verbose`
  with the block
  `{"mcpServers":{"probe":{"type":"stdio","command":"echo","args":["x"]}}}`:
  - in `.claude/settings.json`: the init message has `mcp_servers: []`.
  - moved to `.mcp.json`: the init message lists `probe` with source
    `project` (status `failed`, since `echo` is no MCP server).

## `moz-firefox` for `PLAYWRIGHT_MCP_BROWSER`

- Not documented, checked 2026-12-09: the Playwright MCP README `--browser`
  lists `chrome`, `firefox`, `webkit`, `msedge`; the playwright.dev pages
  Browsers, Release notes and BrowserType do not mention `moz-firefox`.
- Source, `@playwright/mcp` 0.0.86, `packages/playwright-core/src/tools/mcp/config.ts`
  of microsoft/playwright at
  https://github.com/microsoft/playwright/blob/01d957d00167a1b8c6f43c90299e804747facca1/packages/playwright-core/src/tools/mcp/config.ts
  lines 316-319 (the mapping) and 605-606 ("Firefox supports the
  `moz-firefox*` channels via WebDriver BiDi").
- Still non-public in the project: https://github.com/microsoft/playwright/issues/37277
  (open, checked 2026-12-09).
- Run on 2026-12-09: a stdio MCP client ran `@playwright/mcp` 0.0.86 with
  `--browser moz-firefox --headless --isolated`; `browser_navigate` to a data
  URL returned its title; `/Applications/Firefox.app` 162.0 ran headless.
