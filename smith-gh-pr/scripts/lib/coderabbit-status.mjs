import { UNWRAP_DEPTH_EXCEEDED, unwrappedCommandSegments } from "../../../smith-git/scripts/lib/git-command-tokenizer.mjs";

const HELP_FLAGS = new Set(["--help", "-h", "-V", "--version"]);
const CODERABBIT_COMMANDS = new Set(["coderabbit", "cr"]);

function flagName(token) {
  if (token.startsWith("--") && token.includes("=")) return token.slice(0, token.indexOf("="));
  return token;
}

function isHelpInvocation(tokens) {
  return tokens.slice(1).some((token) => HELP_FLAGS.has(flagName(token)));
}

function hasAgentFlag(tokens) {
  return tokens.some((token) => flagName(token) === "--agent");
}

function isCodeRabbitReviewAgent(command) {
  const segments = unwrappedCommandSegments(command);
  if (segments[UNWRAP_DEPTH_EXCEEDED]) return false;
  for (const tokens of segments) {
    if (!CODERABBIT_COMMANDS.has(tokens[0])) continue;
    if (isHelpInvocation(tokens)) continue;
    if (tokens[1] !== "review") continue;
    if (!hasAgentFlag(tokens)) continue;
    return true;
  }
  return false;
}

function advisory() {
  return (
    "coderabbit-status-check: a `coderabbit review --agent` just ran. " +
    "BEFORE treating the output as a valid review, verify both: " +
    '(1) `"status":"review_completed"` is present, and ' +
    "(2) `reviewedFiles` is a non-empty array. " +
    'A rate-limit refusal (`"errorType":"rate_limit"`) exits 0 and prints ' +
    '`"findings":0`, which reads like a clean pass but is NOT a review. ' +
    "Likewise `\"status\":\"review_skipped\"` with `\"findings\":0` is not a " +
    "pass. See @smith-gh-pr \"CodeRabbit fails OPEN\"."
  );
}


// Judges a shell command. Returns null, or { message } when the command ran a
// CodeRabbit review in agent mode, whose output has to be checked before it is
// trusted.
export function judgeCoderabbitStatus(command) {
  if (typeof command !== "string") return null;
  let matches;
  try {
    matches = isCodeRabbitReviewAgent(command);
  } catch {
    return null;
  }
  return matches ? { message: advisory() } : null;
}
