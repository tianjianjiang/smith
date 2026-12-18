#!/usr/bin/env node
import { readHookInput } from "../../smith-git/scripts/lib/hook-utils.mjs";
import { judgeHeredocs } from "../../smith-git/scripts/lib/incomplete-heredocs.mjs";

function deny(reason) {
  process.stdout.write(
    JSON.stringify({
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        permissionDecision: "deny",
        permissionDecisionReason: reason,
      },
    }) + "\n",
  );
}

function main() {
  const input = readHookInput();
  if (!input || input.tool_name !== "Bash") return;
  const verdict = judgeHeredocs(input.tool_input?.command);
  if (verdict) deny(verdict.reason);
}

try {
  main();
} catch (error) {
  process.stderr.write(`heredoc-guard: the guard itself failed, so this command was NOT checked: ${error?.message ?? error}\n`);
}
