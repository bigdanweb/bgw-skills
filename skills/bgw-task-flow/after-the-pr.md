# After the PR is opened

Read by /bgw-task-flow phase 5, only when an enforced lesson applies.

Some lesson scripts can only check a PR, so they run now. Take each lesson in
`~/.claude/bgw/lessons.md` marked `[enforced by <name>.sh]` and tagged `general`
or with this repo's tag. From the repo, run
`bash "$(cd -P "<this skill's folder>" && pwd)/../../scripts/<name>.sh" <PR number>`.
Write one line per lesson in the analysis file under `## After the PR`,
in the 2b form:
- exit 0: `does not apply - <name>.sh passed`.
- exit 1: a finding, `B1`, `B2`..., unless the run is pending (below). Tell me
  before the PR is called ready.
- exit 2: `not asked - <why>`, and tell me, with the script's output.
- exit 127: `ls "$(cd -P "<this skill's folder>" && pwd)/../../scripts"`. It lists the
  folder, without `<name>.sh`: `not asked - no <name>.sh`, and tell me. Otherwise:
  stop and tell me, with the output.

A run is pending when it exits 1, every check it flags is `MISSING` or not finished
(`QUEUED`, `IN_PROGRESS`, `PENDING`, `WAITING`, `REQUESTED`, `EXPECTED`), and one of
them is not finished or the head has no checks yet. Any other exit 1 is a finding.
The first run, right after the PR opens, is pending whenever every check it flags is
`MISSING` or not finished. Pending: write `not asked - checks not finished on the head;
run again from <the main checkout>: <the command>`, tell me, with the output, and end
with "not ready: <lesson> pending". Called ready means the message that says the task
is done or the PR can be merged; none is sent while a line is pending. When I say CI
has finished, run it again from that folder; its line replaces the pending one. A head
with no checks then is a finding.
