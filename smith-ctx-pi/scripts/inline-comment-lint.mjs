import { judgeInlineComments } from "../../smith-standards/scripts/lib/inline-comments.mjs";
import { addedText, advisoryExtension } from "./lib/advisory.mjs";
import { extname } from "node:path";

function judge(event) {
  const added = addedText(event.toolName, event.input);
  if (!added) return null;
  return judgeInlineComments(extname(added.path).toLowerCase(), added.text)?.message ?? null;
}

export default advisoryExtension({ name: "inline-comment-lint", judge });
