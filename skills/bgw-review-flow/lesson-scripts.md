# Lesson scripts

Read by /bgw-review-flow phase 3, only when a lesson it asks is marked
`[enforced by <name>.sh]`.

A lesson marked `[enforced by <name>.sh]` is run, not asked: from the repo, run
`bash "$(cd -P "<this skill's folder>" && pwd)/../../scripts/<name>.sh"`, with the
PR number when there is a PR. Its line:
- exit 0: `does not apply - <name>.sh passed`.
- exit 1: a finding, with the script's output as its `verified` evidence, unless the
  run is pending (below).
- exit 2: `not asked - <why>`, and tell me at the checkpoint, with the script's output.
- exit 127: `ls "$(cd -P "<this skill's folder>" && pwd)/../../scripts"`. It lists the
  folder, without `<name>.sh`: `not asked - no <name>.sh`, and tell me at the
  checkpoint. Otherwise: stop and tell me, with the output.

A run is pending when it exits 1, every check it flags is `MISSING` or not finished
(`QUEUED`, `IN_PROGRESS`, `PENDING`, `WAITING`, `REQUESTED`, `EXPECTED`), and one of
them is not finished or the head has no checks yet. Any other exit 1 is a finding.
Pending: write `not asked - checks not finished on the head`, and add a question, with
the output: has CI finished on the head? While one is pending, the verdict is not
approve. A re-review runs it again; with no new commits, only that script runs.
