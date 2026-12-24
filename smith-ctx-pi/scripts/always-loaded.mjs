import { alwaysLoadedFiles, alwaysLoadedText } from "../../smith-ctx/scripts/lib/always-loaded.mjs";

export default function alwaysLoaded(pi) {
  pi.on("before_agent_start", (event) => {
    const options = event.systemPromptOptions;
    options.sections = { ...options.sections, smith_always_loaded: alwaysLoadedFiles().map(alwaysLoadedText).join("\n") };
  });
}
