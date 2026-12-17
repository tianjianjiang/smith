import { APPROVE_LABEL, CALL_PREFIX, DECLINE_LABEL, PAYLOAD_PREFIX, bindingText, callText } from "./write-approval.mjs";

function shownText(write, leaf) {
  const text = write.raw?.get(leaf) ?? leaf;
  return text.includes("\n") ? `Text:\n${text}\n(end of text)` : `Text: ${text}`;
}

function describedParts(write) {
  const targets = write.targets ?? new Set();
  const lines = [];
  for (const leaf of new Set(write.leaves ?? [])) {
    const label = write.labels?.get(leaf);
    if (targets.has(leaf)) lines.push(`Target: ${label ?? `'${leaf}'`}`);
    else if (label) lines.push(`Action: ${label}`);
    else lines.push(shownText(write, leaf));
  }
  return lines;
}

export function payloadText(write) {
  return JSON.stringify([...new Set(write.leaves ?? [])].map((leaf) => write.raw?.get(leaf) ?? leaf));
}

export function bindingOf(write, call) {
  return bindingText(callText(call), payloadText(write));
}

export function previewText(write, call) {
  const lines = [`External write: ${write.subject}`];
  if (write.opaque) lines.push(`Not fully checked: ${write.opaque}. Read the call below.`);
  const parts = describedParts(write);
  if (parts.length === 0 && !write.opaque) lines.push("The call carries no text or target the guard can read. Read the call below.");
  lines.push(...parts);
  lines.push(`${CALL_PREFIX}${callText(call)}`);
  lines.push(`${PAYLOAD_PREFIX}${payloadText(write)}`);
  return lines.join("\n");
}

export function askReason(write, call) {
  return `${previewText(write, call)}\nAllow runs this call; deny stops it.`;
}

const DECLARING_FILE = "smith-style/scripts/attribution-signatures.json";

export function deniedReason(write) {
  return write.denials
    .map(
      ({ subject, verb, command, note }) =>
        `External write '${subject}' blocked: gh api is not the declared way to ${verb} pull request text. ` +
        `Use ${command} instead (declared in ${DECLARING_FILE}); ` +
        `pass the text with --body-file and an absolute path where the command has it.${note ? ` ${note}` : ""}`,
    )
    .join("\n");
}

export function subagentReason(write) {
  return (
    `External write '${write.subject}' blocked: a subagent cannot show its payload to the user. ` +
    "Return the draft to the main thread, which makes the call and gets the user's answer."
  );
}

export function dictatedReason(write, call, questionTool) {
  return [
    `External write '${write.subject}' blocked: this host answers confirmation dialogs by itself, so the user has not seen the call.`,
    `Ask the user with the ${questionTool} tool: one call, one question, whose text is exactly the block between the two marker lines, and exactly two options, labelled "${APPROVE_LABEL}" and "${DECLINE_LABEL}", in that order.`,
    "Then call this tool again with the same fields. Only the label chosen in that question approves the call, once; any other answer or label does not.",
    "----- question text -----",
    previewText(write, call),
    "----- end of question text -----",
  ].join("\n");
}

export function unconfirmableReason(write, mode) {
  return (
    `External write '${write.subject}' blocked: it cannot be confirmed in this mode (${mode}), ` +
    "which denies the question tool as well, so nothing can approve it. Ask the user to switch to a mode that shows a dialog."
  );
}

export function storeErrorReason(write, cause) {
  return (
    `External write '${write.subject}' blocked: the approval store could not be read (${cause}), ` +
    "so no approval can be checked and this host would answer a dialog by itself."
  );
}
