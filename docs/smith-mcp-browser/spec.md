# Spec: browser MCP skill configuration table and `moz-firefox`

Authoritative text: `smith-mcp-browser/SKILL.md` and
`smith-mcp-browser/references/SOURCES.md`, sections
"CRITICAL: Browser Selection" and "MCP Configuration Locations (Pre-flight
Scope)".

## §table-two-rows

**EARS**: The configuration table of `smith-mcp-browser/SKILL.md` shall have
exactly two numbered rows, the project `.mcp.json` as 1 and
`~/.claude.json#mcpServers` as 2, and shall name no `settings.json#mcpServers`
row.

**GWT**:
- Given `smith-mcp-browser/SKILL.md` after this change
- When a reader counts the numbered rows of the table
- Then there are two, numbered 1 and 2, and `grep -n 'settings.json#mcpServers'`
  prints nothing

## §prose-follows

**EARS**: Every sentence of the skill that counted or numbered the table rows
shall match the two rows.

**GWT**:
- Given the skill after this change
- When a reader looks for "four files" and for "1–4"
- Then neither is present, and the text says "two files" and "1–2"

## §reason-cited

**EARS**: Where the table ends, the skill shall say that Claude Code loads
`mcpServers` from these files only, citing the Claude Code documentation, and
`smith-mcp-browser/references/SOURCES.md` shall hold the documentation's
retrieval date and the measurement with Claude Code 2.1.340 and its date.
The skill file holds no calendar date, as `smith-ctx-claude/scripts/skill-lint.mjs`
requires.

**GWT**:
- Given the skill after this change
- When a reader reads the paragraph after the table and `references/SOURCES.md`
- Then the paragraph cites https://code.claude.com/docs/en/mcp.md and the file
  has "retrieved 2026-12-09" and the measurement with Claude Code 2.1.340

## §moz-firefox-listed

**EARS**: The skill shall list `moz-firefox` among the `PLAYWRIGHT_MCP_BROWSER`
values and shall say it drives the installed Firefox over WebDriver BiDi,
unlike `firefox`, which drives Playwright's patched build.

**GWT**:
- Given the skill after this change
- When a reader reads the Playwright MCP bullet of "CRITICAL: Browser Selection"
- Then the value list ends with `moz-firefox` and a sub-bullet states what it
  drives

## §moz-firefox-sourced

**EARS**: The skill shall say that `moz-firefox` is not in the Playwright MCP
documentation, and shall cite by permanent link `config.ts` of
`packages/playwright-core/src/tools/mcp` at commit
`01d957d00167a1b8c6f43c90299e804747facca1` of microsoft/playwright, lines
316-319 and 605-606, and the checked version `@playwright/mcp` 0.0.86.
`references/SOURCES.md` shall hold the check dates, the README and playwright.dev
check, the open issue 37277 and the run that verified it; the skill file holds
no calendar date and no issue reference.

**GWT**:
- Given the skill after this change
- When a reader follows the two links
- Then the skill's link carries the full commit hash, its text gives lines
  316-319 and 605-606, and `references/SOURCES.md` has the dates and
  https://github.com/microsoft/playwright/issues/37277

These are wording requirements of a document; `plan.md` Proof lists the
commands that check them. No script behaviour changes, so no test carries them.
