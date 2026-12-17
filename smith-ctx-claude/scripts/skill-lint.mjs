#!/usr/bin/env node
import { existsSync } from "node:fs";
import { basename, dirname, isAbsolute, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { readHookInput } from "../../smith-git/scripts/lib/hook-utils.mjs";
import {
  SERENA_TOOL_PREFIX,
  SERENA_WRITE_TOOLS,
  findSerenaProjectRoot,
} from "../../smith-git/scripts/lib/serena-root.mjs";
import {
  SKILL_FILE_NAME,
  SKILL_LINT_REASON,
  lintSkillFile,
  skillFilesUnder,
} from "../../smith-skills/scripts/lib/skill-lint.mjs";

const REPOSITORY_ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..", "..");
const NATIVE_WRITE_TOOLS = new Set(["Edit", "Write"]);
const SERENA_MULTIPLE_FILE_TOOL = "replace_in_files";

function serenaWrittenSkillFiles(tool, toolInput, sessionDirectory) {
  if (!SERENA_WRITE_TOOLS.has(tool)) return [];
  const root = findSerenaProjectRoot(process.env.CLAUDE_PROJECT_DIR) || sessionDirectory;
  const target = typeof toolInput.relative_path === "string" ? toolInput.relative_path : "";
  const path = resolve(root, target);
  if (basename(path) === SKILL_FILE_NAME) return existsSync(path) ? [path] : [];
  return tool === SERENA_MULTIPLE_FILE_TOOL ? skillFilesUnder(path) : [];
}

function nativeWrittenSkillFiles(toolInput, sessionDirectory) {
  const target = toolInput.file_path;
  if (typeof target !== "string" || basename(target) !== SKILL_FILE_NAME) return [];
  const path = isAbsolute(target) ? target : resolve(sessionDirectory, target);
  return existsSync(path) ? [path] : [];
}

function writtenSkillFiles(input) {
  const toolName = typeof input.tool_name === "string" ? input.tool_name : "";
  const toolInput = input.tool_input || {};
  const sessionDirectory = input.cwd || process.cwd();
  if (SERENA_TOOL_PREFIX.test(toolName)) {
    const tool = toolName.replace(SERENA_TOOL_PREFIX, "");
    return serenaWrittenSkillFiles(tool, toolInput, sessionDirectory);
  }
  return NATIVE_WRITE_TOOLS.has(toolName)
    ? nativeWrittenSkillFiles(toolInput, sessionDirectory)
    : [];
}

function hookFindings(input) {
  try {
    return writtenSkillFiles(input).flatMap(lintSkillFile);
  } catch (error) {
    return [`the written skill files could not be checked: ${error.code || "unexpected error"}`];
  }
}

function runAsHook() {
  const input = readHookInput();
  if (!input || typeof input !== "object") return;
  const findings = hookFindings(input);
  if (findings.length === 0) return;
  const reason = SKILL_LINT_REASON + "\n" + findings.join("\n");
  process.stdout.write(JSON.stringify({ decision: "block", reason }) + "\n");
}

function runAsCommand(commandArguments) {
  const explicitRoot = commandArguments.includes("--root");
  if (explicitRoot && (commandArguments[0] !== "--root" || commandArguments.length !== 2)) {
    process.stderr.write("skill-lint: --root takes one directory and no file\n");
    process.exitCode = 1;
    return;
  }
  const root = explicitRoot ? commandArguments[1] : REPOSITORY_ROOT;
  const paths = explicitRoot ? [] : commandArguments;
  const files = paths.length > 0 ? paths : skillFilesUnder(root);
  if (files.length === 0) {
    process.stderr.write("skill-lint: found no SKILL.md to check\n");
    process.exitCode = 1;
    return;
  }
  const findings = files.flatMap(lintSkillFile);
  const summary = `skill-lint: checked ${files.length} files, ${findings.length} findings`;
  process.stdout.write([...findings, summary].join("\n") + "\n");
  if (findings.length > 0) process.exitCode = 1;
}

const commandArguments = process.argv.slice(2);
if (commandArguments[0] === "--hook") runAsHook();
else runAsCommand(commandArguments);
