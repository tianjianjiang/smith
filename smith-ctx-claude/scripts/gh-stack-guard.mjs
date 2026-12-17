#!/usr/bin/env node
import { readHookInput } from "../../smith-git/scripts/lib/hook-utils.mjs";
import { judgeStackCommand } from "../../smith-gh-pr/scripts/lib/gh-stack.mjs";

function main() {
  const input = readHookInput();
  if (!input || typeof input !== "object") return;
  if (input.tool_name !== "Bash") return;

  const command = input.tool_input && input.tool_input.command;
  if (typeof command !== "string") return;

  const verdict = judgeStackCommand(command, input.cwd || process.cwd());
  if (!verdict) return;

  if (verdict.decision === "ask") {
    process.stdout.write(
      JSON.stringify({
        hookSpecificOutput: {
          hookEventName: "PreToolUse",
          permissionDecision: "ask",
          permissionDecisionReason: verdict.reason,
        },
      }) + "\n",
    );
    return;
  }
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
