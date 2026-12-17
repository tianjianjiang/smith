import { realpathSync } from "node:fs";
import { homedir } from "node:os";
import { isAbsolute, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const UNICODE_SPACES = /[\u00A0\u2000-\u200A\u202F\u205F\u3000]/g;
const SKILL_COMMAND_OPENING = /^<skill name="([^"]+)" location="[^"]+">/;

function canonical(path) {
  try {
    return realpathSync(path);
  } catch {
    return path;
  }
}

function fileUrlPath(path) {
  if (!path.startsWith("file://")) return path;
  try {
    return fileURLToPath(path);
  } catch {
    return null;
  }
}

function resolvedPath(path, cwd) {
  const spaced = path.replace(UNICODE_SPACES, " ");
  const unprefixed = spaced.startsWith("@") ? spaced.slice(1) : spaced;
  const homed = unprefixed.startsWith("~/") ? resolve(homedir(), unprefixed.slice(2)) : unprefixed;
  const expanded = fileUrlPath(homed);
  if (expanded === null) return null;
  return canonical(isAbsolute(expanded) ? expanded : resolve(cwd, expanded));
}

function registeredPath(path, cwd) {
  return canonical(isAbsolute(path) ? path : resolve(cwd, path));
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
    files.set(registeredPath(command.sourceInfo.path, cwd), String(command.name).replace(/^skill:/, "").toLowerCase());
  }
  return files;
}

// The skills a session has loaded, from the entries of its current branch: a
// full read (no offset, no limit) of a skill file whose result is not an
// error and was not cut short (pi puts `details.truncation` on a result it
// truncated), or a /skill:name command that pi expanded into the user message.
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
        if (typeof path !== "string" || (offset ?? undefined) !== undefined || (limit ?? undefined) !== undefined) continue;
        const file = resolvedPath(path, cwd);
        const skill = file ? skillFiles.get(file) : undefined;
        if (skill) pendingReads.set(block.id, skill);
      }
    } else if (message.role === "toolResult") {
      const skill = pendingReads.get(message.toolCallId);
      if (skill && message.isError !== true && !message.details?.truncation) loaded.add(skill);
    } else if (message.role === "user") {
      const opening = SKILL_COMMAND_OPENING.exec(textOf(message.content));
      if (opening) loaded.add(opening[1].toLowerCase());
    }
  }
  return loaded;
}
