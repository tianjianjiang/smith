#!/usr/bin/env node
import { readHookInput } from "../../smith-git/scripts/lib/hook-utils.mjs";
import { approvedCalls, recordApproval } from "../../smith-guidance/scripts/lib/write-approval.mjs";

function main() {
  const input = readHookInput();
  if (!input || input.tool_name !== "AskUserQuestion") return;
  for (const call of approvedCalls(input.tool_input, input.tool_response)) {
    recordApproval(input.session_id, call);
  }
}

try {
  main();
} catch {
  // A failed record leaves the call without an approval, so the write stays denied.
}
