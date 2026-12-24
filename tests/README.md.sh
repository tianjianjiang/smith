#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/.." && pwd)"
FILE="${README_FILE:-$ROOT/README.md}"
fail() { echo "FAIL: $1"; exit 1; }
command -v node > /dev/null 2>&1 || fail "node is not on PATH"
[ -f "$FILE" ] || fail "README.md does not exist"

check_readme() {
  node --input-type=module - "$ROOT" "$1" << 'EOF'
import { readFileSync, readdirSync, existsSync } from "node:fs";
import { execFileSync } from "node:child_process";
const [root, file] = process.argv.slice(2);
const text = readFileSync(file, "utf8");
const lines = text.split("\n");
const failures = [];
const need = (id, ok, why) => { if (!ok) failures.push(`${id}: ${why}`); };

const section = (title, level = 2) => {
  const mark = "#".repeat(level) + " ";
  const start = lines.findIndex((l) => l.startsWith(mark) && l.slice(mark.length).startsWith(title));
  if (start < 0) return null;
  let end = lines.length;
  for (let i = start + 1; i < lines.length; i++) {
    if (/^#{1,6} /.test(lines[i]) && lines[i].indexOf(" ") <= level) { end = i; break; }
  }
  return lines.slice(start + 1, end).join("\n");
};
const rows = (body) => body.split("\n").filter((l) => l.startsWith("| ")).slice(1)
  .map((l) => l.slice(2, -2).split(" | "));
const headerOf = (body) => body.split("\n").find((l) => l.startsWith("| "));
const names = (s) => [...s.matchAll(/smith-[a-z0-9]+(?:-[a-z0-9]+)*/g)].map((m) => m[0]);

// §opening-quote
need("§opening-quote",
  lines[0] === "# Agent Smith" && lines[2] === "> There's no escaping reason, no denying purpose." &&
  lines[4] === "> — Agent Smith, *The Matrix Reloaded* (2003)",
  "lines 3 to 5 are not the quotation and its attribution");

// §description-opening
const paragraphEnd = lines.indexOf("", 6);
const description = lines.slice(6, paragraphEnd < 0 ? lines.length : paragraphEnd).join(" ");
need("§description-opening", description.length > 0 && description.length <= 160 &&
  (description.match(/[.!?](\s|$)/g) ?? []).length <= 2 && !/^[#>`|]/.test(description),
  `the paragraph from line 7 must be one or two plain sentences of at most 160 characters, got ${description.length}`);

// §commands-first
const firstHeading = lines.find((l) => l.startsWith("## "));
need("§commands-first", firstHeading === "## Commands", `the first section is "${firstHeading}"`);
const commands = section("Commands");
const folders = readdirSync(root).filter((d) => /^smith-/.test(d) && existsSync(`${root}/${d}/SKILL.md`)).sort();
const allFolders = readdirSync(root, { withFileTypes: true }).filter((e) => e.isDirectory() && /^smith-/.test(e.name)).map((e) => e.name).sort();
const commandSkills = folders.filter((d) => readFileSync(`${root}/${d}/SKILL.md`, "utf8").split("\n").some((l) => l.startsWith("# /smith-")));
const listedCommands = commands ? rows(commands).map((r) => r[1].replace(/`/g, "").slice(1)).sort() : [];
need("§commands-first", JSON.stringify(listedCommands) === JSON.stringify(commandSkills),
  `the command table lists ${listedCommands} but the skills with a command heading are ${commandSkills}`);

// §quick-start
const quick = section("Quick start");
for (const harness of ["Claude Code", "pi"]) {
  const part = quick && section(harness, 3);
  need("§quick-start", part && /Smoke test/.test(part), `the quick start of ${harness} has no smoke test`);
  need("§quick-start", part && /```shell/.test(part), `the quick start of ${harness} has no install line`);
}
const claudePart = quick ? section("Claude Code", 3) : "";
need("§quick-start-plugin", /claude plugin marketplace add/.test(claudePart) && /claude plugin install smith@smith/.test(claudePart),
  "the quick start of Claude Code does not install the plugin smith");
need("§quick-start-plugin", /claude plugin marketplace add tianjianjiang\/smith\n/.test(claudePart) && /pi install git:github\.com\/tianjianjiang\/smith\n/.test(section("pi", 3)),
  "the quick start does not install from GitHub");
need("§quick-start-plugin", !/ln -s|git clone/.test(quick),
  "the quick start links a file or clones the repository, which the plugin and the package make needless");
need("§quick-start-plugin", /\/smith:ship/.test(claudePart) && /`\/smith-ship` also/.test(claudePart),
  "the quick start of Claude Code does not show /smith:ship and say that /smith-ship also works");
need("§quick-start-plugin", !/\.claude\/skills/.test(quick),
  "the quick start links the checkout as the skills folder of Claude Code");

// §lifecycle-text
const beforeFirst = lines.slice(0, lines.indexOf("## Commands")).join("\n");
need("§lifecycle-text", /```text\n[\s\S]*DEFINE[\s\S]*SHIP[\s\S]*```\n\nThe diagram in words:/.test(beforeFirst),
  "the lifecycle diagram is not followed by a sentence that says the same");

// §skill-tables
const tables = section("Skills by stage");
const listed = [];
for (const row of tables ? tables.split("\n").filter((l) => l.startsWith("| ") && l.slice(2).split(" | ")[0].includes("smith-")) : []) {
  const [skill] = row.slice(2, -2).split(" | ");
  const name = names(skill)[0];
  listed.push(name);
  need("§skill-tables", skill === `[\`${name}\`](${name}/SKILL.md)`, `the link of ${name} is not its SKILL.md`);
  if (!allFolders.includes(name)) { need("§skill-tables", false, `${name} is not a skill folder`); continue; }
}
need("§skill-tables", JSON.stringify([...listed].sort()) === JSON.stringify(allFolders),
  `the tables name ${listed.filter((n, i) => listed.indexOf(n) !== i)} twice or miss ${allFolders.filter((f) => !listed.includes(f))}`);

// §always-loaded-table
const always = section("Always loaded", 3);
const agents = readFileSync(`${root}/AGENTS.md`, "utf8").split("\n").find((l) => l.startsWith("**Always loaded:**"));
need("§always-loaded-table", always && agents &&
  JSON.stringify([...new Set(names(always.split("\n").filter((l) => l.startsWith("| [")).join("\n")))].sort()) ===
  JSON.stringify([...new Set(names(agents))].sort()), "the always-loaded table differs from the list of AGENTS.md");

// §guard-limits
const guards = section("Guards");
const guardHeader = guards ? headerOf(guards) : "";
need("§guard-limits", /\| Blocks \| Does not block \|/.test(guardHeader), "the guard table has no columns Blocks and Does not block");
const references = ["smith-ctx-claude", "smith-git", "smith-standards", "smith-serena"]
  .map((s) => readFileSync(`${root}/${s}/references/HOOKS.md`, "utf8")).join("\n");
for (const row of guards ? rows(guards) : []) {
  const guard = row[0].replace(/`/g, "");
  need("§guard-limits", new RegExp(`\\| \`${guard}\\.(mjs|sh)`).test(references), `${guard} has no row in a HOOKS.md reference`);
  need("§guard-limits", row[2].length > 0, `${guard} states no limit`);
}

// §harness-limits
const harness = section("Harness support");
need("§harness-limits", harness && /\| Limits \|/.test(headerOf(harness)) &&
  rows(harness).map((r) => r[0]).join() === "Claude Code,pi", "the harness table needs a Limits column and the rows Claude Code and pi");

// §troubleshooting
need("§troubleshooting", section("When something goes wrong") !== null, "no section 'When something goes wrong'");

// §outline-by-github
need("§outline-by-github", !/\]\(#/.test(text) && !lines.some((l) => /^#{1,6} .*contents/i.test(l)),
  "the README links to an anchor of itself or has a table of contents");

// §headings-plain
const emojiHeading = lines.find((l) => /^#{1,6} /.test(l) && /\p{Extended_Pictographic}/u.test(l));
need("§headings-plain", !emojiHeading, `a heading holds an emoji: ${emojiHeading}`);

// §images-alt
need("§images-alt", !/!\[\]\(/.test(text) && ![...text.matchAll(/<img\b[^>]*>/gi)].some((m) => !/\balt="[^"]+"/.test(m[0])),
  "an image has no text alternative");

// §no-local-folders and §links-resolve
const paths = [...new Set([...text.matchAll(/`([a-z.][A-Za-z0-9_./-]*\/[A-Za-z0-9_./-]*)`/g)].map((m) => m[1]))];
for (const p of paths) {
  need("§links-resolve", existsSync(`${root}/${p}`), `${p} does not exist`);
  let ignored = false;
  try { execFileSync("git", ["-C", root, "check-ignore", "-q", p]); ignored = true; } catch { ignored = false; }
  need("§no-local-folders", !ignored && !/^\.(git|serena|trash)\//.test(p), `${p} is local to a checkout`);
}

// §no-hook-table
need("§no-hook-table", !/\.mjs/.test(text) && !/\| Hook \|/.test(text), "the README holds a hook table");

// §no-skill-count and §no-platform-list
need("§no-skill-count", !/[0-9]+\+? +([a-z]+ +){0,2}(skills|total|tools)/i.test(text), "a number stands before skills, total or tools");
need("§no-platform-list", !/Platform Compatibility|Kiro|Cursor|Antigravity/i.test(text), "a tool list or an unsupported tool is named");

// §retired-apart
need("§retired-apart", lines.filter((l) => l.includes(".deprecated/")).length === 1 &&
  readdirSync(`${root}/.deprecated`).filter((d) => d.startsWith("smith-")).every((d) => !text.includes(`${d}/`) && !text.includes(`\`${d}\``)),
  "retired skills are in the tables, or the README does not name .deprecated/ on exactly one line");

// §no-reader-kind
need("§no-reader-kind", !/\b(humans?|machines?)\b/i.test(text), "the README says whether the reader is a person or a program");

console.log(failures[0] ?? "");
EOF
}

# §each-requirement: the README of the repository meets every requirement
first="$(check_readme "$FILE")" || fail "the checks could not run"
[ -z "$first" ] || fail "$first"

# §checks-bite: each check fails on a README that breaks it
SCRATCH="$(scratch_folder)" || fail "mktemp"
bites() {
  sed -e "$3" "$FILE" > "$SCRATCH/README.md"
  got="$(check_readme "$SCRATCH/README.md")"
  case "$got" in "$2"*) ;; *) fail "$1: expected a failure of $2, got: ${got:-none}" ;; esac
}
bites "a second quote" "§opening-quote" 's/^> There.s no escaping.*/> Something else./'
bites "a table of contents link" "§outline-by-github" 's/^## Comparison$/## Comparison\n\n[top](#agent-smith)/'
bites "an emoji heading" "§headings-plain" 's/^## Principles$/## Principles 🚀/'
bites "an image without alt" "§images-alt" 's/^## License$/## License\n\n![](x.png)/'
bites "a skill listed twice" "§skill-tables" 's/^| \[`smith-xml`\].*$/&\n&/'

bites "a long paragraph" "§description-opening" '7s/$/\nAnd more text that runs the paragraph past one hundred and sixty characters whatever the opening says, again and again and again./'
bites "a duplicate row in another format" "§skill-tables" 's/^| \[`smith-xml`\].*$/&\n| smith-xml | x | y |/'
bites "a second deprecated line" "§retired-apart" 's/^## License$/## License\n\nSee .deprecated\/ again./'
bites "a count of skills" "§no-skill-count" 's/^## License$/## License\n\nThere are 12 skills./'
bites "a hook table" "§no-hook-table" 's/^## License$/## License\n\n| Hook | Event |\n|---|---|/'
bites "a wrong link" "§skill-tables" 's#(smith-xml/SKILL.md)#(smith-xml/README.md)#'
bites "a retired skill" "§retired-apart" 's|^### Define$|### Define\n\nsmith-ralph/|'
bites "an unsupported tool" "§no-platform-list" 's/^## License$/## License\n\nWorks with Cursor./'
echo "PASS: README.md"
