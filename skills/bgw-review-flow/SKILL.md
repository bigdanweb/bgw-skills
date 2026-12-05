---
name: bgw-review-flow
description: Structured code review - orient, analyse what the diff touches, grade findings by evidence, checkpoint, then deliver. Works on someone else's PR (link or number) or on my own changes (branch, staged, last commit), and re-reviews after fixes. Use when asked to review code or a PR.
---

# Review flow

Read around the diff, report only on the diff.
Runs in phases. Stop and wait for confirmation between every phase.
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

Code written in this session: run phases 2 and 3 in a fresh sub-agent,
so the author does not grade its own work. Its brief names this skill's folder,
for the scripts; the task's analysis file, or says there is none, for Escapes; the
PR, or "no PR"; and the ticket text the main session read or I pasted, for the spec check.

## 2. Orient and analyse

Someone else's PR: run /bgw-pr-brief first for purpose and reading order.
Read the CI status, read-only (`gh pr checks`). A red run is a blocker.

When the target has a PR (someone else's, or my branch with an open PR), read what
other reviewers already left:
`bash "$(cd -P "<this skill's folder>" && pwd)/../../scripts/review-threads.sh" <PR URL or owner/repo#n>`.
Given a bare number, build `owner/repo#n` from the PR's repository first.
No PR: `Threads: n/a, no PR`, only when `gh pr view` says "no pull requests found".
Any other error, exit 2, or exit 127 (then the `ls` check from phase 3's lesson
scripts too): `Threads: not read`, with the output, at the checkpoint.
In a replay (/bgw-task-flow): `Threads: n/a in a replay`.

Each comment by another reviewer, in a thread, a review body or the Conversation tab,
is a claim to check, not a finding to copy. Judge it on the commit it was written on
(its `@<sha>`), at the `warning` bar: `read` with file:line for each path it covers.
A reply's `@<sha>` is the commit its thread was opened on; the reply may describe a later one.
A part only the ticket, the data or another repository can settle is `not checked`, with
why; it never counts as not holding.
Write in the analysis file which ones hold and which do not, with evidence. A claim in a
review body or the Conversation tab gets that verdict only, no label.
Bots get the same bar. A bot claim that does not hold goes only on the checkpoint's
`Threads:` line, with its reason and file:line.
Then label each thread at the PR's head:
- `fixed`: file:line at the head shows the change. A commit alone is not enough.
- `declined-accepted` or `declined-held`: no change; the reply's reason holds, or not.
  A reply that gives a reason makes it `declined-*`, even if part of the claim stays
  open. A reason that cannot be checked makes it `still open`, the reason `not checked`.
- `still open`: the claim holds and the head does not do it, resolved or not. When it
  waits on an answer no commit can give (a question for the PO, a deploy order), write
  `still open (waiting on <who>)`, so it does not read as ignored.
- `no claim`: only the author's notes or a bot status, no reviewer claim.
Read every comment, the middle ones too. Resolved is a click, not evidence. For an
outdated thread, find the code by its symbol, not by the line number.
For `still open`, `declined-held`, and a human's claim that does not hold, propose a
reply on that thread, with the evidence. Proposals stay in chat and the file; I post them.
My own threads (`[mine]`) go through the same steps. On my branch, when the local HEAD
is not the PR's head, say so at the checkpoint; the labels use the PR's head.
Identity numbers, salary and bank details from comments never reach the file or chat;
mark each cut, for example `[CPR removed]`.

Read the ticket for the spec check. Its key comes from the head branch, then the PR
title, then the body (`[A-Z][A-Z0-9]+-\d+`). A key found only in the body may be a mere
mention: read its sentence before taking it. Several keys in the branch or title: the
spec is all of them. No key: `Spec: skipped, no ticket key`; never rebuild a spec from
the title. Through the Atlassian tool, read the description, every comment, and the
parent or epic when the ticket is thin; also the PR body, for scope the author declared.
No tool or no access: `Spec: skipped, Jira not reachable` (or the error), and ask me to
paste the ticket or to authenticate with /mcp. Pasted text is `told`. Write the sources
read under `## Spec` in the analysis file, with how many ticket comments came back
against the ticket's total; any missing is a source not read.
In a replay: `Spec: n/a in a replay`.

Then run /bgw-analysis-flow with the diff as the problem. Its analysis file is
~/.claude/analyses/<repo>/<target>.md, target being `pr-<n>` or the branch name.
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
   Break each condition the diff adds (filter, join key, bound, validation) once,
   in the probe worktree below, under its rules. Take
   `bash "$(cd -P "<this skill's folder>" && pwd)/../../scripts/tree-id.sh" "<path>"`.
   Use the folder the "Base directory for this skill" line gives, as written, or
   else the folder of the SKILL.md you read: bash does not expand `~` inside quotes.
   Remove the condition there, run its tests: one must fail. Revert by hand, never
   with `git checkout`, and check the tree id is the one taken before. It differs:
   stop, and show `git status` and the diff. tree-id exits non-zero or prints no
   id: before the removal, skip it; after the revert, stop as when the id differs.
   Say so. No test fails: a finding, the
   condition has no test. No worktree: the condition's coverage stays `read`.
   Picture a second edit: the internals change, the behaviour stays. A test that
   would fail is tied to the implementation. A test proves nothing when the code
   under test computes its expected value, or it asserts on data it built itself.
6. Performance: only on hot paths or a stated requirement.
7. Readability: code and docs match the patterns in neighbouring files. Docs
   also match the audience of the file they sit in.
8. Complexity: run `ponytail:ponytail-review` as a lens.
9. UI, when the diff touches anything a user sees: check it against
   `~/Desktop/WORK/app-ui-guidelines.md` and the repo's `DESIGN.md`.
   Cite the rule id (R1, G4...). A deviation listed in DESIGN.md Exceptions is not a finding.
   Guidelines file missing: say so at the checkpoint, and check `DESIGN.md` only.
   A broken rule in code the diff did not touch goes under "Out of scope".

Then ask each lesson in ~/.claude/bgw/lessons.md tagged `general` or with this
repo's tag (its `<repo>` folder under ~/.claude/analyses/) against the diff.
Write one line per lesson in the analysis file, in the /bgw-task-flow 2b format:
`- lesson (<source>): <finding id> - <why>`, `does not apply - <why>`, or
`not asked - <why>`. Missing or empty file: say so in the analysis file.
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
a short explanation. Write them all to the analysis file.
Then compare each finding with every `[mine]` comment from phase 2. A finding that
reverses one of them is stated as a change of mind, with the new evidence, or dropped.

### Spec check

Judge the diff against the ticket from phase 2, in its own section. Four kinds only:
`missing` (asked, not built), `partial` (built for the stated case, not for another
case the requirement covers), `unasked` (built, not asked), `wrong` (looks built, does
not satisfy the requirement). Each quotes the requirement exactly, with its source;
identity numbers, salary and bank details are cut and marked, for example `[CPR removed]`.
Judge the PR against its own ticket, not the whole epic. A mechanical sweep the ticket
asks for is not `unasked`; `unasked` is usually a nit, higher when it widens a shared path.
A vague or contradictory ticket is a spec gap: a question for me, never a finding
against the author. Same evidence bar and ids as the other findings, ordered only
within this section, never ranked against the code findings.
On my own code, once the code findings are written, read the task's plan as a source
too: the last `## Plan` and the `told` decisions, not the facts or `## Challenge`.
When I paste the ticket at the checkpoint, run this section then (on my own code,
through `SendMessage` to the same sub-agent), and stop at a short checkpoint for Spec only.

### Blind pass (not on re-review)

By decision, the main session starts one more fresh sub-agent, alongside phases
2 and 3. It gets only the diff and the change's intent (PR title and body, or the
task's goal in a sentence or two): not our analysis, not other reviewers'
comments, not the ticket. Its brief: "break this change". It returns findings with file:line.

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

In chat, short:
- Severity counts: n blockers, n warnings, n nits.
- Each finding in one line, with its label.
- Questions for the author, or for me on my own code.
- Out of scope leads, one line each.
- Overlap with other reviewers: each finding one of them already raised, with
  their thread, and each of their claims that did not hold.
- Threads: each thread's label with its link, the bot claims that did not hold
  with their reason, and a local HEAD that is not the PR's head. Or `n/a, no PR`,
  `n/a in a replay`, or `not read` with the output.
- Spec: the ticket key and sources read, the spec findings, and the spec gaps as
  questions for me. Or why it was skipped. Never left out.
- Blind pass: the findings it added, and the Dropped list with reasons. No
  result: "Blind pass: no result". On re-review: "Blind pass: n/a on re-review".
- Escapes, on my own code: each with its proposed lesson and tag, the "seen,
  not applied" items, and any skipped or `## Plan`-only line.
  On re-review: "Escapes: n/a on re-review".
- Lessons to delete, on my own code, not on re-review: each line that
  `bash "$(cd -P "<this skill's folder>" && pwd)/../../scripts/lesson-stats.sh"`
  marks `DELETE?`, with its counts, or "none". It prints no `keep` or `DELETE?`
  line: say so.
- Recommended verdict: comment, request changes, or approve.

Then stop. I cut, adjust, or approve findings.

## 5. Deliver

Someone else's PR, after my yes:
- Check for an existing pending review of mine first. If one exists, do not
  create a second or touch it. Print the findings in chat instead.
- Is the PR's head (`gh pr view --json headRefOid`) the reviewed one? If not, stop:
  "head moved from <a> to <b>". Nothing was posted, so it is still the first review:
  run phase 3 again over the whole PR at the new head, keep the ids, and checkpoint again.
- Run diff-gate.sh on the whole PR's diff with every inline anchor (`path:start-end`
  for a multi-line comment, `:LEFT` for a deleted line). Exit 1: move each one that
  fails into the body, or fix its anchor, and run it again. Exit 2 because the diff is
  missing (HTTP 406, empty): a body-only review, no inline comments, and say so. Exit 2
  for any other reason, or 127: create nothing; print the findings in chat.
- Stage a pending review: inline comments on anchorable lines, the rest and the
  summary in the body. Omit the event, so it stays a draft. I submit it.
  Build `comments[]` one to one from the gate's `payload` lines.
- GitHub rejects it (HTTP 422): print the findings in chat. No partial review, and no
  retrying piece by piece.
- Follow the repo's comment format where it has one.
- A finding another reviewer already raised is not repeated. Propose a reply on
  their thread instead, with only what we add.
- A `missing` spec finding goes in the body: it has no line. Spec gaps never go on the PR.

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
Run review-threads.sh again. A `[mine]` thread that is an earlier finding takes that
finding's status, matched by file and text, not by line.
The spec check runs again over the whole PR. A spec finding found again keeps its id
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
