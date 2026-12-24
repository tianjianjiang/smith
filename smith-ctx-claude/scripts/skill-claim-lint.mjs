#!/usr/bin/env node
import { readHookInput } from "../../smith-git/scripts/lib/hook-utils.mjs";
import { judgeSkillClaims, listed } from "../../smith-skills/scripts/lib/skill-claims.mjs";
import { folderOfCall } from "./lib/skill-name.mjs";
import { READING_IS_NOT_LOADING, skillsAvailableInSession } from "./lib/skills-invoked.mjs";

function refusal(unloaded) {
  const several = unloaded.length > 1;
  return (
    `skill-claim-lint: the last message says "using ${listed(unloaded)}" but ` +
    `${several ? "those skills were" : "that skill was"} not loaded in this session. ` +
    `Load ${several ? "them" : "it"} with the Skill tool and act on what ` +
    `${several ? "they direct" : "it directs"}, or take the claim back. ` +
    READING_IS_NOT_LOADING
  );
}

function advisory(unloaded) {
  return (
    `skill-claim-lint: the last message says "using ${listed(unloaded)}", which no Skill ` +
    `call in this session loaded. If that names a skill, load it with the Skill tool.`
  );
}

async function main() {
  const input = readHookInput();
  if (!input || typeof input !== "object") return;
  if (input.stop_hook_active === true) return;

  if (typeof input.transcript_path !== "string") return;

  const available = await skillsAvailableInSession(input.transcript_path);
  const claims = judgeSkillClaims(input.last_assistant_message, available, folderOfCall);
  if (!claims) return;

  const decision =
    claims.known.length > 0
      ? { decision: "block", reason: refusal(claims.known) }
      : { systemMessage: advisory(claims.unloaded) };
  process.stdout.write(JSON.stringify(decision) + "\n");
}

main().catch(() => {});
