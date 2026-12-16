#!/usr/bin/env node
import { readFileSync, writeSync } from "node:fs";
import { judgeBranchRename } from "../../smith-git/scripts/lib/branch-rename.mjs";

function emitBlock(reason) {
  writeSync(2, reason + "\n");
  process.exit(2);
}

function emitAsk(reason) {
  process.stdout.write(
    JSON.stringify({
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        permissionDecision: "ask",
        permissionDecisionReason: reason,
      },
    }) + "\n",
  );
}

function main() {
  let input;
  try {
    input = JSON.parse(readFileSync(0, "utf-8"));
  } catch {
    return;
  }
  if (!input || typeof input !== "object") return;
  if (input.tool_name !== "Bash") return;
  const command = input.tool_input && input.tool_input.command;
  if (typeof command !== "string") return;

  const verdict = judgeBranchRename(command, input.cwd || process.cwd());
  if (!verdict) return;
  if (verdict.decision === "deny") emitBlock(verdict.reason);
  emitAsk(verdict.reason);
}

main();
