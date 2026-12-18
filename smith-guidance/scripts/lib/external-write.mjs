import { execFileSync } from "node:child_process";
import { git } from "../../../smith-git/scripts/lib/git-run.mjs";
import {
  GH_BODY_VALUE_FLAGS,
  GH_GLOBAL_VALUE_FLAGS,
  GH_WRITE_VALUE_FLAGS,
  ghApiArgs,
  ghApiDenial,
  ghApiEndpointAndMethod,
  isCloseOrReopen,
  nonFlagTokensAfterGh,
  withAttachedFlagsSplit,
  withoutRedirections,
} from "./gh-command.mjs";
import { BOT_THREAD_REPLY, PR_REVIEW_PUBLISHING_FLAGS, flagTokens, ghExternalWriteCommand } from "./gh-writes.mjs";
import { hasAnsiCQuote } from "./ansi-c-quote.mjs";
import { toolPart } from "./write-signatures.mjs";
import { commandExpands, contentLeaves, ghPayload, mcpPayload } from "./write-payload.mjs";

const PUBLIC_EXTERNAL_WRITE_PATTERNS = [
  /^(createJiraIssue|editJiraIssue|transitionJiraIssue|addCommentToJiraIssue|addOrEditJiraIssueComment|addWorklogToJiraIssue|createIssueLink|createConfluencePage|updateConfluencePage|createConfluenceContent|updateConfluenceContent|createConfluenceFooterComment|createConfluenceInlineComment|executeWrite|executeDestructive)$/,
  /^notion-(create|update|move|duplicate|delete|restore)-/,
  /^notion-send-message-to-session$/,
  /^slack_send_message(?!_draft)/,
  /^slack_(schedule_message|create_canvas|update_canvas|create_list|update_list|add_list_record|update_list_record|complete_file_upload|create_conversation)$/,
];

const ATTACHED_SHORT_FLAG = /^-[A-Za-z]./;
const FLAG_SHAPE = /^--?[A-Za-z]/;
const REVIEW_ACTION_WORDS = {
  "-a": "approve",
  "--approve": "approve",
  "-r": "request-changes",
  "--request-changes": "request-changes",
  "-c": "comment",
  "--comment": "comment",
};
const CLOSE_ACTION_WORDS = { "-d": "delete-branch", "--delete-branch": "delete-branch" };
const GH_TARGET_ENV = /\bGH_(REPO|HOST)=/;
const MENTIONS_GH = /\bgh\b/;
const GH_WORD = /(?<![\w-])gh(?![\w-])/;
const QUOTING_CHARACTERS = /[\\'"$]/g;
const STDIN_SHELLS = new Set(["sh", "bash", "zsh", "ksh", "dash"]);
const SHELL_OPTIONS_WITH_A_VALUE = new Set(["-o", "-O", "+o", "+O"]);
const SHELL_DASH_C = /^-[A-Za-z]*c[A-Za-z]*$/;
const MAX_WRAPPER_DEPTH = 8;
// Wrappers the shared tokenizer does not look through; it holds timeout and exec.
const WRAPPERS = {
  builtin: { valueFlags: new Set(), operands: 0 },
  noglob: { valueFlags: new Set(), operands: 0 },
  rtk: { valueFlags: new Set(), operands: 0 },
};
const HOST_QUALIFIED_REPO = /^[^/]+\/[^/]+\/[^/]+$/;
const THREAD_AUTHORS_QUERY =
  "query($id: ID!) { node(id: $id) { ... on PullRequestReviewThread { comments(first: 100) { totalCount nodes { author { __typename } } } } } }";
const THREAD_AUTHOR_KINDS =
  '.data.node.comments as $c | if $c.totalCount > ($c.nodes | length) then "Unknown" else ([$c.nodes[] | (.author.__typename // "Unknown")] | unique | join(",")) end';
const KNOWN_GH_WRITE_FLAGS = new Set([
  ...GH_WRITE_VALUE_FLAGS,
  ...Object.keys(REVIEW_ACTION_WORDS),
  ...Object.keys(CLOSE_ACTION_WORDS),
  ...PR_REVIEW_PUBLISHING_FLAGS,
  "--paginate",
  "--silent",
  "-i",
  "--include",
]);
const FIXED_IN_REPLY = /^fixed in ([0-9a-f]{7,40})\.?$/i;

export function isExternalWrite(toolName) {
  const tool = toolPart(toolName);
  return tool !== null && PUBLIC_EXTERNAL_WRITE_PATTERNS.some((pattern) => pattern.test(tool));
}

function flagValues(tokens, flags) {
  return tokens.flatMap((token, index) =>
    flags.includes(token) && tokens[index + 1] !== undefined ? [tokens[index + 1]] : [],
  );
}

function positionalArgs(normalized, subcommand) {
  const valueFlags = new Set([...GH_GLOBAL_VALUE_FLAGS, ...GH_BODY_VALUE_FLAGS]);
  if (isCloseOrReopen(subcommand)) {
    valueFlags.add("-c");
    valueFlags.add("--comment");
  }
  const result = [];
  for (let index = 1; index < normalized.length; index += 1) {
    const token = normalized[index];
    if (valueFlags.has(token)) {
      index += 1;
      continue;
    }
    if (!token.startsWith("-")) result.push(token);
  }
  return result;
}

function ghActionWords(normalized) {
  const [resource, subcommand] = nonFlagTokensAfterGh(normalized);
  if (resource === "api") {
    const { method } = ghApiEndpointAndMethod(ghApiArgs(normalized));
    return method ? [method] : [];
  }
  if (resource === "pr-review") {
    return flagValues(normalized, ["--event"]).map((event) => event.toLowerCase());
  }
  const words = subcommand === "review" ? REVIEW_ACTION_WORDS : CLOSE_ACTION_WORDS;
  return [...new Set(normalized.filter((token) => token in words).map((token) => words[token]))];
}

function prReviewPositionalArgs(normalized) {
  const rest = normalized.slice(1);
  return rest.filter((token, index) => !token.startsWith("-") && !GH_WRITE_VALUE_FLAGS.has(rest[index - 1]));
}

function ghTargets(normalized) {
  const targets = flagValues(normalized, ["-R", "--repo", "--hostname"]);
  const [resource, subcommand] = nonFlagTokensAfterGh(normalized);
  if (resource === "api") {
    const { endpoint } = ghApiEndpointAndMethod(ghApiArgs(normalized));
    if (endpoint) targets.push(endpoint);
  } else if (resource === "pr-review" && subcommand === "review") {
    targets.push(...flagValues(normalized, ["--pr", "--review-id", "--path", "--line", "--start-line"]));
    targets.push(...prReviewPositionalArgs(normalized).slice(2));
  } else if (resource === "pr-review") {
    targets.push(...flagValues(normalized, ["--pr", "--thread-id"]));
    targets.push(...positionalArgs(normalized, subcommand).slice(3));
  } else {
    targets.push(...positionalArgs(normalized, subcommand).slice(2));
  }
  return targets;
}

function threadHasOnlyBotAuthors(threadId, cwd) {
  try {
    const kinds = execFileSync(
      "gh",
      ["api", "graphql", "-f", `query=${THREAD_AUTHORS_QUERY}`, "-f", `id=${threadId}`, "--jq", THREAD_AUTHOR_KINDS],
      { cwd, encoding: "utf-8", timeout: 10000, stdio: ["ignore", "pipe", "ignore"] },
    );
    return kinds.trim() === "Bot";
  } catch {
    return false;
  }
}

function isFixedInReply(payload, cwd, normalized, context) {
  if (payload.opaque || payload.readsFile || !cwd) return false;
  const content = contentLeaves(payload.leaves, payload.targets);
  const match = content.length === 1 && FIXED_IN_REPLY.exec(content[0]);
  if (!match) return false;
  if (git(cwd, ["cat-file", "-e", `${match[1]}^{commit}`], { failOpen: true }) === null) return false;
  if (normalized.includes("--hostname")) return false;
  if (flagValues(normalized, ["-R", "--repo"]).some((repo) => HOST_QUALIFIED_REPO.test(repo))) return false;
  const threadIds = flagValues(normalized, ["--thread-id"]);
  const bodyFlagCount = normalized.filter((token) => GH_BODY_VALUE_FLAGS.includes(token)).length;
  const threadFlagValues = flagValues(normalized, ["--pr", "--thread-id", "--review-id"]);
  const extraPositionals = positionalArgs(normalized, "comments")
    .slice(3)
    .filter((token) => !threadFlagValues.includes(token));
  return (
    threadIds.length === 1 &&
    bodyFlagCount === 1 &&
    extraPositionals.length === 0 &&
    context.shipOrReviewTyped() &&
    threadHasOnlyBotAuthors(threadIds[0], cwd)
  );
}

function targetOccurrences(normalized, target) {
  return normalized.flatMap((token, index) => {
    if (token !== target) return [];
    const flag = normalized[index - 1];
    return [index > 0 && FLAG_SHAPE.test(flag) ? `${flag} ${target}` : `'${target}'`];
  });
}

function labelLeaves(labels, normalized, payload, isApi) {
  for (const word of payload.actions) {
    labels.set(word, isApi ? `the method ${word}` : `the action ${word}`);
  }
  for (const target of payload.targets) {
    if (labels.has(target)) continue;
    const occurrences = [...new Set(targetOccurrences(normalized, target))];
    if (occurrences.length > 0) labels.set(target, occurrences.join(" and "));
  }
}

function mentionsGh(command) {
  return MENTIONS_GH.test(command) || MENTIONS_GH.test(command.replace(QUOTING_CHARACTERS, ""));
}

function mentionsGhWord(command) {
  return GH_WORD.test(command) || GH_WORD.test(command.replace(QUOTING_CHARACTERS, ""));
}

function shellQuote(token) {
  return `'${token.replaceAll("'", "'\\''")}'`;
}

function behindWrapper(tokens) {
  const wrapper = WRAPPERS[tokens[0]];
  if (!wrapper) return null;
  let index = 1;
  while (index < tokens.length && tokens[index].startsWith("-")) {
    index += wrapper.valueFlags.has(tokens[index]) ? 2 : 1;
  }
  index += wrapper.operands;
  return index < tokens.length ? tokens.slice(index) : null;
}

function throughWrappers(segments, tokenizer, depth = 0) {
  return segments.flatMap((tokens) => {
    const inner = behindWrapper(tokens);
    if (!inner) return [tokens];
    if (depth >= MAX_WRAPPER_DEPTH) return [tokens];
    const reread = tokenizer.unwrappedCommandSegments(inner.map(shellQuote).join(" "));
    return throughWrappers(reread, tokenizer, depth + 1);
  });
}

function readsShellFromStdin(command) {
  const tokens = withoutRedirections(command);
  if (!STDIN_SHELLS.has(tokens[0])) return false;
  let operand = false;
  for (let index = 1; index < tokens.length; index += 1) {
    const token = tokens[index];
    if (token === "-s") return true;
    if (SHELL_DASH_C.test(token)) return false;
    if (SHELL_OPTIONS_WITH_A_VALUE.has(token)) index += 1;
    else if (!/^[-+]/.test(token)) operand = true;
  }
  return !operand;
}

function unscannable(subject, cause = "the command could not be fully scanned") {
  return { subject, leaves: [], opaque: cause };
}

export async function loadTokenizer() {
  try {
    return await import("../../../smith-git/scripts/lib/git-command-tokenizer.mjs");
  } catch {
    return null;
  }
}

function bashExternalWrite(command, cwd, tokenizer, context = {}) {
  if (!tokenizer) {
    return mentionsGh(command) ? unscannable("a gh command the shared tokenizer failed to load for") : null;
  }
  let segments;
  try {
    segments = tokenizer.unwrappedCommandSegments(command);
  } catch {
    return mentionsGh(command) ? unscannable("a gh command the shared tokenizer could not split") : null;
  }
  if (segments[tokenizer.UNWRAP_DEPTH_EXCEEDED]) {
    return unscannable("a shell-wrapped command nested too deeply to fully unwrap");
  }
  segments = throughWrappers(segments, tokenizer);
  let hiddenText = null;
  if (mentionsGhWord(command)) {
    if (segments.some(readsShellFromStdin)) hiddenText = "a shell reads its commands from standard input, which the guard cannot scan";
    else if (hasAnsiCQuote(command, tokenizer)) hiddenText = "an ANSI-C quoted string ($'...'), which the guard does not decode";
  }
  const expands = commandExpands(command);
  const setsGhTarget = GH_TARGET_ENV.test(command);
  const multiStep = segments.length > 1;
  const subjects = [];
  const leaves = [];
  const targets = new Set();
  const anyCase = new Set();
  const labels = new Map();
  const denials = [];
  const raw = new Map();
  let opaque = null;
  for (const tokens of segments) {
    const matched = ghExternalWriteCommand(tokens, expands);
    if (!matched) continue;
    const normalized = withoutRedirections(withAttachedFlagsSplit(tokens));
    const [resource, subcommand] = nonFlagTokensAfterGh(normalized);
    const isApi = resource === "api";
    const denial = isApi ? ghApiDenial(normalized, expands) : null;
    if (denial) denials.push(denial);
    let payload;
    try {
      payload = ghPayload(normalized, cwd, ghTargets(normalized), expands);
      payload.actions = ghActionWords(normalized);
      payload.leaves.push(...payload.actions);
      if (flagTokens(tokens, subcommand).some((token) => ATTACHED_SHORT_FLAG.test(token))) {
        payload.opaque = payload.opaque || "a short flag with letters or a value attached, which gh may parse differently";
      }
      const unknownFlag = flagTokens(normalized, subcommand).find(
        (token) => FLAG_SHAPE.test(token) && !KNOWN_GH_WRITE_FLAGS.has(token),
      );
      if (unknownFlag) {
        payload.opaque = payload.opaque || `the flag '${unknownFlag}', which the guard does not parse`;
      }
    } catch {
      payload = { leaves: [], targets: new Set(), raw: new Map(), actions: [], opaque: "the hook failed while reading the command" };
    }
    if (
      context.verifyThread &&
      matched === BOT_THREAD_REPLY &&
      !multiStep &&
      !setsGhTarget &&
      isFixedInReply(payload, cwd, normalized, context)
    ) {
      continue;
    }
    if (!subjects.includes(matched)) subjects.push(matched);
    leaves.push(...payload.leaves);
    payload.raw.forEach((text, leaf) => raw.has(leaf) || raw.set(leaf, text));
    payload.targets.forEach((target) => targets.add(target));
    if (!isApi) payload.actions.forEach((word) => anyCase.add(word));
    labelLeaves(labels, normalized, payload, isApi);
    opaque = opaque || payload.opaque;
    if (payload.readsFile && multiStep) {
      opaque = opaque || "a body file read by a command that also runs other steps, which may change it first";
    }
  }
  if (subjects.length === 0) return hiddenText ? unscannable("a gh command hidden from the guard", hiddenText) : null;
  opaque = opaque || hiddenText;
  if (setsGhTarget) {
    opaque = opaque || "GH_REPO or GH_HOST set on the command line, which changes the target unseen";
  }
  const result = { subject: subjects.join(", "), leaves, targets, anyCase, labels, raw, opaque };
  return denials.length > 0 ? { ...result, denials } : result;
}


function matchedWrite({ toolName, toolInput, cwd }, { tokenizer, shipOrReviewTyped }) {
  if (toolName === "Bash" || toolName === "bash") {
    const command = toolInput && toolInput.command;
    if (typeof command !== "string") return null;
    return bashExternalWrite(command, cwd, tokenizer, {
      verifyThread: typeof shipOrReviewTyped === "function",
      shipOrReviewTyped,
    });
  }
  return isExternalWrite(toolName) ? { subject: toolName, ...mcpPayload(toolName, toolInput) } : null;
}

export function classifyCall(call, options) {
  try {
    return matchedWrite(call, options);
  } catch {
    const command = call.toolInput && call.toolInput.command;
    const isBash = call.toolName === "Bash" || call.toolName === "bash";
    if (isExternalWrite(call.toolName) || (isBash && typeof command === "string" && mentionsGh(command))) {
      return { subject: call.toolName, leaves: [], targets: new Set(), opaque: "the hook failed while reading the call" };
    }
    return null;
  }
}
