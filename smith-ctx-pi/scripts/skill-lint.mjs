import { existsSync } from "node:fs";
import { basename, isAbsolute, resolve } from "node:path";
import {
  SKILL_FILE_NAME,
  SKILL_LINT_REASON,
  lintSkillFile,
} from "../../smith-skills/scripts/lib/skill-lint.mjs";
import { advisoryExtension } from "./lib/advisory.mjs";

function judge(event, ctx) {
  if (event.isError === true) return null;
  if (event.toolName !== "write" && event.toolName !== "edit") return null;
  const target = event.input?.path;
  if (typeof target !== "string" || basename(target) !== SKILL_FILE_NAME) return null;
  const path = isAbsolute(target) ? target : resolve(ctx.cwd, target);
  if (!existsSync(path)) return null;
  const findings = lintSkillFile(path);
  return findings.length === 0 ? null : SKILL_LINT_REASON + "\n" + findings.join("\n");
}

export default advisoryExtension({ name: "skill-lint", judge });
