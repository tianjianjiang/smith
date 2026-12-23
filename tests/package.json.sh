#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/.." && pwd)"
. "$ROOT/tools/test/helpers/pi-loader.sh"
MANIFEST="$ROOT/package.json"
PATTERN="smith-ctx-pi/scripts/*.mjs"
fail() { echo "FAIL: $1"; exit 1; }
command -v jq > /dev/null 2>&1 || fail "jq is not on PATH"
command -v node > /dev/null 2>&1 || fail "node is not on PATH"
[ -f "$MANIFEST" ] || fail "package.json does not exist"

# §one-pattern
[ "$(jq -c '.pi.extensions' "$MANIFEST")" = "[\"$PATTERN\"]" ] || fail "pi.extensions must be the one entry $PATTERN, got $(jq -c '.pi.extensions' "$MANIFEST")"

# §minimal
[ "$(jq -c 'keys' "$MANIFEST")" = '["name","pi","private"]' ] || fail "package.json must hold only name, private and pi, got $(jq -c 'keys' "$MANIFEST")"

# Expands the pattern from a root, the way pi does (fs globSync from the package root).
expand() {
  node --input-type=module -e "
    import { globSync } from 'node:fs';
    for (const match of globSync(process.argv[1], { cwd: process.argv[2] }).sort()) console.log(match);
  " "$PATTERN" "$1"
}

# §matches-extensions
on_disk="$(cd "$ROOT" && ls smith-ctx-pi/scripts/*.mjs)"
expanded="$(expand "$ROOT")"
[ -n "$expanded" ] || fail "the pattern matches no file"
[ "$expanded" = "$on_disk" ] || fail "the pattern must match exactly the .mjs files of smith-ctx-pi/scripts: $expanded"
printf '%s\n' "$expanded" | grep -q '/lib/' && fail "the pattern must not match a file of lib/"

# §retired-file
SCRATCH="$(scratch_folder)" || fail "mktemp"
mkdir -p "$SCRATCH/copy/smith-ctx-pi/scripts"
cp "$ROOT"/smith-ctx-pi/scripts/*.mjs "$SCRATCH/copy/smith-ctx-pi/scripts/"
mv "$SCRATCH/copy/smith-ctx-pi/scripts/erase-guard.mjs" "$SCRATCH/erase-guard.mjs"
after="$(expand "$SCRATCH/copy")"
printf '%s\n' "$after" | grep -q 'erase-guard.mjs' && fail "a moved file must leave the expansion"
[ "$(printf '%s\n' "$after" | wc -l | tr -d ' ')" = "$(( $(printf '%s\n' "$expanded" | wc -l | tr -d ' ') - 1 ))" ] || fail "the other files must stay in the expansion"

# §loads-once
pi_package="$(pi_find_package)"; status=$?
case "$status" in
  0)
    mkdir -p "$SCRATCH/agent" "$SCRATCH/cwd"
    jq -n --arg root "$ROOT" '{ packages: [$root] }' > "$SCRATCH/agent/settings.json"
    out="$(cd "$SCRATCH/cwd" && node --input-type=module -e "
      import * as pi from '$pi_package';
      const agentDir = process.argv[1];
      const settingsManager = pi.SettingsManager.create(process.cwd(), agentDir);
      const loader = new pi.DefaultResourceLoader({ cwd: process.cwd(), agentDir, settingsManager });
      await loader.reload();
      const result = loader.getExtensions();
      console.log(JSON.stringify({ errors: result.errors.length, paths: result.extensions.map((loaded) => loaded.path) }));
    " "$SCRATCH/agent" 2>&1)" || fail "pi's loader crashed on the package: $out"
    [ "$(printf '%s' "$out" | jq '.errors')" = 0 ] || fail "pi reported an error loading the package: $out"
    loaded="$(printf '%s' "$out" | jq '.paths | length')"
    unique="$(printf '%s' "$out" | jq '.paths | unique | length')"
    [ "$loaded" = "$(printf '%s\n' "$expanded" | wc -l | tr -d ' ')" ] || fail "pi loaded $loaded extensions, the pattern matches $(printf '%s\n' "$expanded" | wc -l | tr -d ' '): $out"
    [ "$unique" = "$loaded" ] || fail "pi loaded an extension more than once: $out"
    ;;
  2) echo "SKIP: pi loads the package (no pi on PATH)" ;;
  *) fail "pi is on PATH and its package cannot be found: $pi_package" ;;
esac

# §skills-pattern
[ "$(jq -c '.pi.skills' "$MANIFEST")" = '["smith-*"]' ] || fail "pi.skills must be the one entry smith-*, got $(jq -c '.pi.skills' "$MANIFEST")"

# Skill folders of the root that the pattern must match, and their SKILL.md files.
folders="$(cd "$ROOT" && ls -d smith-*/ | sed 's|/$||' | LC_ALL=C sort)"
skill_files="$(cd "$ROOT" && ls smith-*/SKILL.md | LC_ALL=C sort)"
[ -n "$skill_files" ] || fail "the root holds no smith-*/SKILL.md"
[ "$(printf '%s\n' "$folders" | wc -l)" = "$(printf '%s\n' "$skill_files" | wc -l)" ] || fail "a smith-* folder of the root has no SKILL.md"

# §skills-match (pattern expansion; the collection by pi follows under §skills-load-once)
skills_expanded="$(node --input-type=module -e "
  import { globSync } from 'node:fs';
  for (const match of globSync('smith-*', { cwd: process.argv[1] }).sort()) console.log(match);
" "$ROOT")"
[ "$skills_expanded" = "$folders" ] || fail "the pattern smith-* must match exactly the smith-* folders of the root: $skills_expanded"

# Loads the skills of the settings in an agent folder with pi's own loader; prints one JSON line.
load_skills() {
  (cd "$SCRATCH/cwd" && node --input-type=module -e "
    import * as pi from '$pi_package';
    const agentDir = process.argv[1];
    const settingsManager = pi.SettingsManager.create(process.cwd(), agentDir);
    const loader = new pi.DefaultResourceLoader({ cwd: process.cwd(), agentDir, settingsManager });
    await loader.reload();
    const result = loader.getSkills();
    const mine = (path) => path.startsWith(process.argv[2] + '/');
    console.log(JSON.stringify({
      files: result.skills.filter((s) => mine(s.filePath)).map((s) => s.filePath.slice(process.argv[2].length + 1)),
      names: result.skills.filter((s) => mine(s.filePath)).map((s) => s.name),
      diagnostics: result.diagnostics.filter((d) => mine(d.path || '')).length,
    }));
  " "$1" "$2" 2>&1)
}

# §skills-load-once, §skills-double-listing, §gate-path
pi_package="$(pi_find_package)"; status=$?
case "$status" in
  0)
    out="$(load_skills "$SCRATCH/agent" "$ROOT")" || fail "pi's loader crashed on the package skills: $out"
    [ "$(printf '%s' "$out" | jq -r '.files | sort | join("\n")')" = "$skill_files" ] || fail "pi must offer exactly the smith-*/SKILL.md files of the root: $out"
    [ "$(printf '%s' "$out" | jq '.names | unique | length')" = "$(printf '%s' "$out" | jq '.names | length')" ] || fail "a skill name occurs twice: $out"
    [ "$(printf '%s' "$out" | jq -r '.names | sort | join("\n")')" = "$folders" ] || fail "the skill names must equal the folder names: $out"
    [ "$(printf '%s' "$out" | jq '.diagnostics')" = 0 ] || fail "pi reported a diagnostic for a skill of the package: $out"
    # the path pi lists for a skill is the absolute path of its SKILL.md under the checkout (the form a full read names)
    [ -f "$ROOT/$(printf '%s' "$out" | jq -r '.files[0]')" ] || fail "a listed skill file does not exist under the checkout: $out"
    # A scratch copy of the root, with a link to a skill folder of another repository, as a real checkout can hold.
    mkdir -p "$SCRATCH/other/foreign-skill" "$SCRATCH/copy-root" "$SCRATCH/agent-package" "$SCRATCH/agent-both"
    printf -- '---\nname: foreign-skill\ndescription: not from this repository\n---\n' > "$SCRATCH/other/foreign-skill/SKILL.md"
    cp "$MANIFEST" "$SCRATCH/copy-root/"
    for folder in $folders; do mkdir -p "$SCRATCH/copy-root/$folder"; cp "$ROOT/$folder/SKILL.md" "$SCRATCH/copy-root/$folder/"; done
    ln -s "$SCRATCH/other/foreign-skill" "$SCRATCH/copy-root/foreign-skill"
    # §skills-match: the link is not named smith-*, so the package does not offer it
    jq -n --arg root "$SCRATCH/copy-root" '{ packages: [$root] }' > "$SCRATCH/agent-package/settings.json"
    only="$(load_skills "$SCRATCH/agent-package" "$SCRATCH/copy-root")" || fail "pi's loader crashed on the scratch package: $only"
    [ "$(printf '%s' "$only" | jq -r '.files | sort | join("\n")')" = "$skill_files" ] || fail "the package must offer the smith-*/SKILL.md files and not a linked foreign skill: $only"
    # §skills-double-listing: the same root as package and as a skills entry (which also takes the link)
    jq -n --arg root "$SCRATCH/copy-root" '{ packages: [$root], skills: [$root] }' > "$SCRATCH/agent-both/settings.json"
    both="$(load_skills "$SCRATCH/agent-both" "$SCRATCH/copy-root")" || fail "pi's loader crashed on package plus skills entry: $both"
    [ "$(printf '%s' "$both" | jq '.files | unique | length')" = "$(printf '%s' "$both" | jq '.files | length')" ] || fail "a skill file is offered twice: $both"
    [ "$(printf '%s' "$both" | jq '.names | unique | length')" = "$(printf '%s' "$both" | jq '.names | length')" ] || fail "a skill name is offered twice: $both"
    missing="$(printf '%s\n' "$skill_files" | while read -r file; do printf '%s' "$both" | jq -e --arg f "$file" '.files | index($f)' > /dev/null || echo "$file"; done)"
    [ -z "$missing" ] || fail "package plus skills entry must still offer every smith-*/SKILL.md, missing: $missing"
    [ "$(printf '%s' "$both" | jq '.diagnostics')" = 0 ] || fail "package plus skills entry produced a diagnostic: $both"
    ;;
  2) echo "SKIP: pi offers the skills of the package (no pi on PATH)" ;;
  *) fail "pi is on PATH and its package cannot be found: $pi_package" ;;
esac

# §independent
if grep -q -e '\.claude' -e 'CLAUDE' -e 'hooks.json' "$MANIFEST"; then
  fail "package.json names a Claude Code folder, file or variable"
fi

echo "PASS: package.json"
