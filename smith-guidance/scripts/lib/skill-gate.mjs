import { readFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import {
  UNWRAP_DEPTH_EXCEEDED,
  gitSubcommandArguments,
} from "../../../smith-git/scripts/lib/git-command-tokenizer.mjs";
import { invocationsOf, scansUnderEitherShellReading } from "../../../smith-git/scripts/lib/shell-scan.mjs";
import { nonFlagTokensAfterGh } from "./gh-command.mjs";

const GATE_TABLE_PATH = resolve(dirname(fileURLToPath(import.meta.url)), "..", "..", "skill-gate.json");
const DEFAULT_PATH_KEYS = ["file_path", "relative_path"];
const UNSCANNED_COMMAND =
  "skill-load-gate: this command is wrapped too deeply to scan, so it cannot be shown " +
  "to hold no governed action (see smith-guidance/skill-gate.json). " +
  "Approve only if it holds none, or run the inner command directly.";

export function readGateTable() {
  try {
    const table = JSON.parse(readFileSync(GATE_TABLE_PATH, "utf-8"));
    return {
      alwaysLoaded: Array.isArray(table.alwaysLoaded) ? table.alwaysLoaded : [],
      rules: Array.isArray(table.rules) ? table.rules : [],
    };
  } catch {
    return null;
  }
}

function matches(pattern, text, flags) {
  try {
    return new RegExp(pattern, flags).test(text);
  } catch {
    return false;
  }
}

function targetFile(toolInput, pathKeys) {
  for (const key of pathKeys) {
    if (typeof toolInput[key] === "string") return toolInput[key];
  }
  return "";
}

function toolRuleApplies(rule, harness, toolName, toolInput) {
  const own = harness && rule.harness && typeof rule.harness === "object" ? rule.harness[harness] : null;
  const tool = own && typeof own.tool === "string" ? own.tool : rule.tool;
  const pathKeys = own && Array.isArray(own.pathKeys) ? own.pathKeys : DEFAULT_PATH_KEYS;
  if (typeof tool !== "string" || !matches(tool, toolName)) return false;
  return typeof rule.path !== "string" || matches(rule.path, targetFile(toolInput, pathKeys), "i");
}

function subcommandOf(invocation) {
  if (invocation[0] === "git") {
    const parsed = gitSubcommandArguments(invocation);
    return parsed ? parsed.subcommand : null;
  }
  if (invocation[0] === "gh") return nonFlagTokensAfterGh(invocation).join(" ");
  return null;
}

function commandRuleApplies(rule, segments) {
  const command = rule.command;
  if (!command || !Array.isArray(command.subcommands)) return false;
  return invocationsOf(command.program, segments).some((invocation) => {
    const subcommand = subcommandOf(invocation);
    if (subcommand === null) return false;
    const governed = command.subcommands.some(
      (candidate) => subcommand === candidate || subcommand.startsWith(`${candidate} `),
    );
    if (!governed) return false;
    return (
      typeof command.argument !== "string" ||
      invocation.some((token) => matches(command.argument, token))
    );
  });
}

function refusal(unmet, loadAdvice) {
  const lines = unmet.map((rule) => `${rule.action} is governed by @${rule.skill}`);
  const skills = [...new Set(unmet.map((rule) => `@${rule.skill}`))].join(", ");
  return `skill-load-gate: ${lines.join("; ")}, not loaded in this session. ${loadAdvice(skills)}`;
}

// Judges one tool call against the table. `harness` names the harness for the
// per-harness fields of the rules; `command` is the shell command when the
// call is a shell call, else null; `loadedSkills()` gives the set of skill
// names (lower case) loaded in the session; `loadAdvice(skills)` says how to
// load them, in the words of the harness. Returns null, { decision: "ask",
// reason } for a command wrapped too deeply to scan, or { decision: "deny",
// reason, summary }.
export async function judgeSkillGate({ table, harness, toolName, toolInput, command, loadedSkills, loadAdvice }) {
  let applicable;
  if (command !== null) {
    const scans = scansUnderEitherShellReading(command);
    if (scans.some((segments) => segments[UNWRAP_DEPTH_EXCEEDED])) {
      return { decision: "ask", reason: UNSCANNED_COMMAND };
    }
    const scanned = scans.flat();
    applicable = table.rules.filter((rule) => commandRuleApplies(rule, scanned));
  } else {
    applicable = table.rules.filter((rule) => toolRuleApplies(rule, harness, toolName, toolInput));
  }
  if (applicable.length === 0) return null;

  const available = await loadedSkills();
  const unmet = applicable.filter(
    (rule) => typeof rule.skill !== "string" || !available.has(rule.skill.toLowerCase()),
  );
  if (unmet.length === 0) return null;
  return {
    decision: "deny",
    reason: refusal(unmet, loadAdvice),
    summary: `${unmet.map((rule) => rule.action).join(", ")}, while its skill is not loaded`,
  };
}
