#!/bin/sh
# Print the default-branch-rules verdict for the repository the caller stands in.
# Reads, with GET calls of gh api, the rules that apply to the default branch and,
# when required_status_checks is absent, whether that branch holds a workflow file.
# Changes nothing.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GH_REPO GH_HOST
API_VERSION='X-GitHub-Api-Version: 2026-03-10'
FILTER='.[] | .type as $t | $t, ($t + "." + ((.parameters // {}) | to_entries[] | "\(.key)=\(.value|tojson)"))'
WORKFLOWS='.[] | select(.type == "file") | .name'
REQUIRED='deletion non_fast_forward pull_request required_signatures'
RECOMMENDED='required_status_checks.strict_required_status_checks_policy=true
pull_request.required_review_thread_resolution=true
pull_request.allowed_merge_methods=["squash"]
pull_request.required_approving_review_count=0'
verdict() {
  printf 'default-branch-rules %s\n' "$1"
}
fail() {
  verdict "FAIL:$1"
  exit 1
}
last_line() {
  printf '%s\n' "$1" | sed -n '/./h;${x;p;}'
}
no_repository() {
  printf '%s\n' "$1" | grep -q -E 'no git remotes found|none of the git remotes|not a git repository'
}
refuse() {
  [ "$1" != 4 ] || fail not-logged-in
  if no_repository "$2"; then
    verdict "N/A:no-github-remote"
    exit 0
  fi
  reason="$(last_line "$2")"
  fail "${reason:-gh exited $1 with no output}"
}
value_notes() {
  printf '%s\n' "$rules" | RECOMMENDED="$RECOMMENDED" awk '
    function remember(i, value) {
      if ((i SUBSEP value) in seen) return
      seen[i SUBSEP value] = 1
      total[i]++
      found[i SUBSEP total[i]] = value
    }
    function finish(   i) {
      for (i = 1; i <= count; i++)
        if (rule[i] == current) remember(i, (key[i] in present) ? present[key[i]] : ABSENT)
    }
    BEGIN {
      ABSENT = "\001"
      count = split(ENVIRON["RECOMMENDED"], lines, "\n")
      for (i = 1; i <= count; i++) {
        key[i] = substr(lines[i], 1, index(lines[i], "=") - 1)
        want[i] = substr(lines[i], index(lines[i], "=") + 1)
        rule[i] = substr(key[i], 1, index(key[i], ".") - 1)
      }
    }
    /^[a-z_]+$/ { if (current != "") finish(); current = $0; delete present; next }
    { present[substr($0, 1, index($0, "=") - 1)] = substr($0, index($0, "=") + 1) }
    END {
      if (current != "") finish()
      for (i = 1; i <= count; i++)
        for (j = 1; j <= total[i]; j++) {
          value = found[i SUBSEP j]
          if (value == ABSENT) printf "; note: %s is absent, recommended %s", key[i], want[i]
          else if (value != want[i]) printf "; note: %s is %s, recommended %s", key[i], value, want[i]
        }
    }'
}

command -v gh > /dev/null 2>&1 || fail no-gh

encode() {
  for hex in $(printf '%s' "$1" | od -An -v -tx1); do
    byte=$((0x$hex))
    if [ $(((byte >= 48 && byte <= 57) || (byte >= 65 && byte <= 90) || (byte >= 97 && byte <= 122) || byte == 45 || byte == 46 || byte == 47 || byte == 95 || byte == 126)) = 1 ]; then
      printf "\\$(printf '%03o' "$byte")"
    else
      printf '%%%02X' "$byte"
    fi
  done
}

branch="$(gh api 'repos/{owner}/{repo}' -H "$API_VERSION" --jq .default_branch 2>&1)" || refuse "$?" "$branch"
case "$branch" in
  '' | *[[:space:][:cntrl:]~^:?*\[\\]*) fail unreadable-output ;;
esac
encoded="$(encode "$branch")"

rules="$(gh api "repos/{owner}/{repo}/rules/branches/$encoded" -H "$API_VERSION" --jq "$FILTER" 2>&1)" || refuse "$?" "$rules"
if [ -n "$rules" ] && printf '%s\n' "$rules" | grep -q -v -E '^[a-z_]+$|^[a-z_]+\.[a-z_]+=.*$'; then
  fail unreadable-output
fi
names="$(printf '%s\n' "$rules" | grep -E '^[a-z_]+$' | awk '!seen[$0]++')"

required="$REQUIRED"
workflow=no
note_no_ci=
if ! printf '%s\n' "$names" | grep -q -x required_status_checks; then
  listing="$(gh api "repos/{owner}/{repo}/contents/.github/workflows?ref=$encoded" -H "$API_VERSION" --jq "$WORKFLOWS" 2>&1)"
  status=$?
  if [ "$status" != 0 ]; then
    printf '%s\n' "$listing" | grep -q 'HTTP 404' || refuse "$status" "$listing"
    listing=
  fi
  if printf '%s\n' "$listing" | grep -q -E '\.ya?ml$'; then
    workflow=yes
  fi
  if [ "$workflow" = yes ]; then
    required="$REQUIRED required_status_checks"
  else
    note_no_ci="; note: no CI, so no required_status_checks"
  fi
else
  required="$REQUIRED required_status_checks"
fi

missing=
for name in $required; do
  printf '%s\n' "$names" | grep -q -x "$name" || missing="${missing:+$missing,}$name"
done
[ -z "$missing" ] || fail "missing-rules($missing)"

notes="$(value_notes)"

list="$(printf '%s\n' "$names" | sed 's/$/, /' | tr -d '\n' | sed 's/, $//')"
verdict "PASS — rules apply to $branch: $list$notes$note_no_ci"
