import { readFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const CONFIG_PATH = resolve(
  dirname(fileURLToPath(import.meta.url)),
  "..",
  "..",
  "coined-shorthand-config.json",
);
const DEFAULT_CONFIG = { minDistinctTokens: 2, allowlist: [] };
const COINED_LABEL = /\b[A-Z][0-9]{1,2}\b/g;

export function loadCoinedShorthandConfig() {
  try {
    const config = JSON.parse(readFileSync(CONFIG_PATH, "utf-8"));
    return {
      minDistinctTokens: Number.isFinite(config.minDistinctTokens)
        ? config.minDistinctTokens
        : DEFAULT_CONFIG.minDistinctTokens,
      allowlist: Array.isArray(config.allowlist)
        ? config.allowlist
        : DEFAULT_CONFIG.allowlist,
    };
  } catch {
    return DEFAULT_CONFIG;
  }
}

function coinedLabels(content, allowlist) {
  const allowed = new Set(allowlist);
  const found = new Set();
  const matches = content.match(COINED_LABEL);
  if (matches) {
    for (const token of matches) if (!allowed.has(token)) found.add(token);
  }
  return [...found];
}

function reminder(tokens) {
  return (
    `coined-shorthand-lint: this edit introduces meaningless coined label(s) ` +
    `${tokens.join(", ")}. @smith-standards: a term the field or the team ` +
    `already uses is used instead of a coined one (e.g. a fixture var 'T1' -> ` +
    `'write_to_tmp'). Add genuinely-standard tokens to the allowlist in ` +
    `coined-shorthand-config.json.`
  );
}

// Judges the text an edit adds. Returns null, or { message } when the text
// holds at least minDistinctTokens distinct coined labels.
export function judgeCoinedShorthand(content, config = loadCoinedShorthandConfig()) {
  if (typeof content !== "string" || !content) return null;
  const tokens = coinedLabels(content, config.allowlist);
  if (tokens.length < config.minDistinctTokens) return null;
  return { message: reminder(tokens) };
}
