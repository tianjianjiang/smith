# Runs a `!` line of a SKILL.md the way Claude Code does: ${CLAUDE_SKILL_DIR} is
# replaced by the skill's folder, and the result runs as one shell command in
# the caller's folder. Fails when the line holds no ${CLAUDE_SKILL_DIR}.
# Usage: run_skill_line «line» «skill folder»
run_skill_line() {
  case "$1" in
    *'${CLAUDE_SKILL_DIR}'*) ;;
    *) echo "run_skill_line: the line does not use \${CLAUDE_SKILL_DIR}: $1" >&2; return 99 ;;
  esac
  resolved="$(printf '%s' "$1" | sed "s|\${CLAUDE_SKILL_DIR}|$2|g")"
  sh -c "$resolved"
}
