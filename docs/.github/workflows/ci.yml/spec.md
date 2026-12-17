# Spec: the action job of ci.yml

Authoritative code: the job `action` of `.github/workflows/ci.yml`. What the
action itself shall do is in
`docs/smith-axiom-identifier/action.yml/spec.md`.

## §action-job-runs-the-action

While CI runs for a pull request or a push to `main`, the job `action` shall
run the action `smith-axiom-identifier` of the commit under test on a valid
fixture, on a stale fixture, with `root: --signatures` and on this repository,
and shall fail the job when the valid fixture or this repository fails, or
when the stale fixture or the option passes.

- Given the job `action` on a commit whose action passes a valid anchor and
  fails a stale one
- When CI runs
- Then the job succeeds, and its step "The action fails a stale anchor" has the
  outcome `failure`.

## §action-job-catches-a-passing-stale-fixture

If the action passes the stale fixture, the job `action` shall fail.

- Given a commit whose action succeeds on a stale fixture
- When CI runs
- Then the step "Require that the stale anchor failed the action" fails and so
  does the job.

## §action-job-catches-a-passing-option

If the action passes `root: --signatures`, the job `action` shall fail.

- Given a commit whose action succeeds with `root: --signatures`
- When CI runs
- Then the step "Require that the option failed the action" fails and so does
  the job.
