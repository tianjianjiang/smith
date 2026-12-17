import { homedir } from "node:os";

const WRITE_VERB = /(^|\s|\|)(>>?|cp|mv|tee|dd|install|rsync)\b|>>?\s*['"]?\S/;
const COMMAND_TOKEN_SEPARATORS = /[\s'";|&()<>]+/;

// The prefixes under which a written file is deleted without warning, for a
// file written by a tool (absolute prefixes) and for a command (the same plus
// the spellings a shell accepts). `extra` lists absolute prefixes a harness
// adds, each with a trailing slash; `extraShell` the shell spellings of them.
export function volatilePrefixes({ extra = [], extraShell = [] } = {}) {
  const write = ["/tmp/", "/private/tmp/", `${homedir()}/Downloads/`, ...extra];
  const command = [...write, "~/Downloads/", "$HOME/Downloads/", "${HOME}/Downloads/", ...extraShell];
  return { write, command };
}

function startsWithAny(value, prefixes) {
  return prefixes.some((prefix) => value.startsWith(prefix));
}

function volatileTargetsInCommand(command, prefixes) {
  if (!WRITE_VERB.test(command)) return [];
  const targets = [];
  for (const token of command.split(COMMAND_TOKEN_SEPARATORS)) {
    if (token && startsWithAny(token, prefixes)) targets.push(token);
  }
  return targets;
}

// Adds to `found` (a Set) the volatile targets of one write: `{ file }` for a
// file a tool wrote, `{ command }` for a shell command.
export function collectVolatileWrite(write, prefixes, found) {
  if (typeof write.file === "string" && startsWithAny(write.file, prefixes.write)) {
    found.add(write.file);
  } else if (typeof write.command === "string") {
    for (const target of volatileTargetsInCommand(write.command, prefixes.command)) found.add(target);
  }
}

// The advisory. `labels` names the prefixes as the harness spells them;
// `closing` ends the last sentence, as the harness words it.
export function volatileMessage(found, labels, closing) {
  return (
    `volatile-artifact-guard: this session wrote ${found.size} file(s) ` +
    `under volatile prefixes (${labels}): ` +
    `${[...found].join(", ")}. These are deleted without warning. Move ` +
    `anything durable to a persistent path${closing}`
  );
}
