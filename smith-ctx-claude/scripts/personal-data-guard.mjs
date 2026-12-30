#!/usr/bin/env node
import { existsSync, readFileSync, writeSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { judgePersonalData } from "../../smith-guidance/scripts/lib/personal-data.mjs";

const CONFIG_FILE_NAME = "personal-data-guard.json";
const SOURCE_NOTE = "Source: smith-ctx-claude/references/HOOKS.md, personal-data-guard.";
const WRITTEN_TEXT_KEY_BY_TOOL = { Write: "content", Edit: "new_string" };

function block(reason) {
  try {
    writeSync(2, `${reason}\n`);
  } finally {
    process.exit(2);
  }
}

function advise(message) {
  process.stdout.write(
    JSON.stringify({
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        additionalContext: message,
      },
      systemMessage: message,
    }) + "\n",
  );
}

function configPath() {
  return (
    process.env.SMITH_PERSONAL_DATA_GUARD_CONFIG ||
    join(
      process.env.CLAUDE_CONFIG_DIR || join(homedir(), ".claude"),
      CONFIG_FILE_NAME,
    )
  );
}

function hookInput() {
  try {
    return JSON.parse(readFileSync(0, "utf-8"));
  } catch {
    return null;
  }
}

function main() {
  const input = hookInput();
  if (!input || typeof input !== "object" || !("tool_input" in input)) return;

  const sessionDirectory =
    typeof input.cwd === "string" && existsSync(input.cwd)
      ? input.cwd
      : process.cwd();
  const verdict = judgePersonalData({
    toolInput: input.tool_input,
    writtenTextKey: WRITTEN_TEXT_KEY_BY_TOOL[input.tool_name],
    directory: sessionDirectory,
    configPath: configPath(),
    homeDirectory: homedir(),
    sourceNote: SOURCE_NOTE,
  });
  if (!verdict) return;
  if (verdict.decision === "deny") block(verdict.reason);
  advise(verdict.message);
}

try {
  main();
} catch (error) {
  advise(
    "personal-data-guard: the guard itself failed, so this call was NOT " +
      `checked: ${(error && error.message) || error}.`,
  );
}
