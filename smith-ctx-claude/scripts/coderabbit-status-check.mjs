#!/usr/bin/env node
import { readFileSync } from "node:fs";
import { judgeCoderabbitStatus } from "../../smith-gh-pr/scripts/lib/coderabbit-status.mjs";

function main() {
  let input;
  try {
    input = JSON.parse(readFileSync(0, "utf-8"));
  } catch {
    return;
  }
  if (!input || typeof input !== "object") return;
  if (input.tool_name !== "Bash") return;

  const verdict = judgeCoderabbitStatus(input.tool_input && input.tool_input.command);
  if (!verdict) return;

  process.stdout.write(
    JSON.stringify({
      hookSpecificOutput: {
        hookEventName: "PostToolUse",
        additionalContext: verdict.message,
      },
      systemMessage: verdict.message,
    }) + "\n",
  );
}

main();
