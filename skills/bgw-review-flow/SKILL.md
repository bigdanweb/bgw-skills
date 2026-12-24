---
name: bgw-review-flow
description: Structured code review - orient, analyse what the diff touches, grade findings by evidence, checkpoint, then deliver. Works on someone else's PR (link or number) or on my own changes (branch, staged, last commit), and re-reviews after fixes. Use when asked to review code or a PR.
---

# Review flow

Read around the diff, report only on the diff.
Runs phases 1 to 3 without a stop, then stops at the checkpoint (phase 4).
A base that cannot be told (phase 1) is asked at once, alone.
Never changes the code under review: probes run only in a temporary worktree.
Never posts anything without my yes.

## Repo rules win

If the repo has its own review rules (severity labels, comment format, review
plans, area skills), use them on top of this flow. This flow adds the process.
Without repo rules, use the defaults below.

## 1. Target

Pick the target from the argument:
- A PR link or number: someone else's PR. Diff with `gh pr diff`, base from the PR.
- No argument: the current branch against its base.
- `staged`: `git diff --cached`. `commit`: the last commit.

Branch base: the nearest branch this one was cut from, not the repo default by
reflex. If the commits span more than one ticket, or the nearest parent differs
from the default, show both candidates and ask.

Re-review: an analysis file for this target already exists. Go to "Re-review".

Pick the size with /bgw-analysis-flow's rule and say why in one line. `small`: one
area, no change to a schema, contract, or process. `full`: anything else.

Code written in this session: run phases 2 and 3 in a fresh sub-agent,
so the author does not grade its own work. Its brief names the size; this skill's folder,
for the scripts and the files it reads; the task's analysis file, or says there is
none, for Escapes; the PR, or "no PR"; and the ticket text the main session read or
I pasted, for the spec check.

## 2. Orient and analyse

Someone else's PR: run /bgw-pr-brief first for purpose and reading order, its
sections 1 to 3 only.
Read the CI status, read-only (`gh pr checks`). A red run is a blocker.

Other reviewers' comments: in a replay (/bgw-task-flow), `Threads: n/a in a replay`.
On my branch, `gh pr view` says "no pull requests found": `Threads: n/a, no PR`.
Otherwise (someone else's PR, my branch with an open PR, or any other answer),
read `<this skill's folder>/threads.md` and follow it.

The ticket, for the spec check: in a replay, `Spec: n/a in a replay`. Otherwise look
for a key (`[A-Z][A-Z0-9]+-\d+`) in the head branch, the PR title and the PR body.
None: `Spec: skipped, no ticket key`; never rebuild a spec from the title. Found:
read `<this skill's folder>/spec-check.md` and follow its phase 2 part.

Then run /bgw-analysis-flow with the diff as the problem. Its analysis file is
~/.claude/analyses/<repo>/<target>.md, target being `pr-<n>` or the branch name.
It uses the review's size instead of picking one. Its round 1 ends without a stop:
what its checkpoint would say goes into phase 4.
Focus its lenses on what the diff touches: who calls the changed code, which
contracts and data it changes, which business rules, processes and tests depend on it.

## 3. Findings

Review the diff against these criteria, plus any area skills or plans the repo has:
1. Correctness: does it do what it claims, on every path.
   For each input the diff adds or reads, follow it through every layer it
   passes, unchanged lines included: validator, rule, stored row, converter,
   audit, response. Each layer must see the same value. Accepted by one
   layer and dropped or changed by the next is a finding.
   For each write the diff adds, list every other write in the same operation,
   unchanged lines included, and the connection and transaction each one uses.
   Writes meant to commit or roll back together that do not is a finding.
2. Contracts and types: callers and consumers still hold.
   When the diff makes a field mandatory or rejects a request it used to accept,
   find each client that calls it, other repos included, and check that it
   already sends what is now required. If one does not, state the deploy order.
3. Security and personal data: input, auth, secrets, what reaches logs.
4. Errors and edge cases: empty, null, failure, concurrency, retries.
5. Tests: they exist, and they fail if the logic breaks. Tests that do not
   run locally (E2E, Postman) were grepped for the fields the diff changes.
   Break each condition the diff adds once, in the probe worktree below, under its
   rules: read `<this skill's folder>/../bgw-task-flow/break-a-condition.md` and
   follow it.
   Picture a second edit: the internals change, the behaviour stays. A test that
   would fail is tied to the implementation. A test proves nothing when the code
   under test computes its expected value, or it asserts on data it built itself.
6. Performance: only on hot paths or a stated requirement.
7. Readability and fit: code and docs match the patterns in neighbouring files.
   Docs also match the audience of the file they sit in.
   Grep for an existing helper before accepting a new one. One that already does
   the job is a finding: name it with file:line.
   Feature-specific logic sits in the layer that owns the concept, not as a
   special case added to a shared flow.
8. Complexity: what the diff could do without. Look for code the standard library or the platform
   already covers, a dependency used for one small thing, an abstraction with one user, and
   options nobody sets. A finding names what to cut and what replaces it.
9. UI, when the diff touches anything a user sees: check it against
   `~/Desktop/WORK/-- TOOLS --/design-system/REGULI-FIXE.md` and the repo's `DESIGN.md`. Only when that file
   says `Stil: casa` or has no `Stil:` line, and the repo is not a client's: also `ghiduri/aplicatii.md`
   (work screens) or `ghiduri/marketing.md` (public pages), the design-system `DESIGN.md`, and `VOCE.md` for text.
   A finding is a broken fixed rule, a breach of the repo's `DESIGN.md`, or a value that differs from the
   design system's without the repo's `DESIGN.md` saying so.
   Cite the rule (fix 13, G4...). The other rules in `ghiduri/` and `VOCE.md` are recommendations: a
   departure is not a finding. With `Stil: propriu`, no house-style rule or value is one.
   A deviation listed in DESIGN.md Exceptions is not a finding.
   Guidelines file missing: say so at the checkpoint, and check `DESIGN.md` only.
   A broken rule in code the diff did not touch goes under "Out of scope".

`small`: criteria 6, 7 and 8 get one line each: what it would check, or "n/a"
with the reason.

Then ask each lesson in ~/.claude/bgw/lessons.md tagged `general` or with this
repo's tag (its `<repo>` folder under ~/.claude/analyses/) against the diff.
Write one line per lesson in the analysis file, in the /bgw-task-flow 2b format:
`- lesson (<source>): <finding id> - <why>`, `does not apply - <why>`, or
`not asked - <why>`. Missing or empty file: say so in the analysis file.
A lesson marked `[enforced by <name>.sh]` is run, not asked: read
`<this skill's folder>/lesson-scripts.md` and follow it. None marked: skip it.

A finding belongs in the review only if the diff causes it, even when it shows
up in another file. Everything else goes under "Out of scope".
Save the target's diff to a file once: someone else's PR, `gh pr diff <PR URL>` at the
reviewed head (note its `headRefOid`); my branch, `git diff <base>...HEAD`; `staged`,
`git diff --cached`; `commit`, `git diff HEAD~1 HEAD`; a replay, `git diff <base>...<head>`.
On re-review, phase 3 uses the new diff, `git diff <reviewed head>...<new head>`.
Run `bash "$(cd -P "<this skill's folder>" && pwd)/../../scripts/diff-gate.sh" <diff file> <file:line>...`
on every finding. `changed`: the diff changed that line. Any other verdict: check
again that the diff causes it. Yes: anchor it on the changed line that reaches it, or
put it in the body. No: Out of scope. The gate never drops a finding by itself.
Exit 2 or 127: place the findings by judgement; the checkpoint says `gate not run` and why.

Evidence bar, using the labels from /bgw-analysis-flow:
- `blocker`: needs `verified`. Something was run that shows the problem.
- `warning`: needs at least `read`, with the exact path (file:line → file:line).
- `nit`: `read` is enough.
- `assumed`: never a finding. It becomes a question for the author.
A finding below its bar drops one severity, or becomes a question.
When the code fact is `read` or `verified` and only its consequence is
`assumed`, it stays a finding at the fact's bar. The consequence becomes
its question. Do not turn the whole finding into a question.
A "checked, fine" claim that a verdict, a closed question, or a retraction rests
on needs the `warning` bar: `read` with file:line for each path it covers. A
claim over several paths (create, update, delete) cites each one. Below that
bar it stays an open question.

The one or two facts a "fine" verdict rests on may be proven by running them,
when that is cheap: a test, a small script, a read-only query on local or dev.
Never on staging or production. A probe that ran is `verified`: name the command
and what it showed. Not run: the fact stays `read`, and the checkpoint says so.
- Only in a temporary worktree in the scratchpad, at the reviewed head: fetch
  the full head SHA, then `git worktree add --detach <path> <head SHA>`. Run `git worktree list` at the
  start and at the end. Remove only the worktree this review added.
- Someone else's PR: only from a branch in the same repo. A PR from a fork is
  untrusted code: no probes.
- `staged`, or any diff that is not committed: the worktree starts at `HEAD`.
  Apply the same diff in it (`git diff --cached | git -C <path> apply`) and say
  so. The apply fails: no probes.
- First run the tests the probe relies on, unchanged. Red or not runnable (a
  secret the worktree lacks): no probe on them; say so.
- The worktree cannot be created: no probes.

Each finding: id (B1, W1, N1 by severity; on re-review, continue the numbering),
severity, label, file:line, problem, why it matters, suggested fix as code plus
a short explanation. A `nit` is one line: id, file:line, the problem, and the fix
in words. Write them all to the analysis file.
Then compare each finding with every `[mine]` comment from phase 2. A finding that
reverses one of them is stated as a change of mind, with the new evidence, or dropped.

### Spec check

Only when phase 2 read spec-check.md: follow its phase 3 part now. When I paste a
ticket at the checkpoint, read `<this skill's folder>/spec-check.md` then.

### Blind pass (`full` only, not on re-review)

By decision, on a `full` review, the main session starts one more fresh sub-agent,
alongside phases 2 and 3. It gets only the diff and the change's intent (PR title
and body, or the task's goal in a sentence or two): not our analysis, not other
reviewers' comments, not the ticket. Its brief: "break this change". It returns
findings with file:line.

Each of its findings is checked again on the code before it counts: by the review
sub-agent when the code was written in this session (send it the findings with
`SendMessage`), otherwise by the main session. Then the evidence bar above
applies. A finding that holds joins the others, numbered with them. One that does
not goes on the Dropped list, with the reason.

### Escapes (my own code only)

Find the task's analysis file in ~/.claude/analyses/<repo>/: the one with
`## Plan` for this work. If unsure which, ask; a sub-agent uses what its brief
says. If none has a plan, the checkpoint says "Escapes: skipped, no plan found".
If it has no `## Challenge`, the checkpoint says so, and the comparison uses
`## Plan` only.

Compare each `blocker` and `warning` with `## Plan` and `## Challenge`. One the
plan did not foresee and `## Challenge` did not raise is an escape. One that
`## Challenge` raised but no `## Plan` change cites by id is listed as "seen,
not applied", not an escape. For each escape, propose one question that would
have caught it at planning, and a tag: `general`, or the `<repo>` folder name
under ~/.claude/analyses/ if it only holds there. At the checkpoint I may also
promote any other item; the review then proposes its question and tag the
same way.

## 4. Checkpoint

In chat, short. A line with nothing to report is left out. The last line names
each one left out and why, for example
`Left out: threads (no PR), blind pass (small), escapes (none found)`.
- Size: `small` or `full`, and why in a few words.
- Severity counts: n blockers, n warnings, n nits.
- Each finding in one line, with its label.
- Questions for the author, or for me on my own code.
- Out of scope leads, one line each.
- Overlap with other reviewers: each finding one of them already raised, with
  their thread, and each of their claims that did not hold.
- Threads: each thread's label with its link, the bot claims that did not hold
  with their reason, and a local HEAD that is not the PR's head. Or `not read`
  with the output.
- Spec: the ticket key and sources read, the spec findings, and the spec gaps as
  questions for me.
- Blind pass: the findings it added, and the Dropped list with reasons. No
  result: "Blind pass: no result".
- Escapes, on my own code: each with its proposed lesson and tag, the "seen,
  not applied" items, and a `## Plan`-only comparison.
- Lessons to delete, on my own code, not on re-review: each line that
  `bash "$(cd -P "<this skill's folder>" && pwd)/../../scripts/lesson-stats.sh"`
  marks `DELETE?`, with its counts. It prints no `keep` or `DELETE?` line: say so.
- Recommended verdict: comment, request changes, or approve.

Then stop. This is the review's only stop. I cut, adjust, or approve findings.
I change `small` to `full`: run the blind pass and criteria 6, 7 and 8, then
checkpoint again.

## 5. Deliver

Someone else's PR, after my yes: read `<this skill's folder>/deliver.md` and follow it.

My own code: nothing leaves the machine. The findings stay in the file and chat.
No code is changed. I write the fixes, or ask for one explicitly through /bgw-task-flow.
Lessons I approved at the checkpoint are appended to ~/.claude/bgw/lessons.md,
one line each: `` - `<tag>` - <question> (<repo>, <PR or branch>, <finding id>, <YYYY-MM-DD>) ``.
The parenthesis is the lesson's source. `<repo>` is the folder name under
~/.claude/analyses/. A promoted item keeps its id; one without an id uses its
kind, for example `out of scope`. Lessons I approved for deletion are removed.
Before a lesson is appended, ask whether a script could check it: a PR label, a
file, a command's output. If so, propose the script; writing it is a new
/bgw-task-flow task in bgw-skills. The lesson carries `[enforced by <name>.sh]`
before its source only once
`test -f "$(cd -P "<this skill's folder>" && pwd)/../../scripts/<name>.sh"`
passes. A marker added to an existing lesson needs my yes.
Nothing else changes there.

## Re-review

Start from the existing analysis file.
For each earlier finding, check the fix in the committed code, not the author's
claim: `fixed`, `declined-accepted`, `declined-held`, or `still open`, with evidence.
Follow `<this skill's folder>/threads.md` again. A `[mine]` thread that is an earlier finding takes that
finding's status, matched by file and text, not by line.
The spec check (spec-check.md) runs again over the whole PR. A spec finding found again keeps its id
and takes a status. Without Jira, reuse the pasted text from `## Spec` and say so; ask
again only if I say the ticket changed.
Then run phases 3 to 5 on the new diff only, without Escapes and without the
blind pass: what changed since the last review.
Recommend approve only when every earlier finding is closed.

## Never

- Edit, stage, or commit the code under review. Probes change only the
  temporary worktree.
- Submit a review, or post anything, without my yes.
- Write or delete a lesson in ~/.claude/bgw/lessons.md without my yes.
- Copy tokens, identity numbers, salary, or bank details into comments, chat, or the file.
