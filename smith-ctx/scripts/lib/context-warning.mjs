export const WARNING_PERCENT = 50;
export const MIDDLE_PERCENT = 55;
export const CRITICAL_PERCENT = 60;

// The band of a context usage given as a percentage of the context window:
// "none" below the warning, "warning-compact" from the warning on,
// "warning-compact-or-new" from the middle on, "critical" from the critical
// percentage on. A usage that is not known (null) is "none". Each harness
// words the advice in its own commands.
export function contextBand(percent) {
  if (typeof percent !== "number" || Number.isNaN(percent)) return "none";
  const whole = Math.floor(percent);
  if (whole >= CRITICAL_PERCENT) return "critical";
  if (whole >= MIDDLE_PERCENT) return "warning-compact-or-new";
  if (whole >= WARNING_PERCENT) return "warning-compact";
  return "none";
}
