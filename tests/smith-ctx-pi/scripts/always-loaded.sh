#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
. "$ROOT/tools/test/helpers/pi-loader.sh"
EXTENSION="$ROOT/smith-ctx-pi/scripts/always-loaded.mjs"
fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/always-loaded.mjs does not exist"

# §pi-section: every always-loaded file is in one section of the system prompt, whole, and earlier sections stay
cd / || fail "cannot leave the repository folder"
ROOT="$ROOT" node --input-type=module -e "
  import { readFileSync } from 'node:fs';
  import register from '$EXTENSION';
  const root = process.env.ROOT;
  const handlers = {};
  register({ on: (name, handler) => { handlers[name] = handler; } });
  const event = { messageType: 'user', prompt: 'go', systemPrompt: '', systemPromptOptions: { sections: { other: 'kept' } } };
  const result = await handlers.before_agent_start(event, { hasUI: false });
  if (result !== undefined) throw new Error('the handler replaces the prompt or adds a message');
  const { other, smith_always_loaded: text } = event.systemPromptOptions.sections;
  if (other !== 'kept') throw new Error('an earlier section was dropped');
  const index = readFileSync(root + '/AGENTS.md', 'utf8');
  const named = index.match(/^\*\*Always loaded:\*\*.*\$/m)[0].match(/smith-[a-z-]+\/SKILL\.md/g);
  if (named.length === 0) throw new Error('no skill was read from AGENTS.md');
  for (const file of ['AGENTS.md', ...named]) {
    if (!text.includes(readFileSync(root + '/' + file, 'utf8'))) throw new Error(file + ' is not in the section whole');
  }
  await handlers.before_agent_start(event, { hasUI: false });
  if (event.systemPromptOptions.sections.smith_always_loaded !== text) throw new Error('a second run changes the section');
  let failure;
  try { await handlers.before_agent_start({}, { hasUI: false }); } catch (error) { failure = error; }
  if (!failure) throw new Error('a failure is hidden from pi');
  const bare = { messageType: 'user', systemPromptOptions: {} };
  await handlers.before_agent_start(bare, { hasUI: false });
  if (!bare.systemPromptOptions.sections?.smith_always_loaded) throw new Error('options without sections get none');
" || fail "the section is wrong"

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_' "$EXTENSION" "$ROOT/smith-ctx/scripts/lib/always-loaded.mjs" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION" before_agent_start; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: always-loaded.mjs (pi)$loaded"
