---
name: bgw-task-flow
description: Structured workflow for a non-trivial task - research, plan, challenge, implement, verify, summarize. Use when starting a bug fix or feature that spans more than one file.
---

# Task flow

Phases 1, 2 and 2b run once for the whole task.
Phases 3 and 4 loop, once per sub-step from the phase 2 plan.
Phase 5 runs at the end, over the final diff. A red E2E in the touched area
sends the task back to phases 3 and 4; the summary is still written once.
Stop and wait for confirmation between every phase and every loop.

## 1. Research

Run /bgw-analysis-flow. Its rounds and checkpoints are this phase.
The phase ends when its verdict is complete, or I accept what is missing.

## 2. Plan

Start from the analysis file that phase 1 wrote.
Write the plan into that same file as `## Plan`. The chat is not the plan.

Identify happy paths, edge cases, and adjacent areas that will be affected.
Break the work into small steps that can each be verified on their own.
Each step names its tests, its doc impact, and the table rows it implements.
Every table row is named by at least one step, and gets a test or a check.

Output, plain language, no code, four parts:
- Technical: what changes, why, and the effect on developer experience.
- Business: what the user or API consumer sees differently.
- Dependencies and failure: a table. One row per external thing the design
  relies on (API, database, config, env, clock, another job) and per case:
  normal, missing or empty, error (403, timeout), malformed.
  Columns: dependency, case, what the code does, what the user sees, loud or silent.
  A silent row needs a stated reason, or it is a design bug.
- Steps: numbered, each one independently verifiable.

Example, design bug, silent with no reason: `/v2/teams` `billing` | missing |
falls back to Hobby | credit meter gone, no alert | silent.
Example, fixed: `/v2/teams` `billing` | missing | throws | status card red | loud.

## 2b. Challenge

The author does not grade its own plan. A fresh sub-agent attacks it.

Its brief is its only context:
- The analysis file, with `## Plan`.
- `~/.claude/bgw/lessons.md`. This repo's tag is its `<repo>` folder under
  ~/.claude/analyses/. Missing or empty: say so in `## Challenge`.
- This skill's text. Its rules count as repo rules.
- The repo's rules: CLAUDE.md, docs, comments that state a rule.
- The code.
Not the chat, so it does not inherit the reasoning it should test.

It may do what /bgw-analysis-flow may do without asking, with the same
temporary-change rules. It never edits code or the plan. It only reports.

It looks for:
- Contradictions: plan vs a repo rule, plan vs a `verified` fact in the
  analysis, plan vs itself, and two claims in the analysis that disagree.
- Failure paths missing from the dependencies table.
- Each lesson tagged `general` or with this repo's tag, asked against this
  plan. A lesson that does not apply to this plan is not a finding. A lesson
  marked `[enforced by <name>.sh]` is asked too: its script needs code or a PR,
  which do not exist yet. The script runs after the PR is opened (phase 5).
- Steps that cannot be verified on their own.

Evidence bar. No new code exists yet, so nothing new can be run:
- `blocker`: a contradiction with both sides cited (file:line, plan row,
  analysis claim, or a lesson by tag and source); a probe on the existing
  system that disproves an assumption the plan rests on; a silent
  behaviour the plan describes, in the table or outside it, with no stated
  reason; a plan without the dependencies table; or a plan that gives the
  answer a lesson warns against, with no stated reason. A reason that only
  restates the silence is no reason.
- `warning`: a failure path missing from the table, with the source that
  shows the path exists; or a step that cannot be verified on its own,
  with the reason.
- `assumed`: never a finding. It becomes a question for me.
A finding that fits more than one case takes the higher severity.

It writes its findings to the analysis file as `## Challenge`, numbered
C1, C2... in round 1 and R1, R2... in round 2, with the
repo tag it used and every lesson in the file, one line each, in one of these
forms, `<source>` being the lesson's parenthesis:

    - lesson (<source>): <finding id> - <why>
    - lesson (<source>): does not apply - <why>
    - lesson (<source>): not asked - <why>

/bgw-review-flow counts these lines to find lessons that stopped catching anything.
Checkpoint: I cut, adjust, or accept. The main session then revises `## Plan`
and notes, per change, the id of the finding that caused it.

Round 2 only if the revision changed the design: a new decision, not wording
or docs. A new fresh sub-agent gets the same brief and attacks only what
changed in the plan. No round 3.

When I said to run phases without stopping: apply every `blocker` to the plan,
citing its id. A silent-behaviour blocker is applied by making the path loud,
never by adding a reason. Warnings and questions stay in `## Challenge` and
go into the final summary. Do not wait.

## 3. Implement (per step)

Smallest diff that does the job. Match the patterns already in those files.
Write tests alongside the change, not after.
Update docs the change invalidates.

## 4. Verify (per step)

Run the test suite: everything except E2E. E2E does not run here; it runs once,
before the PR, in phase 5.
Tests the suite does not run (E2E, Postman): grep them for every field and
response value the change touches.
Break each condition the step adds (filter, join key, bound, validation) once:
- First run the tests that cover it unchanged. Red or not runnable: no mutation
  on them; say so.
- Take `bash "$(cd -P "<this skill's folder>" && pwd)/../../scripts/tree-id.sh"`.
  Use the folder the "Base directory for this skill" line gives, as written, or
  else the folder of the SKILL.md you read: bash does not expand `~` inside quotes.
  Remove the condition or make it strict, run those tests: one must fail. Revert
  by hand, never with `git checkout`, and check the tree id is the one taken
  before. It differs: stop, and show `git status` and the diff.
- tree-id.sh exits non-zero or prints no id: before the mutation, skip it; after
  the revert, stop as when the id differs. Say so.
- No local test fails: write the missing test. Only an E2E or Postman test would
  catch it, and a local test cannot be written: the summary says "covered only by
  <test>, removing the condition untested". Never call it verified.
A step that changes an endpoint's behaviour is also checked live, locally, through
the verify profile the analysis file names. Follow its sections in order: Launch,
Doctor, Drive the changed endpoint, Evidence (the response, and the stored value
read back), Cleanup. A live call is not E2E.
- Never drive an instance you did not start. Launch finds the profile's ports
  busy: no drive.
- Cleanup runs even after a failure. It stops only the process tree it started,
  never by name, then checks the ports are free and the data is as before.
- No profile, ports busy at Launch, the app does not start, Doctor fails, or
  Cleanup leaves a port busy or data changed: name what failed. The step is
  "not verified live"; the flow goes on.
A text-only change with no suite: write its checks as a spec, save it as
~/.claude/analyses/<repo>/specs/<task>/step-<n>.spec, and run it from the repo with
`bash "$(cd -P "<this skill's folder>" && pwd)/../../scripts/check-text.sh" <spec>`.
Exit 2 or 127: say so. `=1` for the new wording, `=0` for the wording it replaces.
Review your own diff for structure, security, scalability, dead code.
Confirm the step matches what phase 2 said it would do, and that each table row
the step names behaves as the table says.
Unrelated failures: report and stop.
End with an explicit line on what you verified and what you could not.
Each result names the code it ran on: `git rev-parse --short HEAD` and the tree id.
A result whose tree id is not the current one covers older code. Run it again
before calling the step done.

If the change is user-facing, tell me to run /bgw-qa-walk. Don't skip it silently.

### Replay a miss (skill changes only)

A skill change made because a review missed something, where the missed case is a
reviewed PR with its base and head SHAs recorded: a spec is not enough, replay it.
A fresh sub-agent runs /bgw-review-flow, with the changed skill, on that case:
- Clone into the scratchpad with only the two SHAs, in full (`git fetch` refuses
  short ones): `git init`, then `git fetch <url> <base> <head>`. No branch is
  fetched, so later commits stay out. The diff is `git diff <base>...<head>`. Its
  brief names `<repo>`, since the clone's folder name differs.
- Review it as someone else's PR, from the local diff only: no /bgw-pr-brief, no
  `gh` call, no other reviewers' comments, no earlier analyses, no re-review, no
  blind pass. Its lessons.md leaves out the lessons written from that miss.
  Threads and the spec check are then n/a, so a miss in either cannot be replayed.
- It writes to ~/.claude/bgw/replays/, never ~/.claude/analyses/, so lesson-stats
  does not count it. It stops at the checkpoint and posts nothing.
- Caught: the missed case is at the checkpoint as a finding or a question, with
  the criterion that found it.
- A witness: someone else's PR, unrelated to the miss, with its reviewed SHA in
  its analysis file and no lessons written from it. Replay it the same way. Each
  finding its earlier review did not have is checked; a wrong one is a false
  finding. No SHA in its file: pick another witness.
- The repo cannot be reached: "not replayed"; the change is verified as text only.
- A missed case or a false finding: stop and report. The fix is a new task, with
  its own plan and 2b.

A process rule has no reviewed case to replay. Its proof is its first real use,
noted in the summary. Not used before the PR: the summary and the PR body say
"verified as text only".

## 5. Summarize (once)

### Before the PR

Runs first, on the final code, before the summary is written.
- Run E2E once. Log one line in the analysis file under `## E2E log`, never in
  docs/: `E2E: <result> on <HEAD> <tree id>`. The repo has no E2E: log that.
- Red in an area the task touched: back to phases 3 and 4 with a fix step, then
  phase 5 starts again here. The summary is written once, after a green run.
- Red only in areas the task did not touch: report and stop.
- Cannot run (environment, access): log "E2E not run" and why. The PR is not
  called ready.
- Run every spec in ~/.claude/analyses/<repo>/specs/<task>/ again. One fails:
  name the step whose text broke it. Fix the text, or, if that step meant the
  change, update the spec and say so.
- Right before the PR is opened, compare the logged tree id with the current one:
  `git diff --stat <logged> <current> -- . ':!docs'`. Not empty: run E2E and the
  specs again, and log a new line; the summary stays. Empty: no new run.

### Summary

Write the summary into the analysis file as `## Summary`. If the repo already
has a docs/ folder, also write it as docs/<task-name>.md. Aim it at both a
future developer and a future Claude session with no context:

- Technical: what changed, why, and the impact.
- Business: what behaviour changed for the user or consumer.
- One Mermaid diagram per section. Same story as the prose, for visual reading.
- Adjacent items, one line each, grouped: good-to-know / should-change /
  must-change. Things you noticed but correctly did not fix.
- Open challenge items: warnings and questions from `## Challenge` still open.

Concise throughout. No detail unless asked.

### After the PR is opened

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
