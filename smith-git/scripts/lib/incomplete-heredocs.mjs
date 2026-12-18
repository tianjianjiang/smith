import { hereDocumentsIn } from "./shell-scan.mjs";

const EMPTY_REASON = (delimiter) =>
  `heredoc-guard: this command has an empty heredoc (${delimiter}): the lines between \`<<${delimiter}\` and its terminator hold nothing, so the command succeeds and writes nothing. Write the body, or write the file with the file tool.`;
const UNTERMINATED_REASON = (delimiter) =>
  `heredoc-guard: this command has a heredoc (${delimiter}) whose terminator line \`${delimiter}\` never appears, so the rest of the command becomes its body. Add the terminator line after the body, or write the file with the file tool.`;

function findingOf({ delimiter, empty, unterminated }) {
  if (unterminated) return { kind: "unterminated", delimiter };
  return empty ? { kind: "empty", delimiter } : null;
}

// Judges the command of a shell tool call: null when every heredoc is complete
// and holds text, else { reason, findings } for a heredoc with an empty body or
// a terminator that never comes.
export function judgeHeredocs(command) {
  if (typeof command !== "string") return null;
  const seen = new Set();
  const findings = hereDocumentsIn(command)
    .map(findingOf)
    .filter((finding) => {
      if (!finding) return false;
      const key = `${finding.kind}:${finding.delimiter}`;
      if (seen.has(key)) return false;
      seen.add(key);
      return true;
    });
  if (findings.length === 0) return null;
  const reason = findings
    .map(({ kind, delimiter }) => (kind === "empty" ? EMPTY_REASON(delimiter) : UNTERMINATED_REASON(delimiter)))
    .join(" ");
  return { reason, findings };
}
