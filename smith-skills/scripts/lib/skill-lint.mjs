import { lstatSync, readdirSync, readFileSync, statSync } from "node:fs";
import { basename, dirname, join, resolve } from "node:path";

export const SKILL_FILE_NAME = "SKILL.md";
const FENCE_OPENING = /^\s*(?:(`{3,})[^`]*|(~{3,}).*)$/;
const INLINE_CODE = /`[^`]*`/g;
const PLACEHOLDER = /«[^»]*»/g;
const QUOTED_VALUE = /^(["'])(.*)\1$/;
const BLOCK_SCALAR_MARKER = /^[>|][+-]?$/;
const INDENTED_LINE = /^\s/;
const NON_PLAIN_SCALAR_START = /^["'[{>|]/;
const MAPPING_INDICATOR = /:(?:\s|$)/;
const NON_TICKET_PREFIXES = "ADR|ISO|UTF|SHA|RFC|GPT";
const WHEN_TO_USE = /\buse (?:when|whenever|before|first|for)\b/i;

const CONTENT_RULES = [
  {
    rule: "date",
    patterns: [/\b(?:19|20)\d{2}-(?:0[1-9]|1[0-2])(?:-(?:0[1-9]|[12]\d|3[01]))?\b/],
  },
  {
    rule: "reference",
    patterns: [
      /\b(?:pull|issues)\/\d+\b/,
      /\bPRs? #?\d+\b/,
      /\b(?:pull request|issue)s? #\d+\b/i,
      /\(#\d+\)/,
      /\[#\d+\]/,
      /\b[\w.-]+\/[\w.-]+#\d+\b/,
      /\bcommit [0-9a-f]{7,40}\b/i,
      new RegExp(`\\b(?!(?:${NON_TICKET_PREFIXES})-)[A-Z]{2,10}-\\d{2,}\\b`),
    ],
  },
  {
    rule: "status",
    patterns: [
      /\bas of\b/i,
      /\bawaiting (?:review|merge|approval)\b/i,
      /\bnot yet (?:merged|shipped|released)\b/i,
    ],
  },
  {
    rule: "history",
    patterns: [
      /\bprior version of this (?:file|skill)\b/i,
      /\bthis (?:file|skill) previously\b/i,
      /\bincident (?:history|walkthrough)\b/i,
      /\bincident this guards against\b/i,
      /^\s*correction:/i,
      /\brecurrence was\b/i,
      /\bwas retired after\b/i,
    ],
  },
];

function frontmatterFinding(text) {
  return { line: 1, rule: "frontmatter", text };
}

function unquoted(value) {
  const quoted = QUOTED_VALUE.exec(value);
  return quoted ? quoted[2] : value;
}

function indentedTextBelow(frontmatter, index) {
  const below = frontmatter.slice(index + 1);
  const end = below.findIndex((line) => line.trim() !== "" && !INDENTED_LINE.test(line));
  return (end === -1 ? below : below.slice(0, end))
    .map((line) => line.trim())
    .filter(Boolean)
    .join(" ");
}

function isPlainScalarWithMappingIndicator(rawValue) {
  return !NON_PLAIN_SCALAR_START.test(rawValue) && MAPPING_INDICATOR.test(rawValue);
}

function frontmatterFindings(lines, skillDirectoryName) {
  if (lines[0] !== "---") return [frontmatterFinding("file does not open with ---")];
  const closing = lines.indexOf("---", 1);
  if (closing === -1) return [frontmatterFinding("frontmatter is not closed with ---")];
  const fields = new Map();
  const findings = [];
  const frontmatter = lines.slice(1, closing);
  frontmatter.forEach((line, index) => {
    const separator = line.indexOf(":");
    if (separator <= 0 || INDENTED_LINE.test(line)) return;
    const key = line.slice(0, separator).trim();
    const rawValue = line.slice(separator + 1).trim();
    if (isPlainScalarWithMappingIndicator(rawValue)) {
      findings.push(
        frontmatterFinding(`${key} value contains ": " or ends with ":" and must be quoted`),
      );
    }
    const value = unquoted(rawValue);
    const textBelow = indentedTextBelow(frontmatter, index);
    const fieldValue = BLOCK_SCALAR_MARKER.test(value)
      ? textBelow
      : [value, textBelow].filter(Boolean).join(" ");
    fields.set(key, fieldValue);
  });
  if (fields.get("name") !== skillDirectoryName) {
    findings.push(frontmatterFinding(`name must be ${skillDirectoryName}`));
  }
  const description = fields.get("description");
  if (!description) {
    findings.push(frontmatterFinding("description is missing or empty"));
  } else if (!WHEN_TO_USE.test(description)) {
    findings.push(
      frontmatterFinding('description does not say when to use the skill ("Use when …")'),
    );
  }
  return findings;
}

function fenceOpening(text) {
  const opening = FENCE_OPENING.exec(text);
  return opening ? opening[1] || opening[2] : "";
}

function closesFence(text, opening) {
  const marker = text.trim();
  return marker.length >= opening.length && marker === opening[0].repeat(marker.length);
}

function brokenRule(prose) {
  const broken = CONTENT_RULES.find(({ patterns }) =>
    patterns.some((pattern) => pattern.test(prose)),
  );
  return broken && broken.rule;
}

function contentFindings(lines) {
  const findings = [];
  let openFence = "";
  let openFenceLine = 0;
  lines.forEach((text, index) => {
    if (openFence) {
      if (closesFence(text, openFence)) openFence = "";
      return;
    }
    openFence = fenceOpening(text);
    if (openFence) {
      openFenceLine = index + 1;
      return;
    }
    const rule = brokenRule(text.replace(INLINE_CODE, "").replace(PLACEHOLDER, ""));
    if (rule) findings.push({ line: index + 1, rule, text: text.trim() });
  });
  if (openFence) {
    findings.push({
      line: openFenceLine,
      rule: "fence",
      text: "code fence is never closed, so the lines after it were not checked",
    });
  }
  return findings;
}

function fileFindings(path) {
  let content;
  try {
    content = readFileSync(path, "utf-8");
  } catch (error) {
    return [{ line: 1, rule: "unreadable", text: error.code || "read failed" }];
  }
  const lines = content.split(/\r?\n/);
  const skillDirectoryName = basename(dirname(resolve(path)));
  return [...frontmatterFindings(lines, skillDirectoryName), ...contentFindings(lines)];
}

export function lintSkillFile(path) {
  return fileFindings(path).map(
    (finding) => `${path}:${finding.line}: ${finding.rule}: ${finding.text}`,
  );
}

function isDirectory(path) {
  try {
    return statSync(path).isDirectory();
  } catch {
    return false;
  }
}

function isAbsent(path) {
  try {
    lstatSync(path);
    return false;
  } catch (error) {
    return error.code === "ENOENT" || error.code === "ENOTDIR";
  }
}

export function skillFilesUnder(root) {
  if (!isDirectory(root)) return [];
  return ["", ...readdirSync(root).sort()]
    .map((name) => join(root, name, SKILL_FILE_NAME))
    .filter((path) => !isAbsent(path));
}

export const SKILL_LINT_REASON =
  "skill-lint: a skill file opens with valid frontmatter whose description says when to " +
  "use the skill, closes every code fence, and holds no calendar date, work status, " +
  "incident or history account, and no pull-request, issue, commit or ticket reference. " +
  "Keep the rule and the URL or path of its source; move the rest to a document under " +
  "references/.";
