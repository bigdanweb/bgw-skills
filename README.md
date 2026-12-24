# bgw-skills

Personal Claude Code skills and the global working agreement. Every skill works in
any repository. Where a repository has its own rules (review format, severities,
test conventions), those rules win and the skill adds only its process.

## Skills

| Skill | Use it when | Start it with |
| --- | --- | --- |
| `bgw-analysis-flow` | You only want to understand something: a ticket, a flow, a process, a PR | `/bgw-analysis-flow <ticket or question>` |
| `bgw-task-flow` | You implement a feature or fix that spans more than one file | `/bgw-task-flow <ticket> <what to build>` |
| `bgw-debug-flow` | Something is broken and the cause is unknown | `/bgw-debug-flow <symptom>` |
| `bgw-review-flow` | You review a PR, or your own changes before opening one | `/bgw-review-flow <PR>`, `/bgw-review-flow`, `/bgw-review-flow staged` |
| `bgw-improve-flow` | Something is built and working, and you want a second look at what could be better | `/bgw-improve-flow`, `/bgw-improve-flow <path>` |
| `bgw-pr-brief` | You want to understand a PR before reading it | `/bgw-pr-brief <PR>` |
| `bgw-qa-walk` | You want to see a UI change working in the browser | `/bgw-qa-walk` |
| `bgw-verify-setup` | A repo has no verify profile yet, or you want to check the one it has | `/bgw-verify-setup` |
| `bgw-explain` | You want something explained fully, in simple Romanian | `/bgw-explain`, `/bgw-explain <term, error, file>` |
| `bgw-linkedin` | You want a LinkedIn post and its image from a story or rough text | `/bgw-linkedin <story or text>` |

### Which flow, in which order

**Your own ticket (feature or fix):**

```
0. /bgw-verify-setup              once per repo
1. /bgw-task-flow <ticket>        analysis → plan → challenge → implement → verify → code review → full gate (`small`) → E2E → QA walk
   or /bgw-debug-flow <symptom>   a bug whose cause is unknown
2. open the PR
3. /bgw-review-flow               optional, for a large or risky change
```

- Start a ticket with `bgw-task-flow`, not with `bgw-analysis-flow`. Task-flow runs
  analysis-flow as its phase 1. Analysis-flow never plans or implements, and it does
  not start task-flow. Running it first means the analysis is done twice.
- Without a verify profile, every step that changes an endpoint ends "not verified
  live". Step 0 fixes that once.
- Step 1 ends with a code review by a fresh sub-agent, so the author does not grade its
  own work. Step 3 adds the ticket check, other reviewers' comments and a blind pass.

**Someone else's PR:** `/bgw-review-flow <PR>`. It runs `bgw-pr-brief` (sections 1
to 3) itself, so do not run the brief first. Use `/bgw-pr-brief <PR>` alone when you
only want to understand the PR, without reviewing it.

**Only understand something** (a ticket, a flow, a process): `/bgw-analysis-flow`.

**Done and working, now improve it:** `/bgw-improve-flow` writes briefs, and each
brief starts its own `/bgw-task-flow`.

### bgw-analysis-flow

![bgw-analysis-flow](assets/bgw-analysis-flow.svg)

Understands a problem completely before anything is planned or changed. It works
in rounds. Run on its own, it stops after each one; called by another flow, that flow
decides.

- It picks a size first: `small` (one area, no schema, contract or process change)
  or `full`. Round 1 covers seven lenses: code, data and contracts, business logic,
  processes, history, tests, failure modes. `full` works every lens; `small` works
  code, business logic and tests, and gives the others one line each. A lens that
  does not apply is marked "n/a" with a reason. Later rounds go one level deeper,
  only on the branches you pick.
- Round 1 runs the behaviour the problem is about once, where that needs no app
  start, so the main claim is `verified`. It also asks whether the state or code
  should exist at all.
- Every claim carries an evidence label: `verified` (ran something), `read` (read
  code at file:line, or docs; a sub-agent summary is `read (sub-agent)`), `told`
  (from you or the ticket), `assumed` (a guess).
- Each checkpoint lists the claims the decision rests on that are not yet
  `verified` or `told`, with what would settle each one.
- It answers what it can by itself and asks you only about intent, business rules,
  priorities, and access, in one batch per round.
- It may run read-only commands and make temporary repo changes, which it removes
  and checks against the starting `git status`. Anything on staging, production,
  or an external system needs your yes.
- Output lives in `~/.claude/analyses/<repo>/<task>.md`, outside every repository.
  `<repo>` is the main checkout's folder name, the same from a worktree.
- It looks for the repo's verify profile in `~/.claude/bgw/verify/<repo>/` and
  writes its path in the analysis file, or points you to `bgw-verify-setup`. A
  `NONE` file there, holding the reason, marks a repo with no app to run and stops
  the reminder. It never starts the app itself.
- It reads earlier analyses of the same repo that touch the same files. Their facts
  count as `read` until re-run. A review skips this, so it is not anchored.
- Complete when every claim the decision rests on is `verified` or `told`.

### bgw-task-flow

![bgw-task-flow](assets/bgw-task-flow.svg)

Research, plan, challenge, implement, verify, review, summarise. Always stops before
the PR. Before that it stops only for a decision that is yours: a product rule, a
design pick, money or a new service, anything irreversible, a change of scope. Other
choices are made on its own recommendation and listed at the PR stop. It also stops
when a check stays red, a step cannot be verified, or the plan turns out wrong. Ask
for step by step to get a stop after research and after the challenge. It takes the size (`small` or `full`) that `bgw-analysis-flow` picked.

1. Research: runs `bgw-analysis-flow`. Started from an improve brief, it runs the
   brief's drift check and re-analyses only what moved, as a `small` task by default.
2. Plan: written into the analysis file as `## Plan`. Technical and business view,
   a dependencies-and-failure table (one row per external input and case, each
   marked loud or silent), then small steps that can each be verified, at most three
   for a `small` task unless the plan gives a reason.

   **2b. Challenge:** a fresh sub-agent, without the chat, attacks the plan using the
   analysis, the repo's rules, and `~/.claude/bgw/lessons.md`. A `blocker` is a
   contradiction with both sides cited, a probe on the existing system, a silent
   behaviour with no stated reason, or the answer a lesson warns against, and it names
   what goes wrong. A finding only about the plan's form is a `warning`. A lesson enforced by a script is still asked here; its
   script runs once the PR is open. At most two rounds; the second only for
   a `full` task whose design changed. A plan
   found wrong during implementation is revised and, if its design changed,
   challenged again on what changed. It
   applies the findings itself and asks only about the ones that are your decision.
3. Implement, per step: smallest diff, tests written with the change, docs updated.
4. Verify, per step: run the suite (never E2E here), review the diff, say what was
   and was not verified. A `small` task runs only the type check and the unit tests per
   step (integration too when a query changes), and the full gate once, before E2E.
   A user-facing change gets one `bgw-qa-walk` before the PR.
   Each condition the step adds is broken once: removed, its tests run, one must
   fail, then reverted and checked with `scripts/tree-id.sh`. Each result names
   `HEAD` and the tree id it ran on; a result on an older tree id is run again.
   A step that changes an endpoint is also driven live through the repo's verify
   profile, then cleaned up; without a working profile it is "not verified live".
   It commits each verified step, with the step's title, and never pushes.
5. Summarise: starts with "Before the PR": a fresh sub-agent reviews the final diff
   with `bgw-review-flow`'s criteria, its findings are checked and fixed, and a problem
   the plan missed becomes a proposed lesson. Then E2E once on the final code, logged in
   the analysis file with `HEAD` and the tree id, and every saved spec run again.
   A red E2E in the touched area sends the task back to phases 3 and 4. E2E runs
   again before the PR only if code (not docs) changed since the logged run.
   Then `## Summary` in the analysis file only, not in the repo's `docs/`.
   Technical and business sections, a Mermaid diagram only when the flow branches
   or has more than one actor (never for `small`), and adjacent items you noticed
   but did not fix.
   Once the PR is open, lesson scripts that check a PR run and log their lesson lines
   (rules in `skills/bgw-task-flow/after-the-pr.md`; a replay of a review miss is in
   `replay-a-miss.md` next to it).
   A script that exits 1 only because checks on the head have not finished is held
   as pending: the PR is not called ready until it runs again, after you say CI has
   finished.

### bgw-debug-flow

![bgw-debug-flow](assets/bgw-debug-flow.svg)

Reproduce, hypothesise, prove the cause, fix with a regression test, summarise.
No fix before the cause is proven. Always stops before the PR, and when the bug cannot
be reproduced or its cause cannot be proven. Otherwise it stops only for a decision
that is yours, as in `bgw-task-flow`.

1. Reproduce: runs `bgw-analysis-flow`, then builds a loop that shows the bug on
   demand; the analysis's one observation is the loop's first run. Stops if it cannot reproduce, instead of guessing. For an endpoint bug
   the loop may drive the app live through the repo's verify profile, then clean up.
2. Hypothesise: two to four ranked causes, each with a check that rules it out.
   One change at a time.
3. Prove the cause: you can switch the bug on and off through it. If the state
   behind the symptom should never exist, the fix goes where that state is made,
   not in a guard where it surfaced. The fix plan goes into the analysis file as
   `## Plan`. A `full` bug, or a plan with more than one step, is challenged as in
   `bgw-task-flow` 2b.
4. Fix, per step: the regression test first and failing for the right reason,
   then the smallest fix, then the suite. Temporary logging is removed. The phase 1
   loop runs again on the same surface and must go from fail to pass. Each
   condition the fix adds is broken once, as in `bgw-task-flow`. Each result names
   `HEAD` and the tree id it ran on. Each verified step is committed, never pushed.
5. Summarise: starts with "Before the PR", as in `bgw-task-flow`: the code review, then E2E once on the
   final code, logged with `HEAD` and the tree id; the suite in phase 4 never runs
   E2E. Then `## Summary` in the analysis file only. Symptom, cause, fix, why it was
   missed, and a diagram of the failing path only when it branches or has more than
   one actor (never for `small`).

The steps for breaking a condition and for "Before the PR" are shared with
`bgw-task-flow`, in `skills/bgw-task-flow/break-a-condition.md` and `before-the-pr.md`.

Extra checklists for UI and browser bugs, server and API bugs, and CI and tooling bugs.

### bgw-review-flow

![bgw-review-flow](assets/bgw-review-flow.svg)

Reads around the diff, reports only on the diff. Works on someone else's PR or on
your own changes, and re-reviews after fixes. Phases 1 to 3 run without a stop; the
checkpoint is the only stop. Phase 1 picks the size, `small` or `full`, with
`bgw-analysis-flow`'s rule.

1. Target: a PR link or number, the current branch against its nearest parent
   branch, `staged`, or `commit`. Code written in the same session is reviewed
   by a fresh sub-agent.
2. Orient and analyse: `bgw-pr-brief` for someone else's PR, CI status, then
   `bgw-analysis-flow` with the diff as the problem. Other reviewers' comments
   (`threads.md`) and the ticket (`spec-check.md`) are read only when the PR has them.
3. Findings: nine criteria, the lessons, and an evidence bar (`blocker` needs
   `verified`, `warning` needs `read` with the path, `assumed` becomes a question).
   `scripts/diff-gate.sh` places each finding. Probes and broken conditions run in a
   temporary worktree, never in your checkout. A nit is one line. On your own code,
   an escape gets a proposed lesson. A `full` review adds a blind pass.
4. Checkpoint: only the lines with something to report, plus one line naming what
   was left out and why. Then it stops.
5. Deliver: for someone else's PR, after your yes, a pending review that you submit
   (`deliver.md`). For your own code, nothing leaves the machine.

The rules are in [`skills/bgw-review-flow/SKILL.md`](skills/bgw-review-flow/SKILL.md)
and the files next to it.

`~/.claude/bgw/lessons.md` stays local and is not in this repository. Each line is
one question, tagged `general` or with the repo's folder name under
`~/.claude/analyses/`. `bgw-task-flow` reads it in 2b, and `bgw-review-flow` in
phase 3.

2b and review-flow phase 3 write one line per lesson per round: `- lesson (<source>): ` followed
by a finding id, `does not apply`, or `not asked`. [`scripts/lesson-stats.sh`](scripts/lesson-stats.sh)
counts those lines; a lesson asked 30 times since its last finding is marked `DELETE?`,
and `bgw-review-flow` proposes deleting it at the checkpoint. Only a finding id (B1, W2,
N3, C4, R5) counts as a hit; any other status, such as `Q1`, counts as asked.

A lesson a script can check is enforced: its line carries `[enforced by <name>.sh]`
before the source, and `scripts/<name>.sh` in this repository checks it. The script
runs from the target repository, with the PR number as its argument when there is a
PR. Exit 0: passed. Exit 1: a finding, its output the evidence. Exit 2: could not run
(for example, the PR does not exist yet). `bgw-review-flow` runs it in phase 3 and
proposes new scripts at Deliver; writing one is a separate `bgw-task-flow` task.

[`scripts/pr-investment-label.sh`](scripts/pr-investment-label.sh) `<PR number>` checks the
lesson on investment labels: the PR has exactly one label whose name starts
with `investment/`, case-sensitive, the rule of the org-wide `check-labels` job
(`label_check_shared.yml`). Exit 0 prints the PR URL and the label. Exit 1 prints the URL,
the count and every label. Exit 2 when the argument is not a number or `gh` fails; it
then names the folder and `GH_REPO`. `gh` picks the repository from the current folder's
git remote, or from `GH_REPO` when set.

[`scripts/pr-checks-on-head.sh`](scripts/pr-checks-on-head.sh) `<PR number>` checks the
lesson on CI after a base merge: the named checks ran on the PR's head commit and passed,
not only on the commit before. Name them per repository in `~/.claude/bgw/checks/<repo>`,
one per line, for example `build` and `e2e`. Use the `name` field of
`gh pr checks <n> --json name`; the terminal table adds the workflow and event.
`gh pr checks` keeps the newest run of each check. A named check must be on the head with
state `SUCCESS`; any other check passes as `SUCCESS`, `SKIPPED` or `NEUTRAL`, and a check
still running is a finding (the flows hold that run as pending until CI finishes). A run
started with `gh workflow run` is not seen: re-run from the PR's Checks tab instead. Every
outcome lists the head's checks. Exit 2 when the argument is not a number, `gh` fails, or
the repository has no names file; the lesson is then not asked there.

[`scripts/review-threads.sh`](scripts/review-threads.sh) `<PR URL | owner/repo#number>` prints
every review comment on a PR, for review-flow phase 2: each review thread (open or resolved,
outdated, path and line, permalink) with all its comments, then the review bodies and the
Conversation tab's comments. Each comment shows its author, `[bot]`, `[mine]` (the `gh` user),
`[pending]` (a review not yet submitted) and the commit it was written on. It pages through
everything; a thread with more than 100 comments gets a `WARNING` line. The first line is the
PR's URL. A bare number is refused, because `gh` would read that number's PR in the current
folder's repository. Exit 2 when the argument is wrong, `gh` fails, or its output is
unexpected; 127 when `gh` or `awk` is missing.

[`scripts/diff-gate.sh`](scripts/diff-gate.sh) `<diff-file> <anchor>...` says, for each anchor
(`path:line`, `path:start-end`, either with `:LEFT` for a deleted line), whether the diff changed
that line and whether GitHub can anchor an inline comment there: `changed`, `context` (inside a
hunk, unchanged), `outside` (with the nearest hunk), or `no-file` (a renamed file names its new
path). Each anchor that can be anchored also prints a `payload` line with `path`, `line`, `side`,
and `start_line` and `start_side` for a range, to build the review's `comments[]` from.
Review-flow uses it to place findings in phase 3 and to check every inline comment before the
pending review in phase 5. Exit 1 when an anchor cannot be anchored; 2 when it could not run
(no anchors, unreadable or empty diff, malformed anchor); 127 when `awk` is missing.

### bgw-improve-flow

![bgw-improve-flow](assets/bgw-improve-flow.svg)

A second look at finished work. Review asks "is this change correct?"; improve asks
"what would make it better?". It never edits code. The only file it writes is
`~/.claude/analyses/<repo>/<target>-improve.md`.

1. Target and baseline: the current branch, `staged`, `commit`, or a path, plus its
   direct callers. It records `HEAD`, the repo's commands, and one test run. Tests
   that were already red are the baseline: never a finding, never required to pass.
2. Look: eight lenses, from simpler code to the design system's `REGULI-FIXE.md` plus the
   repo's `DESIGN.md` when the scope renders UI. Each item is tagged
   `introduced` or `pre-existing`, carries an evidence label, and every cited line
   is re-read before you see it. Code written in the same session gets a fresh sub-agent.
   The tests lens asks whether a test would break on a pure refactor, or proves
   nothing because the code under test computes its expected value.
3. Checkpoint: one table ordered by value for effort, next-step ideas apart,
   rejected items with a reason. It is the only stop: phases 1 and 2 run on. You pick.
4. Briefs: one per picked item, for a session with no context: the starting SHA
   and a drift check, code excerpts, a file to copy the pattern from, scope, steps
   with commands and expected results, and STOP conditions. Hand a brief to
   `bgw-task-flow` to build it: it runs the drift check, keeps the brief as
   `## Brief`, and re-analyses only the files that moved.

A second run checks each brief against `HEAD` (`done`, `stale`, `open`), then looks
only at what changed since.

### bgw-pr-brief

![bgw-pr-brief](assets/bgw-pr-brief.svg)

A read-only briefing that makes a large PR reviewable. No findings, no verdict,
nothing written to GitHub. Five sections, grounded in the diff rather than the PR
description: purpose, plain-language summary, how to review it (files split by
kind with line counts, then a reading order), how to test it, and questions for
the author. When `bgw-review-flow` calls it, only the first three: the review
writes its own test plan and questions.

### bgw-qa-walk

![bgw-qa-walk](assets/bgw-qa-walk.svg)

A browser walkthrough of a UI change. It states the URL, route, tenant, role, flags,
and seed data, and starts right away on a local app with a local or test database. It
asks first when something is missing, the target is not local, or a path would reach a
real external service. Then it walks the happy path and each edge case. It
reports a table of path, expected, observed, and pass or fail, with screenshots
of final states and failures. It never infers a pass from reading code.
UI guideline checks run only where they can differ: width-dependent ones at 375
and 1440px (1024 and 1920px too for layout changes), the rest once, dark only when
the app has a dark theme. The report goes into the task's analysis file as
`## QA (<HEAD>)`, with `HEAD` and the tree id it ran on.

### bgw-verify-setup

![bgw-verify-setup](assets/bgw-verify-setup.svg)

Writes the repo's verify profile in `~/.claude/bgw/verify/<repo>/`: how to launch the
app locally, check it, drive its endpoints, capture evidence, and clean up. The
other flows find the profile through `bgw-analysis-flow` and use it to call a changed
endpoint for real.

- It reads the start command, ports, test user and read-back from the repo, and asks
  you only what the code cannot tell it. It never invents credentials, and writes
  only the names of the environment variables that hold them.
- Launch refuses busy ports and records the launcher's PID. Cleanup stops that
  process tree, never a process by name, then checks the ports are free and the
  data is as before.
- Evidence keeps the status, the field checked and the stored value read back,
  never a whole response body with personal data.
- A profile is ready only after one run end to end. Run again on an existing
  profile, it checks every endpoint and ends clean, changed, or blocked; a product
  regression is reported, never written into the map.
- A repo with no app to run gets a `NONE` file with the reason instead, on your
  yes; an existing `NONE` is shown and replaced only if you say so.

### bgw-explain

![bgw-explain](assets/bgw-explain.svg)

Stops the work and explains, in simple Romanian. With no argument it recaps the
session: what was done, where it stands, what comes next, what to remember. With
one it explains that thing in the session's context: in short, how it works (as
steps, with a real example from the session), why it matters here, and what to
remember. About 250 words and at most 5 steps unless you ask for more; a small
Mermaid diagram only for an order of steps between two or more systems. Technical
terms stay in English with a Romanian gloss.

### bgw-linkedin

Turns a story or rough text into a LinkedIn post and its 1080x1350 image on the
design canvas. It looks for the idea in the NOTES vault first, then on the web,
with a link and a certainty tag for every fact. It generalizes every client,
employer and project name. It proposes 3 angles, then writes the one you pick with
one of five text templates and builds the image from seven layouts and four
monochrome themes. A log in `NOTES/LinkedIn/log.md` keeps the template, layout and
theme different from the last two posts. Runs only from Claude Code, because the
notes are on disk.

## Output style: bgw-plain

![bgw-plain](assets/bgw-plain.svg)

[`output-styles/bgw-plain.md`](output-styles/bgw-plain.md) makes every chat message
Romanian, short, and explained: the result first, then the mechanism in two to four
plain sentences, then the consequence when it matters. Anything that reaches a
repository or other people stays in English. It keeps Claude Code's coding
instructions (`keep-coding-instructions: true`).

Select it in Settings → Claude Code → Output style. It applies to new sessions.

## Global working agreement

[`claude/CLAUDE.md`](claude/CLAUDE.md) is the global `~/.claude/CLAUDE.md`: process,
communication, implementation, tests, and honesty rules for every project.

## Text checks

[`scripts/check-text.sh`](scripts/check-text.sh) checks a text-only change, such as an
edit to a skill, where no test suite exists. Write one check per line in a spec file,
then run `bash scripts/check-text.sh <spec>` from the folder the paths start in.

```
# =N FILE PHRASE: PHRASE occurs exactly N times (fixed string, wrapped lines joined)
=1 skills/bgw-task-flow/SKILL.md plan, challenge, implement
=0 skills/bgw-task-flow/SKILL.md research, plan, implement
# @N FILE TEXT: line N is exactly TEXT
@2 skills/bgw-task-flow/SKILL.md name: bgw-task-flow
```

Use `=1` for the new wording and `=0` for the wording it replaces, so text added next
to the old text still fails. It prints one PASS or FAIL per line, and exits 1 if any fail.
`bgw-task-flow` saves each step's spec in `~/.claude/analyses/<repo>/specs/<task>/`
and runs them all again before the PR.

A spec only proves the words are there. A skill change made because a review missed
something is also replayed: a fresh sub-agent reviews the missed PR again with the
changed skill, from a clone that holds only its two SHAs, and must catch the case.
A second, unrelated PR is replayed as a witness, to show the change adds no false
findings. Replays write to `~/.claude/bgw/replays/`, so `lesson-stats.sh` ignores
them. A process rule with no case to replay stays "verified as text only" until
its first real use.

## Tree id

[`scripts/tree-id.sh`](scripts/tree-id.sh) prints one hash for the working tree as it is
now: tracked files with their edits, plus new untracked files, without ignored ones.
The flows use it to check that a temporary change was fully reverted (the hash matches
the one taken before), and to name the exact code a piece of evidence ran on. It never
touches the real index or the files. `bash scripts/tree-id.sh [folder]`, exit 2 outside git.

## Heavy command queue

[`hooks/heavy-queue/`](hooks/heavy-queue/) lets at most three heavy commands run at once on
this machine, from all sessions and sub-agents together. Heavy means a test suite, a linter,
a type check, a build or an install. When too many ran together, the memory filled up and
all of them slowed down.

`heavy-queue.js` is a `PreToolUse` hook, a script Claude Code runs before each Bash command.
It puts `heavy-queue.sh` in front of a heavy command, and that waits for a free place:

```
pnpm test   ->   HEAVY_WAIT=240 . ".../heavy-queue.sh"; pnpm test
```

- The same tests run as before. The wait shows as `[heavy-queue] waited 52s`.
- After 4 minutes the command runs anyway, or after 20 when it runs in the background.
- A place is free again when the command's shell ends, also when it was killed.
- Not queued: PowerShell commands, custom scripts (`node walk.cjs`), watch modes, and a build
  followed by a server in the foreground. A command sent to the background with `&` gives its
  place back when the shell ends, not when the command does.
- Permission rules see the changed command. A session that asks before commands may ask about
  the added part, even when `pnpm test` is allowed.

`install.ps1` links the folder. Turn it on in `~/.claude/settings.json`, under `hooks`:

```json
"PreToolUse": [
  { "matcher": "Bash", "hooks": [
    { "type": "command", "command": "node \"$HOME/.claude/hooks/heavy-queue/heavy-queue.js\"", "timeout": 10 }
  ] }
]
```

`HEAVY_SLOTS` in the settings' `env` changes the three. Remove the entry to turn it off.
Tests, from Git Bash: `node --test hooks/heavy-queue/heavy-queue.test.js`.

## Install

```powershell
git clone https://github.com/bigdanweb/bgw-skills.git $HOME\Desktop\WORK\bgw-skills
& $HOME\Desktop\WORK\bgw-skills\install.ps1
```

The script links each skill folder into `~/.claude/skills`, the `output-styles` folder
to `~/.claude/output-styles`, and the heavy command queue into `~/.claude/hooks`, with Windows junctions, so editing a skill in the
repository changes it in Claude Code at once. It copies
`claude/CLAUDE.md` to `~/.claude/CLAUDE.md`. Anything it would replace is moved
to `~/.claude/bgw-backup-<timestamp>` first.

`CLAUDE.md` is a copy, not a link: edit it in the repository and run the script again.

## Credits

Some ideas are adapted from [mattpocock/skills](https://github.com/mattpocock/skills),
[cursor/plugins](https://github.com/cursor/plugins) (`pstack`) and a colleague's review
skills. The text and scripts here are written for this repository.
