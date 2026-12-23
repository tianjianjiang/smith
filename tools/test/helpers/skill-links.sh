# Copies skill folders into «root» and adds «root»/skills/«name without smith-»
# as a relative link to each copy, the way a plugin may reach a skill folder.
# Usage: make_skill_links «root» «repository root» «skill»…
make_skill_links() {
  root="$1"
  repo="$2"
  shift 2
  mkdir -p "$root/skills" || return 1
  for skill in "$@"; do
    cp -R "$repo/$skill" "$root/" && ln -s "../$skill" "$root/skills/${skill#smith-}" || return 1
  done
}
