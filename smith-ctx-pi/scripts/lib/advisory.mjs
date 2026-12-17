function firstLine(error) {
  return String(error?.message ?? error).split("\n")[0];
}

// The text an edit or a write adds to a file, and the file: the content of a
// write, the new text of each edit of an edit (blank lines between them, so
// two edits are two blocks). Anything else gives null.
export function addedText(toolName, input) {
  if (toolName !== "write" && toolName !== "edit") return null;
  const path = typeof input?.path === "string" ? input.path : "";
  if (toolName === "write") return { path, text: typeof input?.content === "string" ? input.content : "" };
  const edits = Array.isArray(input?.edits) ? input.edits : [];
  const texts = edits.map((edit) => edit?.newText).filter((text) => typeof text === "string");
  return { path, text: texts.join("\n\n") };
}

// A pi extension for one advisory that rides on the result of a tool call.
// `judge(event, ctx)` returns the message to add, or null. The message is
// added to the result as a text block after the original content; nothing is
// blocked and no dialog opens. When judging fails the result stays as it is,
// and one notice says so while a UI exists.
export function advisoryExtension({ name, judge }) {
  return function register(pi) {
    pi.on("tool_result", async (event, ctx) => {
      try {
        const message = await judge(event, ctx, pi);
        if (!message) return undefined;
        const content = Array.isArray(event.content) ? event.content : [];
        return { content: [...content, { type: "text", text: message }] };
      } catch (error) {
        if (ctx.hasUI) ctx.ui.notify(`${name}: the advisory failed: ${firstLine(error)}`, "warning");
        return undefined;
      }
    });
  };
}
