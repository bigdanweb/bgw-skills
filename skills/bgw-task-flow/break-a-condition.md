# Break a condition

Read by /bgw-task-flow phase 4, /bgw-debug-flow phase 4 and /bgw-review-flow
criterion 5. It proves a test fails when the condition the change adds is gone.

Break each condition the change adds (filter, join key, bound, validation) once:
- First run the tests that cover it unchanged. Red or not runnable: no mutation
  on them; say so.
- Take `bash "$(cd -P "<this skill's folder>" && pwd)/../../scripts/tree-id.sh"`,
  with the worktree's path after it when the caller runs in one.
  Use the folder the "Base directory for this skill" line gives, as written, or
  else the folder of the SKILL.md you read: bash does not expand `~` inside quotes.
  Remove the condition or make it strict, run those tests: one must fail. Revert
  by hand, never with `git checkout`, and check the tree id is the one taken
  before. It differs: stop, and show `git status` and the diff.
- tree-id.sh exits non-zero or prints no id: before the mutation, skip it; after
  the revert, stop as when the id differs. Say so.

No test fails:
- /bgw-task-flow and /bgw-debug-flow: write the missing test. Only an E2E or
  Postman test would catch it, and a local test cannot be written: the summary
  says "covered only by <test>, removing the condition untested". Never call it
  verified.
- /bgw-review-flow: a finding, the condition has no test. No worktree: the
  condition's coverage stays `read`.
