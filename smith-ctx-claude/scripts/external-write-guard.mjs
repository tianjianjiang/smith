#!/usr/bin/env node
import { readHookInput } from "../../smith-git/scripts/lib/hook-utils.mjs";
import { classifyCall, loadTokenizer } from "../../smith-guidance/scripts/lib/external-write.mjs";
import { consumeApproval } from "../../smith-guidance/scripts/lib/write-approval.mjs";
import {
  askReason,
  bindingOf,
  deniedReason,
  dictatedReason,
  storeErrorReason,
  subagentReason,
  unconfirmableReason,
} from "../../smith-guidance/scripts/lib/write-preview.mjs";
import { invokedShipOrReview } from "./lib/typed-ship-or-review.mjs";

const QUESTION_TOOL = "AskUserQuestion";
const QUESTION_MODE = "bypassPermissions";
const NO_QUESTION_MODE = "dontAsk";
const SELF_ANSWERING_MODES = new Set([QUESTION_MODE, NO_QUESTION_MODE]);

function decide(permissionDecision, reason) {
  process.stdout.write(
    JSON.stringify({
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        permissionDecision,
        permissionDecisionReason: reason,
      },
    }) + "\n",
  );
}

function approvalFound(input, write, call) {
  try {
    return { approved: consumeApproval(input.session_id, bindingOf(write, call)), error: null };
  } catch (error) {
    return { approved: false, error: error.code ?? error.name };
  }
}

function judgeWrite(input, write, call) {
  const mode = input.permission_mode;
  if (write.denials) return decide("deny", deniedReason(write));
  if (input.agent_id) return decide("deny", subagentReason(write));
  if (mode === NO_QUESTION_MODE) return decide("deny", unconfirmableReason(write, mode));
  const { approved, error } = approvalFound(input, write, call);
  if (approved) {
    return decide("allow", `External write '${write.subject}': the user approved this exact call in a question.`);
  }
  if (mode === QUESTION_MODE) {
    return decide("deny", error ? storeErrorReason(write, error) : dictatedReason(write, call, QUESTION_TOOL));
  }
  return decide("ask", askReason(write, call));
}

function failedDecision(input, write, call) {
  if (SELF_ANSWERING_MODES.has(input.permission_mode)) {
    return decide("deny", storeErrorReason(write, "the guard failed while deciding"));
  }
  return decide("ask", askReason({ ...write, opaque: "the guard failed while deciding" }, call));
}

async function main() {
  const input = readHookInput();
  const toolName = input && input.tool_name;
  if (typeof toolName !== "string") return;
  const call = { cwd: input.cwd, toolName, toolInput: input.tool_input };
  const tokenizer = await loadTokenizer();
  const write = classifyCall(call, {
    tokenizer,
    shipOrReviewTyped: () => invokedShipOrReview(input.transcript_path),
  });
  if (!write) return;
  try {
    judgeWrite(input, write, call);
  } catch {
    failedDecision(input, write, call);
  }
}

main().catch(() => {});
