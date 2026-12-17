import { expectedAttributionWithEnv } from "../../smith-style/scripts/lib/attribution.mjs";
import { judgeAttributionCommand, judgeAttributionTool } from "../../smith-style/scripts/lib/attribution-check.mjs";
import { bashCommand, guardExtension } from "./lib/guard.mjs";

// Pi gives the model to the shell it runs in PI_MODEL and PI_PROVIDER; the
// guard gives the same to its own model source, from the model of the session,
// and asks that source alone.
const PI_MODEL_SOURCE = "smith-ctx-pi/scripts/attribution-model-source.sh";

// Without a model in the session the variables are emptied, so that a model
// the pi process inherited cannot stand for the session's.
function modelEnvironment(ctx) {
  return {
    PI_MODEL: ctx.model?.id ?? "",
    PI_PROVIDER: ctx.model?.provider ?? "",
  };
}

function judge(event, ctx) {
  const expectedFor = () => expectedAttributionWithEnv(modelEnvironment(ctx), PI_MODEL_SOURCE);
  const command = bashCommand(event);
  if (command !== null) return judgeAttributionCommand(command, expectedFor);
  if (event.toolName === "bash") return null;
  return judgeAttributionTool(event.toolName, event.input, expectedFor);
}

export default guardExtension({ name: "attribution-guard", judge });
