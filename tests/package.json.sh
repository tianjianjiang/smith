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

# §independent
if grep -q -e '\.claude' -e 'CLAUDE' -e 'hooks.json' "$MANIFEST"; then
  fail "package.json names a Claude Code folder, file or variable"
fi

echo "PASS: package.json"
