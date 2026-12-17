// The text of the last assistant message on a branch of the session, or "".
export function lastAssistantText(branch) {
  for (let index = branch.length - 1; index >= 0; index -= 1) {
    const message = branch[index]?.type === "message" ? branch[index].message : null;
    if (message?.role !== "assistant") continue;
    const content = message.content;
    if (typeof content === "string") return content;
    if (!Array.isArray(content)) return "";
    return content.filter((block) => block?.type === "text" && typeof block.text === "string").map((block) => block.text).join("\n");
  }
  return "";
}

// The tool calls of a branch, in order: { name, arguments }.
export function toolCallsOf(branch) {
  const calls = [];
  for (const entry of branch) {
    const message = entry?.type === "message" ? entry.message : null;
    if (message?.role !== "assistant" || !Array.isArray(message.content)) continue;
    for (const block of message.content) {
      if (block?.type === "toolCall") calls.push({ name: block.name, arguments: block.arguments ?? {} });
    }
  }
  return calls;
}
