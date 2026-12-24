import { existsSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const SKILLS_ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..", "..", "..");

const NAMESPACED_NAME = "[a-z0-9-]+(?::[a-z0-9-]+)?";
const SKILL_NAME = `@${NAMESPACED_NAME}(?![\\w/-])`;
const REASON = "\\s*[(（][^)）\\n]*[)）]";
const CLAIM = new RegExp(
  `\\busing\\s+(${SKILL_NAME}(?:${REASON})?(?:(?:\\s*[,、]\\s*(?:and\\s+)?|\\s+and\\s+)${SKILL_NAME}(?:${REASON})?)*)`,
  "gi",
);
const REASONS = new RegExp(REASON, "g");
const CLAIMED_NAME = new RegExp(`@(${NAMESPACED_NAME})`, "gi");
const NEGATION_BEFORE_A_CLAIM = /(?:\bnot|n't|\bwithout|\bnever|\bno\s+longer)(?:\s+(?!only\b)\w+ly)?\s+$/i;
const SKILL_NAME_ALONE_IN_A_CODE_SPAN = new RegExp(`\`(@${NAMESPACED_NAME})\``, "gi");
const QUOTED_OR_CODE =
  /```[\s\S]*?```|`[^`\n]*`|"[^"\n]*"|“[^”\n]*”|「[^」\n]*」|(?<!\w)'[^'\n]*'(?!\w)|‘[^’\n]*’/g;

export function claimedSkills(message) {
  const claimed = new Set();
  if (typeof message !== "string") return claimed;
  const prose = message.replace(SKILL_NAME_ALONE_IN_A_CODE_SPAN, "$1").replace(QUOTED_OR_CODE, " ");
  for (const claim of prose.matchAll(CLAIM)) {
    if (NEGATION_BEFORE_A_CLAIM.test(prose.slice(0, claim.index))) continue;
    for (const name of claim[1].replace(REASONS, "").matchAll(CLAIMED_NAME)) claimed.add(name[1].toLowerCase());
  }
  return claimed;
}

export function isSkillOfThisRepository(name) {
  return existsSync(resolve(SKILLS_ROOT, name, "SKILL.md"));
}

export function listed(names) {
  return names.map((name) => `@${name}`).join(", ");
}

// Splits the skills a message claims with "using @name" into those of this
// repository that are not in `available` (a Set of lower-case names) and the
// other claimed names that are not in it. Returns null when nothing is unloaded.
// `nameOf` maps a claimed name to the name `available` holds (default: as is).
export function judgeSkillClaims(message, available, nameOf = (name) => name) {
  const claimed = new Set([...claimedSkills(message)].map(nameOf));
  if (claimed.size === 0) return null;
  const unloaded = [...claimed].filter((name) => !available.has(name));
  if (unloaded.length === 0) return null;
  const known = unloaded.filter(isSkillOfThisRepository);
  return { known, others: unloaded.filter((name) => !known.includes(name)), unloaded };
}
