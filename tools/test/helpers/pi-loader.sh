# Loads a pi extension with pi's own loader (discoverAndLoadExtensions), with
# a scratch folder as the agent folder, so nothing of the user's pi
# configuration is read or written. Pi's package is found from the pi on PATH:
# a plain npm launcher resolves into the package's dist folder, and a managed
# install's agent folder holds install/current-version.
#
# pi_find_package prints the entry file of pi's package; it returns 2 when no pi
# is on PATH and 1, with the reason printed instead, when the package is not
# found.
#
# pi_loads EXTENSION_PATH [EVENT]: prints the reason and returns 1 when pi does not
# load the extension, the extension registers no handler of EVENT (tool_call by
# default), or pi is
# on PATH but its package is not found in either layout; returns
# 2 only when no pi is on PATH (the caller skips).
pi_find_package() {
  pi_launcher="$(command -v pi)" || return 2
  while [ -L "$pi_launcher" ]; do
    pi_link="$(readlink "$pi_launcher")"
    case "$pi_link" in /*) pi_launcher="$pi_link" ;; *) pi_launcher="$(dirname "$pi_launcher")/$pi_link" ;; esac
  done
  case "$pi_launcher" in
    */@earendil-works/pi-coding-agent/dist/*) pi_package="${pi_launcher%/dist/*}/dist/index.js" ;;
    *)
      pi_agent_dir="$(dirname "$(dirname "$pi_launcher")")"
      pi_version="$(head -n 1 "$pi_agent_dir/install/current-version" 2>/dev/null)"
      pi_package="$pi_agent_dir/install/releases/${pi_version:-none}/node_modules/@earendil-works/pi-coding-agent/dist/index.js"
      ;;
  esac
  [ -f "$pi_package" ] || {
    echo "pi is installed at $pi_launcher but its package was not found: layout not supported"
    return 1
  }
  echo "$pi_package"
}

pi_loads() {
  pi_package="$(pi_find_package)"; pi_status=$?
  [ "$pi_status" = 0 ] || { [ -z "$pi_package" ] || echo "$pi_package"; return "$pi_status"; }
  pi_scratch="$(mktemp -d "${TMPDIR:-/tmp}/smith.XXXXXX")" || { echo "mktemp failed"; return 1; }
  pi_out=$(node --input-type=module -e "
    import { discoverAndLoadExtensions } from '$pi_package';
    const result = await discoverAndLoadExtensions([process.argv[1]], process.argv[2], process.argv[2] + '/agent');
    console.log(JSON.stringify({
      errors: result.errors,
      handlers: result.extensions.flatMap((loaded) => [...loaded.handlers.keys()]),
    }));
  " "$1" "$pi_scratch" 2>&1) || { echo "pi's loader crashed on $1: $pi_out"; return 1; }
  printf '%s' "$pi_out" | grep -qF '"errors":[]' || { echo "pi did not load $1: $pi_out"; return 1; }
  pi_event=${2:-tool_call}
  printf '%s' "$pi_out" | grep -qF "\"$pi_event\"" || { echo "$1 registered no $pi_event handler: $pi_out"; return 1; }
  return 0
}
