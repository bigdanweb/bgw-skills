---
name: bgw-debug-flow
description: Structured debugging workflow - reproduce, hypothesise, prove the cause, fix with a regression test, summarize. Use when something is broken, throwing, red in CI, or behaves differently than expected and the cause is not yet known.
---

# Debug flow

Phases 1 to 3 run once, until the cause is proven.
Phase 4 loops, once per step from the phase 3 fix plan.
Phase 5 runs at the end, over the final diff. A red E2E in the touched area
sends the bug back to phase 4; the summary is still written once.
The size is the one /bgw-analysis-flow picked: `small` or `full`.

Always stop before the PR is opened. Before that, stop only for a decision that is
mine, as "When to stop" in `<this skill's folder>/../bgw-task-flow/SKILL.md` defines it,
and when the bug cannot be reproduced or its cause cannot be proven. The rest goes on,
with a short progress message after phases 1 and 3.
The steps of phase 4 also stop when a check stays red, a step cannot be verified, or a
step shows the plan is wrong.
I ask for step by step: stop after phase 1 and after phase 3 as well.
No fix before the cause is proven in phase 3.

## 1. Reproduce

Run /bgw-analysis-flow first. Its round 1 ends without a stop, and its one
observation of the behaviour is the first run of the loop below. What its checkpoint
would say joins phase 1's output.
Phases 2 and 3 start from the analysis file it wrote.

Collect the exact symptom: error text, stack, URL or command, environment, time.
Build a loop that shows the bug on demand: a failing test, a script, a command,
or a browser path. Make it as small and fast as you can.
The loop may drive the app live, locally, when the bug is in an endpoint and the
analysis file names a verify profile. Only for this loop. Follow the profile's
sections in order: Launch, Doctor, Drive, Evidence (the response, and the stored
value read back), Cleanup.
- Never drive an instance you did not start. Launch finds the profile's ports
  busy: no drive.
- Cleanup runs before phase 1 ends, and after any failure. It stops only the
  process tree it started, never by name, then checks the ports are free and the
  data is as before.
- No profile, or a part fails: name what failed, and build the loop another way.
Find what differs between where it breaks and where it works:
environment, versions, data, user, feature flags.
Cannot reproduce: say so, list what you tried, and stop. Do not guess a fix.
Name anything you could not access instead of guessing around it.

Output, plain language, no code:
- Symptom: what is observed, quoted exactly.
- Repro: numbered steps, and how long one run takes.
- Works vs breaks: the differences found.

## 2. Hypothesise

List two to four candidate causes, ranked.
For each: the evidence for it, the evidence against, and one check that rules it out.
Run the cheapest checks first.
Change one thing at a time. Revert anything that did not help.
Temporary logging only where a check needs it. Track it for removal in phase 4.

Output: the ranked list, which checks ran, and what each showed.

## 3. Prove the cause

The cause is proven when you can switch the bug on and off through it.
"This line looks wrong" is not proof.
Look for the root cause, not only the place where it surfaced.
Ask whether the state that produced the symptom should ever exist. If not, a guard,
a retry, a caught error or a clamped value where it surfaced only hides the bug:
find what produced that state, and fix that.

Output, plain language, no code:
- Cause: what is actually wrong, and why it produces the symptom.
- Evidence: the check that proved it.
- Blast radius: what else shares the cause.
- Fix plan: numbered steps, each with its regression test and doc impact.

Write the fix plan into the analysis file as `## Plan`. The chat is not the plan.
A `full` bug, or a plan with more than one step: before phase 4, a fresh sub-agent
challenges it. Read section 2b of `<this skill's folder>/../bgw-task-flow/SKILL.md`
and follow it, with this plan. Its brief gives this skill's text, not task-flow's:
task-flow's phase 2 plan shape does not apply. A plan without the dependencies
table is not a finding here; a failure path the plan misses is still a `warning`,
with its source. 2b's "phase 3" is phase 4 here.

## 4. Fix (per step)

Write the regression test first. Run it. It must fail, for the reason from phase 3.
Smallest diff that fixes the cause. Match the patterns already in those files.
Run the test again: it passes. Run the suite: everything except E2E. E2E does
not run here; it runs once, before the PR, in phase 5.
Run the phase 1 loop again, on the same surface: the same command, endpoint, or
browser path. Quote its output from before the fix and after: it failed, now it
passes. Inconclusive, or a pass on another surface, is not a pass. A loop that
is an E2E test runs again in phase 5 instead. A live loop follows the phase 1
rules, Cleanup included.
Break each condition the fix adds once: read
`<this skill's folder>/../bgw-task-flow/break-a-condition.md` and follow it.
Unrelated failures: don't fix them. Go on, and list them at the PR stop.
Remove the temporary logging from phase 2.
End with an explicit line on what you verified and what you could not.
Each result names the code it ran on: `git rev-parse --short HEAD` and the tree id.
A result whose tree id is not the current one covers older code. Run it again
before calling the step done.
When the step is verified, commit it: the step's files only, the step's title as
the message. Never push here.

A step shows the plan is wrong (a fact it rests on does not hold, or the step
cannot be done as written): stop. Revise `## Plan` and say what changed and why.
A plan that was challenged gets a fresh 2b round on what changed before the next step.

If the bug is user-facing, /bgw-qa-walk runs once, before the PR (phase 5).

## 5. Summarize (once)

### Before the PR

Read `<this skill's folder>/../bgw-task-flow/before-the-pr.md` and follow it, then the
summary below. The PR stop says what /bgw-task-flow's "Opening the PR" lists.

### Summary

Write the summary into the analysis file as `## Summary`. No docs/<bug-name>.md.
Aim it at both a future developer and a future Claude session with no context:

- Symptom: what users or callers saw.
- Cause: what was wrong, and how it was found.
- Fix: what changed, and the test that now guards it.
- Why it was not caught earlier, and what would catch it next time.
- A Mermaid diagram of the failing path, before and after the fix, only when the
  path branches or has more than one actor, and never for a `small` bug.
- Adjacent items, one line each, grouped: good-to-know / should-change /
  must-change. Things you noticed but correctly did not fix.

Concise throughout. No detail unless asked.

## By kind of bug

Apply the section that matches, on top of the phases above.

### UI / browser

- Reproduce in the browser. Read console and network on the failing path.
- Hydration errors: compare the server-rendered HTML with what the client renders.
- Rule out the client state: clean profile, no cache, cookies, or extensions.
- Screenshot the broken state and the fixed state.

### Server / BFF / API

- Find the failing request in the logs by time or correlation id.
- Call the endpoint directly and compare with what the client actually sent.
- Check the upstream response on its own: is the bug ours or theirs?
- Auth or session: check token expiry, cookie flags, clock skew, environment config.
- Never copy tokens, identity numbers, salary, or bank details into chat, logs, or docs.

### CI / build / tooling

- Read the failing step's log from its first error, not from its last line.
- Compare versions between CI and local: runtime, package manager, lockfile.
- Rerun once to tell flaky from broken. Flaky is still a bug.
- Reproduce locally with the exact CI command, not a similar one.
