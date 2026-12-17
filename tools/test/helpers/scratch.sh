scratch_folder() {
  set -- "${TMPDIR:-/tmp}"
  mktemp -d "${1%/}/smith.XXXXXX"
}

scratch_file() {
  set -- "${TMPDIR:-/tmp}"
  mktemp "${1%/}/smith.XXXXXX"
}
