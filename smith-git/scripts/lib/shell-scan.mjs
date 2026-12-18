import { basename } from "node:path";
import { UNWRAP_DEPTH_EXCEEDED, unwrappedCommandSegments } from "./git-command-tokenizer.mjs";

const SHELL_STRING_ARGUMENT =
  /(?:\b(?:ba|z|da|k)?sh\s+(?:[^\s'"]+\s+)*?-[a-zA-Z]*c[a-zA-Z]*|\beval)(?:\s+--)?\s+(?:'([^']*)'|"((?:[^"\\]|\\.)*)")/g;
const ESCAPE_IN_DOUBLE_QUOTES = /\\([$`"\\])/g;
const ESCAPE_IN_BACKTICKS = /\\([$`\\])/g;
const ESCAPE_SEQUENCE = /\\./g;
const SHELL_PUNCTUATION_BEFORE_A_WORD = /^[<>({!`$]+/;
const REDIRECTION_AFTER_A_WORD = /[<>].*$/;
const REDIRECTION_ALONE = /^(\d*[<>]|&>)/;
const SHELL_PUNCTUATION_AFTER_A_WORD = /[)`;"']+$/;
const HERE_DOCUMENT_OPERATOR =
  /<<(?!<)-?[ \t]*((?:'[^'\n]*'|"[^"\n]*"|\\.|\$\([^)\n]*\)|`[^`\n]*`|[^\s;&|()<>'"\\`])+)/y;
const LEADING_TABS = /^\t+/;
const REDIRECTION_OPERATOR = /&>>?|\d*(?:>>|>&|<&|<>|>\||<<<|[<>])/y;
const FILE_DESCRIPTOR_START = /^\d/;
const REDIRECTION_TARGET_END = /[\s;&|()<>]/;
const ASSIGNMENT_WORD = /^[A-Za-z_][A-Za-z0-9_]*(?:\[[^\]]*\])?\+?=/;
const DELIMITER_START = /^['"\\A-Za-z_]/;
const DELIMITER_QUOTING = /['"\\]/g;
const OPENERS_IN_COMMANDS = [
  ["$(", "substitution"],
  ["<(", "substitution"],
  [">(", "substitution"],
  ["=(", "substitution"],
  ["${", "parameter"],
  ["`", "backticks"],
  ['"', "double quotes"],
  ["(", "parentheses"],
];
const OPENERS_IN_TEXT = OPENERS_IN_COMMANDS.filter(([opener]) => ["$(", "${", "`", '"'].includes(opener));
const HERE_DOCUMENT_BODY = "here-document body";
const CONTEXTS_WITH_LITERAL_APOSTROPHES = new Set(["double quotes", HERE_DOCUMENT_BODY]);
const CONTEXT_CLOSERS = {
  substitution: ")",
  parentheses: ")",
  parameter: "}",
  backticks: "`",
  "double quotes": '"',
};
const COMMAND_CONTEXTS = new Set(["command", "substitution", "parentheses"]);
const BODY_CONTEXTS = new Set(["substitution", "backticks", "parentheses"]);
const CHARACTER_BEFORE_A_WORD = /[\s;&|()]/;
const CHARACTER_BEFORE_A_COMMENT = /[\s;&|()<>]/;
const LEADING_ASSIGNED_SUBSTITUTION = /(^|[;&|]\s*|\n\s*)[A-Za-z_][A-Za-z0-9_]*=\$\([^)]*\)\s+/g;
const CONTROL_OPERATORS = new Set(["&&", "||", ";", "|", "&"]);
const DURATION_OR_NUMBER = /^\d+(\.\d+)?[a-z]?$/;
const WORDS_THAT_PRECEDE_A_COMMAND = new Set([
  "if",
  "while",
  "until",
  "then",
  "do",
  "else",
  "elif",
  "time",
  "timeout",
  "xargs",
  "exec",
  "rtk",
  "proxy",
  "gtimeout",
  "noglob",
  "builtin",
  "coproc",
  "command",
  "env",
  "nice",
  "nohup",
  "sudo",
]);
const TIMEOUT_OPTIONS_WITH_A_WORD_VALUE = ["-s", "--signal"];
const PREFIX_OPTIONS_WITH_A_WORD_VALUE = {
  timeout: TIMEOUT_OPTIONS_WITH_A_WORD_VALUE,
  gtimeout: TIMEOUT_OPTIONS_WITH_A_WORD_VALUE,
  xargs: ["-I", "-J", "-d", "-a", "-E", "--delimiter", "--arg-file"],
  env: ["-u", "-C", "-P", "--unset", "--chdir"],
  exec: ["-a"],
  sudo: ["-u", "-g", "-h", "-p", "-D", "-U", "-r", "-t", "--user", "--group", "--host", "--prompt", "--chdir", "--other-user", "--role", "--type"],
};

function bareWord(token) {
  if (REDIRECTION_ALONE.test(token)) return null;
  return token
    .replace(SHELL_PUNCTUATION_BEFORE_A_WORD, "")
    .replace(REDIRECTION_AFTER_A_WORD, "")
    .replace(SHELL_PUNCTUATION_AFTER_A_WORD, "");
}

function precedesACommand(word) {
  return (
    word === null ||
    word === "" ||
    word.startsWith("-") ||
    WORDS_THAT_PRECEDE_A_COMMAND.has(word) ||
    DURATION_OR_NUMBER.test(word) ||
    ASSIGNMENT_WORD.test(word)
  );
}

function isAnOptionValue(words, position) {
  const wrapper = words.slice(0, position).findLast((word) => WORDS_THAT_PRECEDE_A_COMMAND.has(word));
  return (
    Object.hasOwn(PREFIX_OPTIONS_WITH_A_WORD_VALUE, wrapper ?? "") &&
    PREFIX_OPTIONS_WITH_A_WORD_VALUE[wrapper].includes(words[position - 1]) &&
    !isAnOptionValue(words, position - 1)
  );
}

function invocationOf(program, tokens) {
  const words = tokens.map(bareWord);
  const position = words.findIndex((word, index) => !precedesACommand(word) && !isAnOptionValue(words, index));
  if (position === -1 || basename(words[position]) !== program) return null;
  return [program, ...words.slice(position + 1).filter((word) => word !== null)];
}

export function simpleCommands(tokens) {
  const commands = [[]];
  for (const token of tokens) {
    if (CONTROL_OPERATORS.has(token)) {
      commands.push([]);
      continue;
    }
    commands[commands.length - 1].push(token);
    if (token.endsWith(";")) commands.push([]);
  }
  return commands;
}

export function invocationsOf(program, segments) {
  return segments
    .flatMap(simpleCommands)
    .map((tokens) => invocationOf(program, tokens))
    .filter((invocation) => invocation);
}

function opensSingleQuotedSpan(command, index) {
  return command[index] === "'" || command.startsWith("$'", index);
}

function singleQuotedSpanEnd(command, index) {
  if (command[index] === "'") return command.indexOf("'", index + 1);
  for (let position = index + 2; position < command.length; position += 1) {
    if (command[position] === "\\") position += 1;
    else if (command[position] === "'") return position;
  }
  return -1;
}

function singleQuotedSpanAsPlainQuotes(command, index, end) {
  if (command[index] === "'") return command.slice(index, end + 1);
  return `'${command.slice(index + 2, end).replace(ESCAPE_SEQUENCE, "")}'`;
}

function startsAComment(command, index, wordCharacterIndex) {
  if (command[index] !== "#" || wordCharacterIndex === index - 1) return false;
  return index === 0 || CHARACTER_BEFORE_A_COMMENT.test(command[index - 1]);
}

function hereDocumentAt(command, index) {
  if (command[index - 1] === "<") return null;
  HERE_DOCUMENT_OPERATOR.lastIndex = index;
  const match = HERE_DOCUMENT_OPERATOR.exec(command);
  if (!match || !DELIMITER_START.test(match[1])) return null;
  const delimiter = match[1].replace(DELIMITER_QUOTING, "");
  return { text: match[0], delimiter, expands: delimiter === match[1], stripsTabs: match[0].startsWith("<<-") };
}

function redirectionAt(command, index) {
  REDIRECTION_OPERATOR.lastIndex = index;
  const match = REDIRECTION_OPERATOR.exec(command);
  if (!match) return null;
  const startsAWord = index === 0 || CHARACTER_BEFORE_A_WORD.test(command[index - 1]);
  return FILE_DESCRIPTOR_START.test(match[0]) && !startsAWord ? null : match[0];
}

function hereDocumentBodies(command, start, documents) {
  const bodies = [];
  let position = start;
  for (const [number, document] of documents.entries()) {
    const bodyStart = position;
    let terminatorStart = position;
    let found = false;
    while (!found && position < command.length) {
      terminatorStart = position;
      const lineEnd = command.indexOf("\n", position);
      const line = command.slice(position, lineEnd === -1 ? command.length : lineEnd);
      position = lineEnd === -1 ? command.length : lineEnd + 1;
      found = (document.stripsTabs ? line.replace(LEADING_TABS, "") : line) === document.delimiter;
    }
    if (!found) return { end: position, bodies, missing: documents.slice(number) };
    bodies.push({ ...document, body: command.slice(bodyStart, position), content: command.slice(bodyStart, terminatorStart) });
  }
  return { end: position, bodies, missing: [] };
}

function openerAt(command, index, context) {
  const openers = COMMAND_CONTEXTS.has(context) ? OPENERS_IN_COMMANDS : OPENERS_IN_TEXT;
  const startsAWord = index === 0 || CHARACTER_BEFORE_A_WORD.test(command[index - 1]);
  return (
    openers.find(([opener]) => command.startsWith(opener, index) && (opener !== "=(" || startsAWord)) ?? null
  );
}

function apostropheIsLiteralIn(contexts, apostrophesQuoteInParameters) {
  if (apostrophesQuoteInParameters && contexts[contexts.length - 1] === "parameter") return false;
  return CONTEXTS_WITH_LITERAL_APOSTROPHES.has(contexts.findLast((context) => context !== "parameter"));
}

function shellStructure(command, outermostContext = "command", apostrophesQuoteInParameters = false) {
  let text = "";
  const substitutions = [];
  const contexts = [outermostContext];
  const delimiters = [];
  const hereDocuments = [];
  const arithmeticDepths = new Set();
  let bodyStart = -1;
  let wordCharacterIndex = null;
  let redirectionTarget = null;
  const emit = (piece) => {
    if (bodyStart === -1 && !redirectionTarget?.started && !contexts.includes("parameter")) text += piece;
  };
  for (let index = 0; index < command.length; index += 1) {
    const context = contexts[contexts.length - 1];
    const character = command[index];
    const opener = openerAt(command, index, context);
    if (redirectionTarget) {
      if (!redirectionTarget.started && (character === " " || character === "\t")) continue;
      redirectionTarget.started = true;
      if (contexts.length === redirectionTarget.depth && REDIRECTION_TARGET_END.test(character)) {
        redirectionTarget = null;
      }
    }
    if (character === "\\") {
      emit(command.slice(index, index + 2));
      wordCharacterIndex = index + 1;
      index += 1;
    } else if (character === CONTEXT_CLOSERS[context]) {
      arithmeticDepths.delete(contexts.length);
      contexts.pop();
      if (context !== "parentheses") wordCharacterIndex = index;
      if (BODY_CONTEXTS.has(context) && !contexts.some((open) => BODY_CONTEXTS.has(open))) {
        const body = command.slice(bodyStart, index);
        substitutions.push(context === "backticks" ? body.replace(ESCAPE_IN_BACKTICKS, "$1") : body);
        bodyStart = -1;
      }
      emit(character);
    } else if (opener) {
      emit(opener[0]);
      contexts.push(opener[1]);
      if (opener[1] === "parentheses" && command[index - 1] === "(") arithmeticDepths.add(contexts.length);
      if (BODY_CONTEXTS.has(opener[1]) && bodyStart === -1) bodyStart = index + opener[0].length;
      index += opener[0].length - 1;
    } else if (!apostropheIsLiteralIn(contexts, apostrophesQuoteInParameters) && opensSingleQuotedSpan(command, index)) {
      const end = singleQuotedSpanEnd(command, index);
      if (end === -1) {
        text += command.slice(index);
        break;
      }
      emit(singleQuotedSpanAsPlainQuotes(command, index, end));
      index = end;
    } else if (!COMMAND_CONTEXTS.has(context)) {
      emit(character);
    } else if (startsAComment(command, index, wordCharacterIndex)) {
      const lineEnd = command.indexOf("\n", index);
      index = (lineEnd === -1 ? command.length : lineEnd) - 1;
    } else {
      const hereDocument = hereDocumentAt(command, index);
      const redirection = hereDocument ? null : redirectionAt(command, index);
      if (hereDocument) {
        delimiters.push({ ...hereDocument, reported: arithmeticDepths.size === 0 });
        emit(hereDocument.text);
        index += hereDocument.text.length - 1;
      } else if (redirection) {
        emit(" ");
        redirectionTarget = { depth: contexts.length, started: false };
        index += redirection.length - 1;
      } else if (character === "\n" && delimiters.length > 0) {
        emit("\n");
        const documents = hereDocumentBodies(command, index + 1, delimiters.splice(0));
        for (const { delimiter, reported, content } of documents.bodies) {
          if (reported) hereDocuments.push({ delimiter, empty: content.trim() === "" });
        }
        for (const { delimiter, reported } of documents.missing) {
          if (reported) hereDocuments.push({ delimiter, unterminated: true });
        }
        if (documents.missing.length === 0) {
          for (const { expands, body } of documents.bodies) {
            if (!expands) continue;
            const inner = shellStructure(body, HERE_DOCUMENT_BODY, apostrophesQuoteInParameters);
            substitutions.push(...inner.substitutions);
            hereDocuments.push(...inner.hereDocuments);
          }
          index = documents.end - 1;
        }
      } else {
        emit(character);
      }
    }
  }
  if (bodyStart !== -1) substitutions.push(command.slice(bodyStart));
  for (const { delimiter, reported } of delimiters) {
    if (reported) hereDocuments.push({ delimiter, unterminated: true });
  }
  return { text, substitutions, hereDocuments };
}

function withoutLeadingAssignedSubstitutions(command) {
  return command.replace(LEADING_ASSIGNED_SUBSTITUTION, "$1");
}

function scansOf(command, apostrophesQuoteInParameters) {
  const { text, substitutions } = shellStructure(command, "command", apostrophesQuoteInParameters);
  const scansUnderTheSameReading = (inner) => scansOf(inner, apostrophesQuoteInParameters);
  return [
    unwrappedCommandSegments(withoutLeadingAssignedSubstitutions(text)),
    ...substitutions.flatMap(scansUnderTheSameReading),
    ...[...text.matchAll(SHELL_STRING_ARGUMENT)].flatMap(([, singleQuoted, doubleQuoted]) =>
      scansUnderTheSameReading(singleQuoted ?? doubleQuoted.replace(ESCAPE_IN_DOUBLE_QUOTES, "$1")),
    ),
  ];
}

export function shellReadings(command) {
  return [false, true].map((apostrophesQuoteInParameters) => scansOf(command, apostrophesQuoteInParameters));
}

// The here-documents of a command, each { delimiter, empty } when its terminator
// line comes, or { delimiter, unterminated: true } when it never does. An
// operator inside arithmetic (`$((1 << n))`, `((…))`) is a shift, not one.
export function hereDocumentsIn(command) {
  return shellStructure(command, "command", true).hereDocuments;
}

export function scansUnderEitherShellReading(command) {
  return [...scansOf(command, false), ...scansOf(command, true)];
}


export function commandReadings(command) {
  const readings = shellReadings(command);
  if (readings.some((scans) => scans.some((segments) => segments[UNWRAP_DEPTH_EXCEEDED]))) return null;
  return readings.map((scans) => scans.flat().flatMap(simpleCommands).filter((tokens) => tokens.length > 0));
}
