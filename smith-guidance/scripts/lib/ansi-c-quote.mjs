const NESTED_COMMAND_HEADS = new Set(["sh", "bash", "zsh", "ksh", "dash", "eval"]);
const MAX_NESTING = 8;
const WORD_START = /\s/;

function isShellComment(text, index) {
  return text[index] === "#" && (index === 0 || WORD_START.test(text[index - 1]));
}

function skipToLineEnd(text, index) {
  const end = text.indexOf("\n", index);
  return end === -1 ? text.length : end;
}

function readsAnsiCQuote(text) {
  const modes = ["code"];
  for (let index = 0; index < text.length; index += 1) {
    const mode = modes[modes.length - 1];
    const char = text[index];
    const next = text[index + 1];
    if (mode === "single") {
      if (char === "'") modes.pop();
    } else if (char === "\\") {
      index += 1;
    } else if (mode === "double") {
      if (char === '"') modes.pop();
      else if (char === "`") modes.push("backtick");
      else if (char === "$" && next === "(") {
        modes.push("substitution");
        index += 1;
      }
    } else if (char === "'") {
      modes.push("single");
    } else if (char === '"') {
      modes.push("double");
    } else if (char === "$" && next === "'") {
      return true;
    } else if (char === "$" && next === "(") {
      modes.push("substitution");
      index += 1;
    } else if (char === "`") {
      if (mode === "backtick") modes.pop();
      else modes.push("backtick");
    } else if (char === ")" && mode === "substitution") {
      modes.pop();
    } else if (isShellComment(text, index)) {
      index = skipToLineEnd(text, index) - 1;
    }
  }
  return modes.length > 1;
}

function nestedCommandTexts(tokens) {
  const head = tokens.findIndex((token) => NESTED_COMMAND_HEADS.has(token));
  return head === -1 ? [] : tokens.slice(head + 1);
}

export function hasAnsiCQuote(command, tokenizer, depth = 0) {
  if (readsAnsiCQuote(command)) return true;
  if (depth >= MAX_NESTING) return true;
  return tokenizer
    .commandSegments(command)
    .some((tokens) => nestedCommandTexts(tokens).some((text) => hasAnsiCQuote(text, tokenizer, depth + 1)));
}
