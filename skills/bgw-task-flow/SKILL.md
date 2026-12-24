---
name: bgw-task-flow
description: Structured workflow for a non-trivial task - research, plan, challenge, implement, verify, summarize. Use when starting a bug fix or feature that spans more than one file.
---

# Task flow

Phases 1, 2 and 2b run once for the whole task.
Phases 3 and 4 loop, once per sub-step from the phase 2 plan.
Phase 5 runs at the end, over the final diff. A red E2E in the touched area
sends the task back to phases 3 and 4; the summary is still written once.
The size is the one /bgw-analysis-flow picked: `small` or `full`.

## When to stop

Always before the PR is opened. Before that, only for a decision that is mine:
- A product or business rule the ticket does not settle: what a user sees, can do, or pays.
- A visual option to pick (phase 2).
- Money, a new external service, or a new dependency.
- Anything irreversible, or on staging or production.
- What personal data is stored, shown, or sent, and to whom.
- A finding that changes what I asked for, or its scope.
- A question only I can answer, when the answer changes the plan.
- A claim the plan rests on that you cannot get to `verified` or `told`.

Not sure whether it is mine: it is. Ask everything in one batch, each with your recommendation.
Everything else: take your own recommendation and go on. A choice I would want to know
about goes in the analysis file under `## Decisions`, with the reason. A phase that
ends without a decision of mine gets a short progress message, no question.

The 3-4 loop also stops when a check stays red, a step cannot be verified, or a step
shows the plan is wrong (phase 3).
I ask for step by step: stop after phase 1 and after 2b as well.

## 1. Research

Run /bgw-analysis-flow. Its rounds are this phase; "When to stop" decides which of its
checkpoints stop.
The phase ends when its verdict is complete, or I accept what is missing.

Started from a /bgw-improve-flow brief: run its drift check first, and copy the
brief into the analysis file as `## Brief`. Its facts on files the drift check
shows unchanged are `read` from the brief; the analysis covers only the files
that moved and what the brief leaves open. The size is `small` unless the brief
says otherwise. Its STOP conditions hold through every phase.

## 2. Plan

Start from the analysis file that phase 1 wrote.
Write the plan into that same file as `## Plan`. The chat is not the plan.

Identify happy paths, edge cases, and adjacent areas that will be affected.
Break the work into small steps that can each be verified on their own.
A `small` task: at most three steps. Join steps that touch the same files. A fourth
needs its reason in the plan.
A step that changes how something looks: the plan shows its options (a sketch, or a
screenshot of a page already running, with the change marked) and its done check: what
must look how, at which width. I pick at the 2b stop.
How many options, how they must differ and how I compare them: the design system's
`ghiduri/aplicatii.md`, chapter 0, "Alegi din variante". A pattern the app already has gets none.
The pick, and why the others fell, goes in the repo's `DESIGN.md`.
A step that adds an app screen or section, or changes its main action or what is seen first:
the plan also holds the brief from the design system's `ghiduri/aplicatii.md`, chapter 0,
above the visual options. With options, I get both at the 2b stop. Without, put the brief in the
progress message and go on. The repo's `Stil:` line (`REGULI-FIXE.md` in the
design system) decides where the options start: the house style, or directions of the app's own.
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

Evidence bar. No new code exists yet, so nothing new can be run. A `blocker` names what
goes wrong if the plan is built as written. A finding only about the plan's form (a
missing table, a row with no test, a doc left out of a list) is always a `warning`.
- `blocker`: a contradiction with both sides cited (file:line, plan row,
  analysis claim, or a lesson by tag and source); a probe on the existing
  system that disproves an assumption the plan rests on; a silent
  behaviour the plan describes, in the table or outside it, with no stated
  reason; or a plan that gives the answer a lesson warns against, with no
  stated reason. A reason that only restates the silence is no reason.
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
The main session then revises `## Plan`: every `blocker`, and every `warning` whose
fix stays in the task's scope. It notes, per change, the id of the finding that caused
it. A silent-behaviour blocker is fixed by making the path loud; a path that is
right to stay silent goes in `## Decisions` with the reason. A finding it rejects stays in `## Challenge` with the reason.

A finding whose fix is a decision of mine stops here (see "When to stop"): one line per
finding, with your recommendation. The rest is applied without asking. No such finding
and no visual option: say in a few lines what the plan does and what the
challenge changed, and go on to phase 3.

Round 2 only for a `full` task, and only if the revision changed the design: a new
decision, not wording or docs. A `small` task has no round 2; the code review before the
PR covers it.
A new fresh sub-agent gets the same brief and attacks only what
changed in the plan. No round 3, except for a plan change found in phase 3.

## 3. Implement (per step)

Smallest diff that does the job. Match the patterns already in those files.
Write tests alongside the change, not after.
Update docs the change invalidates.

A step shows the plan is wrong (a fact it rests on does not hold, or the step
cannot be done as written): stop. Revise `## Plan` and say what changed and why.
A design change gets a fresh 2b round on what changed before the next step.

## 4. Verify (per step)

Run the test suite: everything except E2E. E2E does not run here; it runs once,
before the PR, in phase 5.
A `small` task runs less per step: the type check and the whole unit suite, plus the
integration tests when the step changes a query or one of those tests. The full gate
runs once, before the PR (phase 5). A repo without a unit suite: run the suite it has.
Tests the suite does not run (E2E, Postman): grep them for every field and
response value the change touches.
Break each condition the step adds once: read
`<this skill's folder>/break-a-condition.md` and follow it.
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
Unrelated failures: don't fix them. Go on, and list them at the PR stop.
End with an explicit line on what you verified and what you could not.
Each result names the code it ran on: `git rev-parse --short HEAD` and the tree id.
A result whose tree id is not the current one covers older code. Run it again
before calling the step done.
When the step is verified, commit it: the step's files only, the step's title as
the message. Never push here.

A step that needed a UX brief: run the screenshot loop from the design system's
`ghiduri/aplicatii.md`, V3 and V4, against the brief and the option I picked. Put the final
screenshots in the report. It does not replace /bgw-qa-walk.
If the change is user-facing, /bgw-qa-walk runs once, before the PR (phase 5).

### Replay a miss (skill changes only)

A skill change made because a review missed something, where the missed case is a
reviewed PR with its base and head SHAs recorded: a spec is not enough, replay it.
Read `<this skill's folder>/replay-a-miss.md` and follow it.

A process rule has no reviewed case to replay. Its proof is its first real use,
noted in the summary. Not used before the PR: the summary and the PR body say
"verified as text only".

## 5. Summarize (once)

### Before the PR

Read `<this skill's folder>/before-the-pr.md` and follow it.

### Summary

Write the summary into the analysis file as `## Summary`. No docs/<task-name>.md.
Docs in the repo change only where phase 3 updated a doc the change invalidates.
Aim it at both a future developer and a future Claude session with no context:

- Technical: what changed, why, and the impact.
- Business: what behaviour changed for the user or consumer.
- A Mermaid diagram only when the flow branches or has more than one actor, and
  never for a `small` task.
- Adjacent items, one line each, grouped: good-to-know / should-change /
  must-change. Things you noticed but correctly did not fix.
- Open items: warnings and questions from `## Challenge` and `## Code review` still open.

Concise throughout. No detail unless asked.

### Opening the PR

The PR stop says, short: what changed, the choices made without me (`## Decisions`), each
challenge `blocker` you rejected and why, what
the code review found and what is still open, what was not verified, and any proposed lesson.
On my yes at the PR stop: push the branch and open the PR in one go. No separate asks for
push and PR.

### After the PR is opened

Some lesson scripts can only check a PR. When `~/.claude/bgw/lessons.md` has a
lesson marked `[enforced by <name>.sh]` and tagged `general` or with this repo's
tag, read `<this skill's folder>/after-the-pr.md` and follow it. None: skip this.
