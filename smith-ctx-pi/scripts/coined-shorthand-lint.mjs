import { judgeCoinedShorthand } from "../../smith-standards/scripts/lib/coined-shorthand.mjs";
import { addedText, advisoryExtension } from "./lib/advisory.mjs";

function judge(event) {
  const added = addedText(event.toolName, event.input);
  if (!added) return null;
  return judgeCoinedShorthand(added.text)?.message ?? null;
}

export default advisoryExtension({ name: "coined-shorthand-lint", judge });
