# Plan: verify-anchors test write errors (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-axiom-identifier/scripts/tests/verify-anchors.test.sh`: `2>/dev/null`
  on the `printf` of the seven `printf '%s\n' ... | grep -q` pipes (lines 106,
  223, 276, 403, 433, 449, 696 at the time of writing).
- `docs/smith-axiom-identifier/scripts/tests/verify-anchors.test.sh/`: these documents.

## Order of work

1. `docs(smith-axiom-identifier): add intent, spec and plan for the test pipes`.
2. `test(smith-axiom-identifier): silence printf writers feeding grep -q`: the
   seven redirects.

## Risks

- A fix test-first is not possible for the error itself: whether the writer
  meets a closed pipe depends on timing and on the shell, and the error did
  not appear in a local run. The proof below is by reasoning and a run, not
  by a test that fails first.
- Mechanism: with `grep -q` the reader exits at the first match; a writer still
  writing gets SIGPIPE or, in a shell that ignores it, a write error. The
  redirect hides that error; the pipeline status is the one of `grep`, so no
  verdict changes. A `printf` that fails for another reason is no longer shown.
- The source command under Proof matches only the form `printf ... | grep -q` on one line.

## Proof

- `sh smith-axiom-identifier/scripts/tests/verify-anchors.test.sh` ends with
  `verify-anchors: all tests pass` and exits 0.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
- No `printf` that feeds `grep -q` is left without the redirect; expected
  output: empty.

  ```shell
  grep -n 'printf' smith-axiom-identifier/scripts/tests/verify-anchors.test.sh \
    | sed 's/printf[^|]*2>\/dev\/null *| *grep -q//g' \
    | grep 'printf.*| *grep -q'
  ```

  The `sed` removes each silenced pipe, so a line with two pipes of which
  only one is silenced still prints.

## Definition of done

Everything the repository requires of every change: `smith-dev` quality
gates, `smith-preflight` GO, and the `smith-review` receipt.
