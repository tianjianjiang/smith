#!/usr/bin/env node
import { readHookInput } from "../../smith-git/scripts/lib/hook-utils.mjs";
import { judgeSkillGate } from "../../smith-guidance/scripts/lib/skill-gate.mjs";
import {
  READING_IS_NOT_LOADING,
  readGateTable,
  skillsAvailableInSession,
} from "./lib/skills-invoked.mjs";

function loadAdvice(skills) {
  return `Load ${skills} with the Skill tool, then run the action again in a later message. ${READING_IS_NOT_LOADING}`;
}

function decide(permissionDecision, permissionDecisionReason) {
  process.stdout.write(
    JSON.stringify({
      hookSpecificOutput: { hookEventName: "PreToolUse", permissionDecision, permissionDecisionReason },
    }) + "\n",
  );
}

async function main() {
  const input = readHookInput();
  if (!input || typeof input.tool_name !== "string") return;
  if (input.agent_id) return;
  if (typeof input.transcript_path !== "string") return;

  const table = readGateTable();
  if (!table) return;

  const toolInput = input.tool_input && typeof input.tool_input === "object" ? input.tool_input : {};
  if (input.tool_name === "Bash" && typeof toolInput.command !== "string") return;
  const verdict = await judgeSkillGate({
    table,
    harness: "claude",
    toolName: input.tool_name,
    toolInput,
    command: input.tool_name === "Bash" ? toolInput.command : null,
    loadedSkills: () => skillsAvailableInSession(input.transcript_path),
    loadAdvice,
  });
  if (verdict) decide(verdict.decision, verdict.reason);
}

main().catch(() => {});
