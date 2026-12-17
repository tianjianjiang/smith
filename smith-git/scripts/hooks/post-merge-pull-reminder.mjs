#!/usr/bin/env node
import { readHookInput } from "../lib/hook-utils.mjs";
import { judgePostMerge } from "../lib/post-merge.mjs";

const CLAUDE_CODE_SENTENCE =
  "Inside a worktree session, call ExitWorktree first — Claude Code's isolation guard blocks " +
  "`git -C «primary-checkout»`, and `git fetch origin «default-branch»:" +
  "«default-branch»` is refused because the branch is checked out there.";

function main() {
  const input = readHookInput();
  if (!input || typeof input !== "object") return;
  if (input.tool_name !== "Bash") return;

  const verdict = judgePostMerge(input.tool_input && input.tool_input.command, CLAUDE_CODE_SENTENCE);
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
