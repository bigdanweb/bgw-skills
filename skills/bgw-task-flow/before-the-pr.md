# Before the PR

Read by /bgw-task-flow and /bgw-debug-flow at the start of phase 5. Runs on the
final code, before the summary is written. The fix loop is /bgw-task-flow
phases 3 and 4, or /bgw-debug-flow phase 4.

## Code review

First, so its fixes land before E2E. The author does not grade its own code: a fresh
sub-agent reviews the final diff, for `small` and `full` alike.
Skip it, and say so, when the diff only touches docs that no program or agent follows.

Its brief is its only context, not the chat:
- The diff: `git diff <base>...HEAD`, and the repo path.
- The goal: the analysis file, its Problem and `## Plan`.
- The repo's rules: CLAUDE.md, docs, comments that state a rule.
- `<this skill's folder>/../bgw-review-flow/SKILL.md`, section 3 only: the criteria, the
  evidence bar and the probe rules. Under criterion 5, break only conditions the fix loop
  did not break. Lessons only when there was no `## Challenge`. Not its diff gate, spec
  check, blind pass, escapes or checkpoint.

It never edits the code. It returns findings (B1, W1, N1), and one line on what it
checked and found fine. The main session writes them to the analysis file as
`## Code review (<HEAD>)`, and checks each one on the code before it counts.
- A `blocker` or `warning` that holds: fix it through the fix loop.
- Its fix is a decision of mine ("When to stop" in /bgw-task-flow): stop and ask.
- A `nit`: fix it when it is one line in code the change already touches. Else list it.
- One that does not hold: keep it, with the reason.
Then the same sub-agent checks the fixes only, through `SendMessage`. No further round:
what is still open goes to the PR stop.
The sub-agent cannot run: "code review not run" and why, at the PR stop.

A `blocker` or `warning` that holds, and that neither the plan nor `## Challenge` foresaw,
is an escape (no `## Challenge`: skip this). Propose one lesson for it at the PR stop, two
at most, in the format from /bgw-review-flow phase 5. It is written to ~/.claude/bgw/lessons.md only on my yes.

## Full gate (/bgw-task-flow only, when a step was verified as `small`)

Those steps ran only the type check and the unit tests. Once the review's fixes are in, run
the whole gate before E2E: the repo's own (`pnpm check`, or format, lint, types and unit)
and every other test except E2E, integration included. Log one line under `## E2E log`:
`Gate: <result> on <HEAD> <tree id>`. A part the repo does not have: log it as `none` and
run the rest.
- Red because of the change: back to the fix loop. The review sub-agent checks that fix
  only, then the gate runs again.
- Red only in areas the change did not touch: as for E2E below.
- Code changes after the gate, for example a fix for a red E2E: run it again, before E2E
  runs again.
- Cannot run (environment, access): log "Gate not run" and why. The PR is not called ready.

## E2E and specs

- Run E2E once. Log one line in the analysis file under `## E2E log`, never in
  docs/: `E2E: <result> on <HEAD> <tree id>`. The repo has no E2E: log that, and run
  what its facts file names instead. Log that run the same way.
- User-facing change: run /bgw-qa-walk once, on the final code. It cannot run: say why at
  the PR stop. Never skip it silently. A path fails because of the change: back to the fix
  loop, then E2E and the failed paths run again.
- Red in an area the change touched: back to the fix loop with a fix step. The review
  sub-agent checks that fix only, then E2E runs again. The summary is written once,
  after a green run.
- Red only in areas the change did not touch: check on the base branch that it was red
  before. It was: don't fix it, go on, and list it at the PR stop. It was not: the change
  caused it, back to the fix loop.
- Cannot run (environment, access): log "E2E not run" and why. The PR is not
  called ready.
- Run every spec in ~/.claude/analyses/<repo>/specs/<task>/ again. One fails:
  name the step whose text broke it. Fix the text, or, if that step meant the
  change, update the spec and say so. No specs: skip this.
- Right before the PR is opened, compare the tree id of the last E2E line with the current
  one: `git diff --stat <logged> <current> -- . ':!docs'`. Not empty: run E2E and the
  specs again, and log a new line; the summary stays. Empty: no new run. A `Gate:` line
  is compared the same way, and a stale gate runs before E2E.
