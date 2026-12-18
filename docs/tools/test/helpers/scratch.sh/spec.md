# Scratch helper — Spec (the contract)

Status: proposed on 2026-12-18. The why is in `intent.md`; the decision is
`docs/tools/test/adr/2026-12-18-explicit-mktemp-template.md`. The code is
`tools/test/helpers/scratch.sh`; the test is `tests/tools/test/helpers/scratch.sh`.

## §scratch-folder

**EARS**: When a test calls `scratch_folder`, the helper shall print the path
of a new empty folder named `smith.XXXXXX` made directly in `TMPDIR`, with no
doubled slash when `TMPDIR` ends in one, and `/tmp` when `TMPDIR` is unset.

**GWT**:
- Given `TMPDIR` set to an empty folder with a trailing slash
- When `scratch_folder` runs
- Then it prints a path whose parent is that folder, with no `//`, and the
  folder is empty.

## §scratch-file

**EARS**: When a test calls `scratch_file`, the helper shall print the path of
a new empty file named `smith.XXXXXX` made directly in `TMPDIR`.

**GWT**:
- Given `TMPDIR` set to an empty folder
- When `scratch_file` runs
- Then the folder holds that one empty file.

## §scratch-fails-visibly

**EARS**: If `TMPDIR` names no folder, then `scratch_folder` and `scratch_file`
shall exit non-zero and print no path.

**GWT**:
- Given `TMPDIR` set to a path that does not exist
- When `scratch_folder` runs
- Then its status is non-zero.
