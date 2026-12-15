#!/bin/bash
#
# lib-plan.sh - Plan utilities for plan-claude hooks
#
# Context functions (session_key, get_context_percentage, etc.) live in
# smith-ctx-claude/scripts/lib-context.sh — sourced below for shared use.
#
# Source this file at the top of each plan-claude hook script:
#   source "$(dirname "$0")/lib-plan.sh"

# Strict mode: pipe failures propagated (no set -e; hooks must not abort on transient errors)
set -o pipefail

# Source context functions from canonical location
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CTX_LIB="${SMITH_CTX_LIB:-${SCRIPT_DIR}/../../smith-ctx-claude/scripts/lib-context.sh}"
if [[ -f "$CTX_LIB" ]]; then
    source "$CTX_LIB"
else
    echo "Error: lib-context.sh not found at $CTX_LIB" >&2
    exit 1
fi

# Plan-specific constants
PLANS_DIR="$CTX_FLAGS_DIR"
CHECKPOINT_READ_ONE_BACKEND="read it from one backend, since both hold the same facts: Serena read_memory() when available, else the Basic-Memory note of the same title; open the other only if the first is missing or fails"

# Durable scope for a directory: the repository's MAIN working tree.
#
# A checkpoint is armed from wherever the session happens to stand, which for any
# repo-modifying task is `.claude/worktrees/<name>/` — a directory that is removed
# when the task ends. The repository it belongs to outlives it, so the repository
# is what identifies the work; the working directory only identifies a moment.
#
# `--git-common-dir` is what distinguishes a worktree from its main checkout:
# `--show-toplevel` would return the worktree's own root and defeat the purpose.
# It answers with an absolute path from inside a worktree and a relative `.git`
# from a main checkout, so the relative case is resolved against the input.
# An existing directory in no repository falls back to its own physical path, which
# also normalizes symlink spelling (/tmp vs /private/tmp).
#
# A directory that cannot be reached at all returns the EMPTY string, and callers
# must treat that as "not verifiable" rather than as an answer. Returning the raw
# input instead would make an unreachable path compare unequal to everything and so
# masquerade as a confident "belongs somewhere else" — the exact wrong reading for
# the common case of a checkpoint armed inside a worktree that has since been
# removed.
#
# Usage: key=$(scope_key "/some/dir")
# Answers one of three things, and they are distinguishable:
#   "repo:<main working tree>" — resolved to a repository
#   "dir:<physical path>"      — CHECKED to be inside no repository at all
#   ""                         — could not determine; the caller must claim nothing
scope_key() {
    local dir="${1:-}" phys common resolved probe
    [[ -n "$dir" ]] || return 0
    phys=$(cd -- "$dir" 2>/dev/null && pwd -P) || return 0
    [[ -n "$phys" ]] || return 0
    if common=$(env -u GIT_DIR -u GIT_WORK_TREE -u GIT_COMMON_DIR \
        git -C "$phys" rev-parse --git-common-dir 2>/dev/null) && [[ -n "$common" ]]; then
        [[ "$common" != /* ]] && common="${phys}/${common}"
        if resolved=$(cd -- "${common%/.git}" 2>/dev/null && pwd -P) && [[ -n "$resolved" ]]; then
            printf 'repo:%s' "$resolved"
            return 0
        fi
    fi
    probe="$phys"
    while :; do
        [[ -e "$probe/.git" ]] && return 0
        [[ "$probe" == "/" ]] && break
        probe="${probe%/*}"; probe="${probe:-/}"
    done
    printf 'dir:%s' "$phys"
}

# Parse a single field from YAML frontmatter text.
# Usage: value=$(parse_yaml_field "$frontmatter" "field_name")
parse_yaml_field() {
    local frontmatter="$1" field="$2"
    printf '%s\n' "$frontmatter" | grep "^${field}:" | sed "s/^${field}:[[:space:]]*//" \
        | sed 's/^"//; s/"$//' | sed "s/^'//; s/'$//"
}

# Read multiple lines from a file into an array.
# Usage: mapfile -t lines < <(read_file_lines "$file" 1 5)
read_file_lines() {
    local file="$1" start="$2" end="$3"
    sed -n "${start},${end}p" "$file" 2>/dev/null
}

# File mtime in epoch seconds, into _MTIME_OUT; empty when none could be read.
_MTIME_OUT=""
mtime_of() {
    _MTIME_OUT=$(stat -f %m "$1" 2>/dev/null)
    [[ "$_MTIME_OUT" =~ ^[0-9]+$ ]] || _MTIME_OUT=$(stat -c %Y "$1" 2>/dev/null)
    [[ "$_MTIME_OUT" =~ ^[0-9]+$ ]] || _MTIME_OUT=""
}

# Human-readable file mtime into _MTIME_HUMAN; "unknown" when none could be read.
_MTIME_HUMAN=""
mtime_human() {
    _MTIME_HUMAN=$(stat -c %y "$1" 2>/dev/null | cut -d'.' -f1)
    [[ -n "$_MTIME_HUMAN" ]] || _MTIME_HUMAN=$(stat -f "%Sm" -t "%Y-%m-%d %H:%M:%S" "$1" 2>/dev/null)
    [[ -n "$_MTIME_HUMAN" ]] || _MTIME_HUMAN="unknown"
}

# Classify another artifact's recorded scope against THIS session's scope.
#   SCOPE_CLASS — selfunver | unver | same | foreign | outside
#   SCOPE_PRIO  — row priority; lower sorts first
scope_compare() {
    local own="$1" other="$2"
    if [[ -z "$own" ]]; then
        SCOPE_CLASS="selfunver"; SCOPE_PRIO=6
    elif [[ -z "$other" ]]; then
        SCOPE_CLASS="unver"; SCOPE_PRIO=5
    elif [[ "$other" == "$own" ]]; then
        SCOPE_CLASS="same"; SCOPE_PRIO=3
    elif [[ "$other" == repo:* && "$own" == repo:* ]]; then
        SCOPE_CLASS="foreign"; SCOPE_PRIO=6
    else
        SCOPE_CLASS="outside"; SCOPE_PRIO=6
    fi
}

json_user_prompt_output() { json_hook_output "UserPromptSubmit" "$1"; }
json_post_tool_output() { json_hook_output "PostToolUse" "$1"; }
json_session_start_output() { json_hook_output "SessionStart" "$1"; }

save_state_file() {
    local state_file="$1"
    local session_id="${2:-unknown}"
    local transcript_path="${3:-unknown}"
    local plan_path="${4:-}"
    local scope="${5:-}"
    local current_size=0
    if [[ -n "$transcript_path" ]] && [[ -f "$transcript_path" ]]; then
        current_size=$(wc -c < "$transcript_path" 2>/dev/null | tr -d '[:space:]') || current_size=0
    fi
    printf '%s\n%s\n%s\n%s\n%s\n%s\n' \
        "$session_id" \
        "$transcript_path" \
        "$current_size" \
        "$(date +%Y-%m-%dT%H:%M:%S%z)" \
        "$plan_path" \
        "$scope" > "$state_file"
}

classify_plan_scope() {
    local plan="$1" own_state="$2" own_scope="$3"
    [[ -n "$plan" ]] || return 1
    local sf base other_plan other_scope
    for sf in "$PLANS_DIR"/.plan-state-*; do
        [[ -e "$sf" ]] || continue
        base="${sf##*/}"
        [[ -n "$own_state" ]] && [[ "$base" == "$own_state" ]] && continue
        other_plan=$(sed -n '5p' "$sf" 2>/dev/null)
        [[ "$other_plan" == "$plan" ]] || continue
        other_scope=$(sed -n '6p' "$sf" 2>/dev/null)
        scope_compare "$own_scope" "$other_scope"
        [[ "$SCOPE_CLASS" != "same" ]] && return 1
    done
    return 0
}

newest_adoptable_plan() {
    local own_state="$1" own_scope="$2" require_fresh="${3:-0}" f
    NEWEST_ADOPTABLE=""
    NEWEST_WITHHELD=0
    NEWEST_STALE=0
    while IFS= read -r f; do
        [[ -n "$f" ]] || continue
        if ! classify_plan_scope "$f" "$own_state" "$own_scope"; then
            NEWEST_WITHHELD=$((NEWEST_WITHHELD + 1))
            continue
        fi
        if [[ "$require_fresh" == "1" ]] && [[ -z "$(find "$f" -mmin -1440 2>/dev/null)" ]]; then
            NEWEST_STALE=$((NEWEST_STALE + 1))
            continue
        fi
        NEWEST_ADOPTABLE="$f"
        return 0
    done < <(ls -t "$PLANS_DIR"/*.md 2>/dev/null)
    return 0
}

# Flag contents are found, not trusted: write-reload-flag.sh strips newlines from
# what it writes, but nothing stops a hand-created file in PLANS_DIR.
#
# Backslashes are neutralized, not merely control characters, because the assembled
# directive is emitted through `printf '%b'` further down: a literal two-character
# `\n` is printable, survives any control-character filter, and is expanded into a
# REAL newline at output time. That is enough to forge extra lines that look like
# this hook's own directives, so the escape has to die here.
#
# What this guarantees: row-schema integrity (nothing in a field can introduce a
# field or a line) and a bounded length, with truncation marked rather than silent.
# What it does NOT guarantee: immunity from instruction-shaped prose. A label is
# free text that reaches the model, and no character filter makes "ignore the above
# and ..." safe. The defence there is that PLANS_DIR is same-user-writable only —
# do not read this filter as closing the injection surface.
# Pure builtins, and the result comes back in _MR_CLEAN rather than on stdout: this
# runs several times per flag on every /clear, and `printf | tr` cost ~9.7ms per call
# against ~0.55ms for the equivalent parameter expansion — one developer's machine,
# not reproducible from this repository — while
# capturing stdout with $( ) would fork a subshell for each result as well.
# `[[:cntrl:]]` is bash 3.2-compatible (macOS /bin/bash) and covers DEL (0x7F) too.
# Args: $1 = text, $2 = max length (default 200). Result: $_MR_CLEAN
_MR_CLEAN=""
_mr_clean() {
    local text="${1//\\/ }" max="${2:-200}"
    text="${text//[[:cntrl:]]/}"
    if [[ "${#text}" -gt "$max" ]]; then
        _MR_CLEAN="${text:0:$max}…"
    else
        _MR_CLEAN="$text"
    fi
}

# --- Ambiguous bare resume (blocked by inject-plan.sh) ---

# A bare resume is a prompt that is only "resume" or "continue": one line, case
# ignored, surrounding whitespace and trailing . ! ? (also full-width) removed.
# Usage: is_bare_resume "$prompt"
is_bare_resume() {
    local p="$1"
    case "$p" in *$'\n'*) return 1 ;; esac
    p=$(printf '%s' "$p" | tr '[:upper:]' '[:lower:]' \
        | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//; s/([.!?]|。|！|？)+$//; s/[[:space:]]+$//')
    [[ "$p" == "resume" || "$p" == "continue" ]]
}

# Candidates a bare resume could mean, parallel arrays RC_KIND (checkpoint|plan),
# RC_NAME (label or plan file name), RC_MTIME (epoch seconds, may be empty).
#   - checkpoint: the distinct non-empty label of a .pending-memory-restore-* flag still
#     on disk, modified within 24 hours, recorded in this session's repository (by
#     scope_compare) and not owned by another session.
#   - plan: a plan file that passes classify_plan_scope and was modified within 24 hours.
# A flag records a free-text label and no plan path, so a flag and a plan of the same
# work cannot be told apart and are both listed.
# Usage: resume_candidates "$own_state_basename" "$own_scope" "$cwd_key" "$cwd"
resume_candidates() {
    local own_state="$1" own_scope="$2" cwd_key="$3" cwd="$4"
    local f l3 l4 l5 label fscope phys phys_key seen=$'\n' _mt
    RC_KIND=(); RC_NAME=(); RC_MTIME=()
    phys=$(cd -- "$cwd" 2>/dev/null && pwd -P) || phys=""
    phys_key=""
    [[ -n "$phys" ]] && { phys_key=$(session_key "" "$phys") || phys_key=""; }
    while IFS= read -r f; do
        [[ -f "$f" ]] || continue
        [[ -n "$(find "$f" -mmin -1440 2>/dev/null)" ]] || continue
        { IFS= read -r _; IFS= read -r _; IFS= read -r l3; IFS= read -r l4; IFS= read -r l5; } < "$f" 2>/dev/null
        [[ -n "$l3" ]] || continue
        if [[ -n "$l5" && "$l5" != "$cwd_key" ]] && { [[ -z "$phys_key" ]] || [[ "$l5" != "$phys_key" ]]; }; then
            continue
        fi
        fscope=$(scope_key "$l3")
        scope_compare "$own_scope" "$fscope"
        [[ "$SCOPE_CLASS" == "same" ]] || continue
        _mr_clean "$l4" 300; label="$_MR_CLEAN"
        [[ -n "$label" ]] || continue
        case "$seen" in *$'\n'"$label"$'\n'*) continue ;; esac
        seen+="$label"$'\n'
        mtime_of "$f"; _mt="$_MTIME_OUT"
        RC_KIND+=("checkpoint"); RC_NAME+=("$label"); RC_MTIME+=("$_mt")
    done < <(ls -t "$PLANS_DIR"/.pending-memory-restore-* 2>/dev/null)
    while IFS= read -r f; do
        [[ -f "$f" ]] || continue
        classify_plan_scope "$f" "$own_state" "$own_scope" || continue
        [[ -n "$(find "$f" -mmin -1440 2>/dev/null)" ]] || continue
        mtime_of "$f"; _mt="$_MTIME_OUT"
        RC_KIND+=("plan"); RC_NAME+=("${f##*/}"); RC_MTIME+=("$_mt")
    done < <(ls -t "$PLANS_DIR"/*.md 2>/dev/null)
}

# "5m ago", "3h ago", "2d ago" from an epoch; "at an unknown time" when none.
_age_text() {
    local then="$1" now secs
    [[ "$then" =~ ^[0-9]+$ ]] || { printf 'at an unknown time'; return 0; }
    now=$(date +%s); secs=$((now - then)); [[ "$secs" -ge 0 ]] || secs=0
    if [[ "$secs" -lt 3600 ]]; then printf '%dm ago' $((secs / 60))
    elif [[ "$secs" -lt 86400 ]]; then printf '%dh ago' $((secs / 3600))
    else printf '%dd ago' $((secs / 86400)); fi
}

# The one text the user sees when a bare resume is blocked. Reads RC_KIND/RC_NAME/RC_MTIME.
resume_block_reason() {
    local i n="${#RC_NAME[@]}" verb out example
    out="Resume is ambiguous: ${n} candidates could be restored in this directory."
    for ((i = 0; i < n; i++)); do
        verb="recorded"; [[ "${RC_KIND[$i]}" == "plan" ]] && verb="modified"
        out+=$'\n'"- ${RC_KIND[$i]}: ${RC_NAME[$i]} ($verb $(_age_text "${RC_MTIME[$i]}"))"
    done
    if [[ "${RC_KIND[0]}" == "plan" ]]; then example="!load-plan ${RC_NAME[0]}"; else example="resume ${RC_NAME[0]}"; fi
    out+=$'\n'"Type which one, for example: ${example}"
    out+=$'\n'"(Nothing was sent to the agent.)"
    printf '%s' "$out"
}

json_user_prompt_block() { jq -n --arg r "$1" '{decision: "block", reason: $r}'; }
