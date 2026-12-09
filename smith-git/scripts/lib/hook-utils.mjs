import { readFileSync, writeSync } from "node:fs";
import { execFileSync } from "node:child_process";

function noteOnStandardError(message) {
  try {
    writeSync(2, `${message}\n`);
  } catch {
    return;
  }
}

// Ends the process with status 1 for input it cannot use: Claude Code reads
// that as a non-blocking error, so the call proceeds and the transcript shows
// the hook as failed with the note under it. Status 0 would hide the note and
// status 2 would block the call.
export function readHookInput() {
  let text = "";
  try {
    text = readFileSync(0, "utf-8");
    const input = JSON.parse(text);
    if (input !== null && typeof input === "object" && !Array.isArray(input)) return input;
    noteOnStandardError(`hook input unreadable: not a JSON object after reading ${text.length} characters`);
  } catch (error) {
    noteOnStandardError(`hook input unreadable: ${error.code ?? error.name} after reading ${text.length} characters`);
  }
  process.exit(1);
}

export function blockWithError(message) {
  writeSync(2, `${message}\n`);
  process.exit(2);
}

export function git(dir, args, options = {}) {
  const { failOpen = false, env } = options;
  try {
    return execFileSync("git", ["-C", dir, ...args], {
      stdio: ["ignore", "pipe", "ignore"],
      encoding: "utf-8",
      env,
    }).trim();
  } catch (err) {
    if (failOpen) return null;
    throw err;
  }
}
