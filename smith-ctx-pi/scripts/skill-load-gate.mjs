import { judgeSkillGate, readGateTable } from "../../smith-guidance/scripts/lib/skill-gate.mjs";
import { bashCommand, guardExtension } from "./lib/guard.mjs";
import { skillFilesOf, skillsLoadedInBranch } from "./lib/skills-loaded.mjs";

function loadAdvice(skills) {
  return `Read the whole SKILL.md of ${skills} with the read tool, then run the action again in a later message.`;
}

function judge(event, ctx, pi) {
  const table = readGateTable();
  if (!table) return null;
  const command = bashCommand(event);
  if (event.toolName === "bash" && command === null) return null;
  const loadedSkills = () => {
    const files = skillFilesOf(pi.getCommands(), ctx.cwd);
    return skillsLoadedInBranch(ctx.sessionManager.getBranch(), files, ctx.cwd);
  };
  return judgeSkillGate({
    table: { ...table, alwaysLoaded: [] },
    harness: "pi",
    toolName: event.toolName,
    toolInput: event.input && typeof event.input === "object" ? event.input : {},
    command,
    loadedSkills,
    loadAdvice,
  });
}

export default guardExtension({ name: "skill-load-gate", judge });
