#!/bin/bash
#
# write-reload-flag.sh - Bridge /smith-checkpoint into the post-/clear auto-reload pipeline.
#
# /smith-checkpoint (a neutral, cross-platform skill) writes durable state to the
# memory backends but does NOT know about Claude Code's hook machinery. This script
# is the Claude-Code-specific bridge: it drops a `.pending-memory-restore-<unique id>`
# flag that the SessionStart:clear hook (on-session-clear.sh) reads to inject a
# memory-restore directive on the next /clear.
#
# Deliberately a SEPARATE file from the plan pipeline's `.pending-reload-<CWD_KEY>`:
# that flag is owned by the plan hooks (enforce-clear.sh writes it on every
# high-context Stop; inject-plan.sh deletes it on the next prompt), so overloading
# it with a non-plan meaning would let those hooks clobber/consume the checkpoint's
# intent. A distinct filename keeps the two lifecycles from colliding — the plan
# hooks never touch this file.
#
# Discovery is BY CONTENT, not by filename: the flag's key is merely unique
# (timestamp + PID). on-session-clear.sh scans all `.pending-memory-restore-*`
# files and matches line 3 (cwd) against its own hook-input cwd.
#
# Line 5 carries session_key(CLAUDE_PID:CWD) so the reader can tell WHOSE
# checkpoint a cwd match found, hashed over the RESOLVED path so one directory has
# one key under every spelling. Empty when no PPID source is available, which
# selects the old cwd-only rule. See references/HOOKS.md, "Line 5 says WHOSE
# checkpoint it is".
#
# Scope: local machine only. The flag lives under ~/.claude/plans and is unreachable
# from a fresh-clone cloud run (/schedule, /code-review ultra, web). Those surfaces
# resume only from committed repo state — see smith-checkpoint/SKILL.md.
#
# Usage: write-reload-flag.sh ["<checkpoint label>"] ["<session_id>"]
#   $1 - optional short checkpoint label (line 4; names the checkpoint in the restore
#        directive). Newlines are stripped so they cannot shift the line schema, and
#        tabs with them: the reader separates its candidate rows with 0x1F rather than
#        a tab because bash treats tab as IFS WHITESPACE, so `IFS=$'\t' read` merges
#        adjacent tabs and shifts every later field left. That makes the stripping no
#        longer load-bearing, but a tab in a label still buys nothing.
#   $2 - optional session id (line 1, informational; defaults to "smith-checkpoint").
#
# Exit status: 0 and prints "Wrote reload flag" only after the flag is persisted;
# non-zero with a stderr error if the directory or the write failed. Exit 0 proves
# only that the flag was WRITTEN — never claim auto-reload is armed from it; only
# a live /clear that shows the restore directive proves the read side.
#

source "$(dirname "$0")/lib-plan.sh"

# Strip newlines so a multi-line arg cannot shift the line schema readers depend on.
# Tabs go too. The reader's row separator is 0x1F rather than a tab — bash treats tab
# as IFS whitespace, so adjacent tabs merge and every later field shifts left — which
# makes this no longer load-bearing, but a tab in a label only ever misaligns what
# prints it.
LABEL=${1//$'\n'/ }
LABEL=${LABEL//$'\t'/ }
SESSION_ID=${2:-smith-checkpoint}
SESSION_ID=${SESSION_ID//$'\n'/ }

CWD="${PWD:-$(pwd)}"
# Reject a cwd containing a newline outright: replacing it would alias distinct
# paths AND a raw newline would shift the readers' sed -n 'Np' line schema.
if [[ "$CWD" == *$'\n'* ]]; then
    echo "Error: CWD containing a newline is unsupported: cannot write reload flag" >&2
    exit 1
fi

SESSION_PPID="${_SMITH_PPID:-${CLAUDE_PID:-}}"
CWD_PHYS=$(cd -- "$CWD" 2>/dev/null && pwd -P) || CWD_PHYS=""
[[ -n "$CWD_PHYS" ]] || CWD_PHYS="$CWD"
SESSION_KEY=""
if [[ "$SESSION_PPID" =~ ^[0-9]+$ ]]; then
    SESSION_KEY=$(session_key "$SESSION_PPID" "$CWD_PHYS") || SESSION_KEY=""
fi

# Unique key: readable timestamp + this script's PID. Uniqueness is all that is
# required — the reader never recomputes this (see header).
FLAG_KEY="$(date +%Y%m%dT%H%M%S)-$$"
FLAG_FILE="${PLANS_DIR}/.pending-memory-restore-${FLAG_KEY}"

if ! mkdir -p "$PLANS_DIR" 2>/dev/null; then
    echo "Error: cannot create plans directory: $PLANS_DIR" >&2
    exit 1
fi

# Write to a temp file in the same dir, then atomically rename into place, so
# on-session-clear.sh never reads a half-written flag. The temp name must NOT
# match the `.pending-memory-restore-*` scan glob, or a crashed run's leftover
# could be picked up as a candidate. 5-line schema: session id, ISO-8601
# timestamp, cwd, label, session key.
TMP=$(mktemp "${PLANS_DIR}/.mr-tmp.XXXXXX") || {
    echo "Error: cannot create temp file in $PLANS_DIR" >&2
    exit 1
}
if ! printf '%s\n%s\n%s\n%s\n%s\n' \
        "$SESSION_ID" \
        "$(date +%Y-%m-%dT%H:%M:%S%z)" \
        "$CWD" \
        "$LABEL" \
        "$SESSION_KEY" > "$TMP" || ! mv -f "$TMP" "$FLAG_FILE"; then
    echo "Error: cannot write reload flag: $FLAG_FILE" >&2
    [[ -e "$TMP" ]] && mv -- "$TMP" "$(temp_parent="${TMPDIR:-/tmp}"; mktemp -d "${temp_parent%/}/tmp.XXXXXXXX" 2>/dev/null)" 2>/dev/null
    exit 1
fi

echo "Wrote reload flag: ${FLAG_FILE}"
if [[ -n "$SESSION_KEY" ]]; then
    echo "Discovery: by session key (line 5) at ${CWD}${LABEL:+  (label: ${LABEL})}"
else
    echo "Discovery: by cwd match only, no session key (line 3 = ${CWD})${LABEL:+  (label: ${LABEL})}"
fi
