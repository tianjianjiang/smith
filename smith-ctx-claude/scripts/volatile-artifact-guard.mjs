#!/usr/bin/env node
import { createReadStream } from "node:fs";
import { createInterface } from "node:readline";
import { readHookInput } from "../../smith-git/scripts/lib/hook-utils.mjs";
import {
  collectVolatileWrite,
  volatileMessage,
  volatilePrefixes,
} from "../../smith-removal/scripts/lib/volatile-paths.mjs";

const LABELS = "/tmp, ~/Downloads, $CLAUDE_JOB_DIR/tmp";
const CLOSING = ", or run /smith-checkpoint, before you stop.";

function claudePrefixes() {
  const jobDir = process.env.CLAUDE_JOB_DIR;
  if (!jobDir) return volatilePrefixes();
  const root = jobDir.replace(/\/+$/, "");
  return volatilePrefixes({
    extra: [`${root}/tmp/`],
    extraShell: ["$CLAUDE_JOB_DIR/tmp/", "${CLAUDE_JOB_DIR}/tmp/"],
  });
}

function collectVolatileWrites(line, prefixes, found) {
  let event;
  try {
    event = JSON.parse(line);
  } catch {
    return;
  }
  const content = event && event.message && event.message.content;
  if (!Array.isArray(content)) return;
  for (const block of content) {
    if (!block || block.type !== "tool_use" || !block.input) continue;
    if (block.name === "Write" || block.name === "NotebookEdit") {
      collectVolatileWrite({ file: block.input.file_path || block.input.notebook_path }, prefixes, found);
    } else if (block.name === "Bash") {
      collectVolatileWrite({ command: block.input.command }, prefixes, found);
    }
  }
}

function advisoryOutput(found) {
  return JSON.stringify({ systemMessage: volatileMessage(found, LABELS, CLOSING) }) + "\n";
}

async function main() {
  const input = readHookInput();
  if (!input) return;
  const transcriptPath = input.transcript_path;
  if (typeof transcriptPath !== "string") return;

  const prefixes = claudePrefixes();
  const found = new Set();

  try {
    const lines = createInterface({
      input: createReadStream(transcriptPath, { encoding: "utf-8" }),
      crlfDelay: Infinity,
    });
    for await (const line of lines) {
      if (line.trim()) {
        collectVolatileWrites(line, prefixes, found);
      }
    }
  } catch {
    return;
  }

  if (found.size > 0) process.stdout.write(advisoryOutput(found));
}

main().catch(() => {});
