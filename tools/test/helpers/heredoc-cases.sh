# heredoc_command TEXT: the command of a case of the table, with <NL> as a
# newline and <TAB> as a tab.
heredoc_command() {
  printf '%s' "$1" | awk 'BEGIN { tab = sprintf("\t") } { gsub(/<NL>/, "\n"); gsub(/<TAB>/, tab); printf "%s", $0 }'
}
