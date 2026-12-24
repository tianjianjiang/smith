import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "..");
const INDEX = "AGENTS.md";
const ALWAYS_LOADED_LINE = /^\*\*Always loaded:\*\*.*$/m;
const SKILL_FILE = /smith-[a-z-]+\/SKILL\.md/g;

function read(file) {
  return readFileSync(join(ROOT, file), "utf8");
}

export function alwaysLoadedFiles() {
  const skills = read(INDEX).match(ALWAYS_LOADED_LINE)?.[0].match(SKILL_FILE);
  if (!skills) throw new Error(`${INDEX} has no "Always loaded" line that names a skill`);
  return [INDEX, ...skills];
}

export function alwaysLoadedText(file) {
  if (!alwaysLoadedFiles().includes(file)) throw new Error(`${file} is not an always-loaded file of smith`);
  return `Always-loaded instructions of smith, ${join(ROOT, file)}:\n\n${read(file)}`;
}
