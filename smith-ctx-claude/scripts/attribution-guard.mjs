#!/usr/bin/env node
import { blockWithError, readHookInput } from "../../smith-git/scripts/lib/hook-utils.mjs";
import { expectedAttributionWithEnv } from "../../smith-style/scripts/lib/attribution.mjs";
import { judgeAttributionCommand, judgeAttributionTool } from "../../smith-style/scripts/lib/attribution-check.mjs";

const CLAUDE_MODEL_SOURCE = "smith-ctx-claude/scripts/attribution-model-source.sh";

function main() {
  const input = readHookInput();
  if (!input) return;
  const expectedFor = () => expectedAttributionWithEnv({}, CLAUDE_MODEL_SOURCE, input.session_id);
  const command = input.tool_input && input.tool_input.command;
  const verdict =
    input.tool_name === "Bash" || (input.tool_name === undefined && typeof command === "string")
      ? judgeAttributionCommand(command, expectedFor)
      : judgeAttributionTool(input.tool_name, input.tool_input, expectedFor);
  if (verdict) blockWithError(verdict.reason);
}

main();
