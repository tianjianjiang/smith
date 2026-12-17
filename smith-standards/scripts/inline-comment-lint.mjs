#!/usr/bin/env node
import { readFileSync } from "node:fs";
import { extname } from "node:path";
import { judgeInlineComments } from "../../smith-standards/scripts/lib/inline-comments.mjs";

const CONTENT_FIELD_BY_TOOL = {
  Write: "content",
  Edit: "new_string",
  NotebookEdit: "new_source",
};

function addedContent(input) {
  const field = CONTENT_FIELD_BY_TOOL[input.tool_name];
  return field ? input.tool_input?.[field] : undefined;
}

function targetExtension(input) {
  if (input.tool_name === "NotebookEdit") return ".py";
  const path = input.tool_input?.file_path;
  return typeof path === "string" ? extname(path).toLowerCase() : "";
}

function main() {
  let input;
  try {
    input = JSON.parse(readFileSync(0, "utf-8"));
  } catch {
    return;
  }
  if (!input || typeof input !== "object") return;

  const verdict = judgeInlineComments(targetExtension(input), addedContent(input));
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
