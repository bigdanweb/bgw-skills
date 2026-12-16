# Before the PR

Read by /bgw-task-flow and /bgw-debug-flow at the start of phase 5. Runs on the
final code, before the summary is written. The fix loop is /bgw-task-flow
phases 3 and 4, or /bgw-debug-flow phase 4.

- Run E2E once. Log one line in the analysis file under `## E2E log`, never in
  docs/: `E2E: <result> on <HEAD> <tree id>`. The repo has no E2E: log that, and run
  what its facts file names instead, or tell me to run it if it is /bgw-qa-walk.
  Log that run the same way.
- Red in an area the change touched: back to the fix loop with a fix step, then
  phase 5 starts again here. The summary is written once, after a green run.
- Red only in areas the change did not touch: report and stop.
- Cannot run (environment, access): log "E2E not run" and why. The PR is not
  called ready.
- Run every spec in ~/.claude/analyses/<repo>/specs/<task>/ again. One fails:
  name the step whose text broke it. Fix the text, or, if that step meant the
  change, update the spec and say so. No specs: skip this.
- Right before the PR is opened, compare the logged tree id with the current one:
  `git diff --stat <logged> <current> -- . ':!docs'`. Not empty: run E2E and the
  specs again, and log a new line; the summary stays. Empty: no new run.
