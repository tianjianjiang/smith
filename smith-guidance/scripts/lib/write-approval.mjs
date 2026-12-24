import { createHash, randomBytes } from "node:crypto";
import { mkdirSync, readdirSync, renameSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

export const APPROVE_LABEL = "Approve once";
export const DECLINE_LABEL = "Do not run";
export const CALL_PREFIX = "Call: ";
export const PAYLOAD_PREFIX = "Payload: ";

const STORE_FOLDER = "smith-external-write-approvals";
const SAFE_SESSION_ID = /^[A-Za-z0-9-]{1,64}$/;
const APPROVAL_SUFFIX = ".ok";
const USED_SUFFIX = ".used";

function sortedCopy(value) {
  if (Array.isArray(value)) return value.map(sortedCopy);
  if (value && typeof value === "object") {
    return Object.fromEntries(
      Object.keys(value)
        .sort()
        .map((key) => [key, sortedCopy(value[key])]),
    );
  }
  return value;
}

function hashOf(text) {
  return createHash("sha256").update(text).digest("hex");
}

export function callText({ cwd, toolName, toolInput }) {
  return JSON.stringify(sortedCopy({ cwd: cwd ?? "", tool_name: toolName, tool_input: toolInput ?? {} }));
}

export function callKey(text) {
  return hashOf(text);
}

function isCallShape(value) {
  return (
    value !== null &&
    typeof value === "object" &&
    typeof value.cwd === "string" &&
    typeof value.tool_name === "string" &&
    value.tool_input !== null &&
    typeof value.tool_input === "object"
  );
}

export function bindingText(call, payload) {
  return `${call}\n${payload}`;
}

function lineValue(question, prefix) {
  const lines = question.split("\n").filter((line) => line.startsWith(prefix));
  return lines.length === 1 ? lines[0].slice(prefix.length) : null;
}

export function bindingFromQuestion(question) {
  if (typeof question !== "string") return null;
  const callLine = lineValue(question, CALL_PREFIX);
  const payloadLine = lineValue(question, PAYLOAD_PREFIX);
  if (callLine === null || payloadLine === null) return null;
  try {
    const call = JSON.parse(callLine);
    const payload = JSON.parse(payloadLine);
    const payloadIsText = Array.isArray(payload) && payload.every((part) => typeof part === "string");
    return isCallShape(call) && payloadIsText ? bindingText(JSON.stringify(sortedCopy(call)), JSON.stringify(payload)) : null;
  } catch {
    return null;
  }
}

function labelsOf(answer) {
  if (typeof answer === "string") return [answer];
  if (Array.isArray(answer)) return answer.flatMap(labelsOf);
  if (answer && typeof answer === "object") return labelsOf(answer.label ?? answer.answer ?? answer.selected);
  return [];
}

function answerFor(response, question) {
  const answers = response && response.answers;
  if (answers && !Array.isArray(answers) && typeof answers === "object") return answers[question];
  if (Array.isArray(answers)) {
    const entry = answers.find((item) => item && item.question === question);
    return entry && (entry.answer ?? entry.label ?? entry.selected);
  }
  return undefined;
}

function approveAnswers(item) {
  const options = Array.isArray(item.options) ? item.options : [];
  const approving = options.filter((option) => option && option.label === APPROVE_LABEL);
  if (approving.length !== 1) return [];
  const [{ description }] = approving;
  return description ? [APPROVE_LABEL, `${APPROVE_LABEL} — ${description}`] : [APPROVE_LABEL];
}

export function approvedCalls(toolInput, toolResponse) {
  const questions = toolInput && Array.isArray(toolInput.questions) ? toolInput.questions : [];
  const approved = [];
  for (const item of questions) {
    const text = item && item.question;
    const call = bindingFromQuestion(text);
    if (!call) continue;
    const labels = labelsOf(answerFor(toolResponse, text));
    if (labels.length === 1 && approveAnswers(item).includes(labels[0])) approved.push(call);
  }
  return approved;
}

function sessionFolder(sessionId) {
  if (typeof sessionId !== "string" || sessionId === "") return "no-session";
  return SAFE_SESSION_ID.test(sessionId) ? sessionId : hashOf(sessionId).slice(0, 32);
}

function storeFolder(sessionId) {
  const folder = join(tmpdir(), STORE_FOLDER, sessionFolder(sessionId));
  mkdirSync(folder, { recursive: true, mode: 0o700 });
  return folder;
}

export function recordApproval(sessionId, text) {
  const name = `${callKey(text)}.${randomBytes(6).toString("hex")}${APPROVAL_SUFFIX}`;
  writeFileSync(join(storeFolder(sessionId), name), "", { flag: "wx", mode: 0o600 });
}

export function consumeApproval(sessionId, text) {
  const folder = storeFolder(sessionId);
  const prefix = `${callKey(text)}.`;
  for (const name of readdirSync(folder)) {
    if (!name.startsWith(prefix) || !name.endsWith(APPROVAL_SUFFIX)) continue;
    try {
      renameSync(join(folder, name), join(folder, `${name.slice(0, -APPROVAL_SUFFIX.length)}${USED_SUFFIX}`));
      return true;
    } catch {
      continue;
    }
  }
  return false;
}
