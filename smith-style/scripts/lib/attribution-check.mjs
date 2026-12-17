import { lstatSync, readFileSync } from "node:fs";
import { isAbsolute } from "node:path";
import { commandSegments } from "../../../smith-git/scripts/lib/git-command-tokenizer.mjs";
import { commandReadings, invocationsOf } from "../../../smith-git/scripts/lib/shell-scan.mjs";
import { ghApiPrTextAction, withAttachedFlagsSplit } from "../../../smith-guidance/scripts/lib/gh-command.mjs";
import { commandExpands } from "../../../smith-guidance/scripts/lib/write-payload.mjs";
import { attributionProblems, rejectionText } from "./attribution.mjs";
import { classifyCommand, classifyTool } from "./attribution-signatures.mjs";

const PROGRAMS = ["git", "gh"];
const SHELL_EXPANSION = /[$`]/;
const MENTIONS_A_PROGRAM = /\b(git|gh)\b/;

function deny(reason) {
  return { decision: "deny", reason, summary: "a write whose text lacks its attribution line" };
}

function recognizers(expands) {
  return {
    "gh-api-pull-request-text": (tokens) => {
      const action = ghApiPrTextAction(withAttachedFlagsSplit(tokens), expands);
      return Boolean(action) && action.action !== "delete";
    },
  };
}

function readPayloadFile(path, expands, singleStep) {
  if (!isAbsolute(path)) return { unreadable: `a draft file named by a relative path ('${path}'); pass its absolute path` };
  if (expands && SHELL_EXPANSION.test(path)) return { unreadable: "a draft file path built by shell expansion" };
  if (!singleStep) {
    return {
      unreadable:
        "a draft file read by a command that also runs other steps or expands anything, which may change it first; run the write as a command of its own",
    };
  }
  try {
    if (!lstatSync(path).isFile()) return { unreadable: `'${path}' is not a regular file` };
    return { text: readFileSync(path, "utf-8") };
  } catch {
    return { unreadable: `draft file '${path}' cannot be read` };
  }
}

function payloadText(payload, expands, singleStep) {
  if (payload.from === "file") return readPayloadFile(payload.value, expands, singleStep);
  if (payload.from === "literal" && expands) {
    return { unreadable: "a text in a command that expands anything, which may change the text gh receives; use a single-quoted literal" };
  }
  return { text: payload.value };
}

function check(write, expectedFor, readText) {
  if (!write) return null;
  const attribution = expectedFor();
  if (write.unmatched) {
    const problems = ["it does not match a declared write signature", ...(write.hint ? [write.hint] : [])];
    return deny(rejectionText(write.subject, problems, attribution.expected));
  }
  if (!write.payload) return null;
  const { text, unreadable } = readText(write.payload);
  if (unreadable) return deny(rejectionText(write.subject, [`its text cannot be read: ${unreadable}`], attribution.expected));
  const problems = attributionProblems(text, attribution);
  return problems.length > 0 ? deny(rejectionText(write.subject, problems, attribution.expected)) : null;
}

function checkCommand(command, expectedFor) {
  const readings = commandReadings(command);
  if (readings === null) {
    return MENTIONS_A_PROGRAM.test(command)
      ? deny("Blocked: the command nests shell wrappers too deeply for the attribution guard to read.")
      : null;
  }
  const expands = commandExpands(command);
  const singleStep =
    !expands && commandSegments(command).length <= 1 && readings.every((simpleCommands) => simpleCommands.length <= 1);
  const commandRecognizers = recognizers(expands);
  for (const simpleCommands of readings) {
    for (const program of PROGRAMS) {
      for (const tokens of invocationsOf(program, simpleCommands)) {
        const write = classifyCommand(tokens, commandRecognizers);
        const verdict = check(write, expectedFor, (payload) => payloadText(payload, expands, singleStep));
        if (verdict) return verdict;
      }
    }
  }
  return null;
}

function failed(error) {
  return deny(`Attribution guard failed, so the call is blocked: ${error && error.message ? error.message : error}`);
}

// Judges a shell command that commits or writes pull request text.
// `expectedFor()` gives the attribution of the session, as expectedAttribution
// of attribution.mjs does. Returns null or { decision: "deny", reason, summary }.
export function judgeAttributionCommand(command, expectedFor) {
  if (typeof command !== "string") return null;
  try {
    return checkCommand(command, expectedFor);
  } catch (error) {
    return failed(error);
  }
}

// Judges a call of a tool (an MCP tool that posts text, for example).
export function judgeAttributionTool(toolName, toolInput, expectedFor) {
  if (typeof toolName !== "string") return null;
  try {
    return check(classifyTool(toolName, toolInput), expectedFor, (payload) => ({ text: payload.value }));
  } catch (error) {
    return failed(error);
  }
}
