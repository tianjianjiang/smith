import { judgeSkillClaims } from "../../smith-skills/scripts/lib/skill-claims.mjs";
import { skillFilesOf, skillsLoadedInBranch } from "./lib/skills-loaded.mjs";
import { lastAssistantText } from "./lib/branch-text.mjs";

const listed = (names) => names.map((name) => `@${name}`).join(", ");

function refusal(unloaded) {
  const several = unloaded.length > 1;
  return (
    `skill-claim-lint: the last message says "using ${listed(unloaded)}" but ` +
    `${several ? "those skills were" : "that skill was"} not loaded in this session. ` +
    `Read the whole SKILL.md of ${listed(unloaded)} with the read tool and act on what ` +
    `${several ? "they direct" : "it directs"}, or take the claim back.`
  );
}

function advisory(unloaded) {
  return (
    `skill-claim-lint: the last message says "using ${listed(unloaded)}", which no read or skill ` +
    `command in this session loaded. If that names a skill, read its SKILL.md.`
  );
}

export default function skillClaimLint(pi) {
  let continuedInThisRun = false;
  pi.on("agent_before_settle", (event, ctx) => {
    try {
      if (continuedInThisRun) return undefined;
      const branch = ctx.sessionManager.getBranch();
      const message = lastAssistantText(branch);
      const loaded = skillsLoadedInBranch(branch, skillFilesOf(pi.getCommands(), ctx.cwd), ctx.cwd);
      const claims = judgeSkillClaims(message, loaded);
      if (!claims) return undefined;
      if (claims.known.length === 0) {
        if (ctx.hasUI) ctx.ui.notify(advisory(claims.unloaded), "warning");
        return undefined;
      }
      continuedInThisRun = true;
      return {
        entries: [
          ...event.entries,
          { type: "custom_message", customType: "skill-claim-lint", content: refusal(claims.known), display: true },
        ],
        continue: true,
      };
    } catch (error) {
      if (ctx.hasUI) ctx.ui.notify(`skill-claim-lint: the advisory failed: ${String(error?.message ?? error).split("\n")[0]}`, "warning");
      return undefined;
    }
  });
  pi.on("agent_settled", () => {
    continuedInThisRun = false;
  });
}
