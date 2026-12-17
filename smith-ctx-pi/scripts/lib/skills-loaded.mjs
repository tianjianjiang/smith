import { realpathSync } from "node:fs";
import { homedir } from "node:os";
import { isAbsolute, resolve } from "node:path";

const SKILL_COMMAND_OPENING = /^<skill name="([^"]+)" location="[^"]+">/;

function canonical(path) {
  try {
    return realpathSync(path);
  } catch {
    return path;
  }
}

function resolvedPath(path, cwd) {
  const expanded = path.startsWith("~/") ? resolve(homedir(), path.slice(2)) : path;
  return canonical(isAbsolute(expanded) ? expanded : resolve(cwd, expanded));
}

function textOf(content) {
  if (typeof content === "string") return content;
  if (!Array.isArray(content)) return "";
  return content.filter((block) => block?.type === "text" && typeof block.text === "string").map((block) => block.text).join("\n");
}

// The skill files of the session: file -> lower-case skill name, from the
// commands pi lists (`pi.getCommands()`), whose `skill` entries carry the path
// of the SKILL.md in `sourceInfo.path`.
export function skillFilesOf(commands, cwd) {
  const files = new Map();
  for (const command of commands) {
    if (command?.source !== "skill" || typeof command.sourceInfo?.path !== "string") continue;
    files.set(resolvedPath(command.sourceInfo.path, cwd), String(command.name).replace(/^skill:/, "").toLowerCase());
  }
  return files;
}

// The skills a session has loaded, from the entries of its current branch: a
// full read (no offset, no limit) of a skill file whose result is not an
// error, or a /skill:name command that pi expanded into the user message.
export function skillsLoadedInBranch(branch, skillFiles, cwd) {
  const loaded = new Set();
  const pendingReads = new Map();
  for (const entry of branch) {
    const message = entry?.type === "message" ? entry.message : null;
    if (!message) continue;
    if (message.role === "assistant" && Array.isArray(message.content)) {
      for (const block of message.content) {
        if (block?.type !== "toolCall" || block.name !== "read") continue;
        const { path, offset, limit } = block.arguments ?? {};
        if (typeof path !== "string" || offset !== undefined || limit !== undefined) continue;
        const skill = skillFiles.get(resolvedPath(path, cwd));
        if (skill) pendingReads.set(block.id, skill);
      }
    } else if (message.role === "toolResult") {
      const skill = pendingReads.get(message.toolCallId);
      if (skill && message.isError !== true) loaded.add(skill);
    } else if (message.role === "user") {
      const opening = SKILL_COMMAND_OPENING.exec(textOf(message.content));
      if (opening) loaded.add(opening[1].toLowerCase());
    }
  }
  return loaded;
}
