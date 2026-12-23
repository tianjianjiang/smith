import { readFileSync } from "node:fs";
import { commandNamesOfFolder } from "./skill-name.mjs";

const SHIP_OR_REVIEW_SKILLS = ["smith-ship", "smith-review"];

function isHumanTurn(event) {
  return Boolean(event.origin) && event.origin.kind === "human";
}

function userText(content) {
  if (typeof content === "string") return content.trim();
  if (!Array.isArray(content)) return "";
  return content
    .filter((block) => block && block.type === "text")
    .map((block) => (typeof block.text === "string" ? block.text : ""))
    .join("\n")
    .trim();
}

function invokesSkillCommand(text, skill) {
  return commandNamesOfFolder(skill).some(
    (name) => text.includes(`<command-name>/${name}</command-name>`) || typesCommand(text, name),
  );
}

// The whole name was typed: the text starts with it and the name ends the text
// or is followed by white space.
function typesCommand(text, name) {
  const typed = `/${name}`;
  return text.startsWith(typed) && (text.length === typed.length || /\s/.test(text.charAt(typed.length)));
}

function startsShipOrReview(event) {
  if (event.isSidechain === true) return false;
  if (event.type !== "user" || !isHumanTurn(event)) return false;
  const text = userText(event.message && event.message.content);
  return SHIP_OR_REVIEW_SKILLS.some((skill) => invokesSkillCommand(text, skill));
}

export function invokedShipOrReview(transcriptPath) {
  if (typeof transcriptPath !== "string") return false;
  let lines;
  try {
    lines = readFileSync(transcriptPath, "utf-8").split("\n");
  } catch {
    return false;
  }
  return lines.some((line) => {
    try {
      return startsShipOrReview(JSON.parse(line));
    } catch {
      return false;
    }
  });
}
