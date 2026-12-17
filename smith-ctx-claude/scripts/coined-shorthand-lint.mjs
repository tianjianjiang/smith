#!/usr/bin/env node
import { readFileSync } from "node:fs";
import { judgeCoinedShorthand } from "../../smith-standards/scripts/lib/coined-shorthand.mjs";

function addedContent(input) {
  const toolInput = input.tool_input || {};
  if (input.tool_name === "Write") return toolInput.content;
  if (input.tool_name === "Edit") return toolInput.new_string;
  if (input.tool_name === "NotebookEdit") return toolInput.new_source;
  return undefined;
}

function main() {
  let input;
  try {
    input = JSON.parse(readFileSync(0, "utf-8"));
  } catch {
    return;
  }
  if (!input || typeof input !== "object") return;

  const verdict = judgeCoinedShorthand(addedContent(input));
  if (!verdict) return;

  process.stdout.write(
    JSON.stringify({
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        additionalContext: verdict.message,
      },
      systemMessage: verdict.message,
    }) + "\n",
  );
}

main();
