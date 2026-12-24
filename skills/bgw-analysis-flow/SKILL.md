---
name: bgw-analysis-flow
description: Deep analysis of a problem before implementing or debugging - code, data, business logic, processes, history, tests, failure modes - in rounds, with every claim labelled by its evidence. Use when a task or bug must be understood before planning, or on its own to understand a PR, ticket, flow, or process.
---

# Analysis flow

Understand the problem completely before anything is planned or changed.
Runs in rounds. Run on its own, it stops and waits for confirmation after every round.
When /bgw-task-flow calls it, a round stops only for a decision that is mine, as that
flow's "When to stop" defines it. No such decision: take the open branches a decision
claim depends on, and end when the verdict is complete. What would have waited for my
yes (the facts file draft, a NONE file) waits for the next stop.
When /bgw-review-flow calls it, it uses the review's size, and round 1 ends
without a stop: the review's checkpoint carries it.
When /bgw-debug-flow calls it, round 1 ends without a stop, and its one
observation is the first run of the repro loop: phase 1's output carries it.
When /bgw-task-flow starts from an improve brief, it uses the size task-flow gives.
No plan, no fix, no implementation here. Those belong to the flow that called this.

## Setup

- Restate the problem in one or two plain sentences.
- Pick the size and say why in one line. `small`: one area, no change to a
  schema, contract, or process. `full`: anything else. I may change it at the
  first checkpoint.
- Record `git status` as the starting state.
- `<repo>` is the main checkout's folder name, also from a worktree:
  `basename "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"`.
  Outside a git repo, the current folder's name. Every bgw flow uses this name.
- Create the analysis file: ~/.claude/analyses/<repo>/<task>.md.
  Task name: the ticket key if there is one, else a short kebab-case slug.
  Update it after every round. It is the source of truth, not the chat.
- Look for the repo's verify profile: ~/.claude/bgw/verify/<repo>/README.md.
  Found, with Ports, Launch, Doctor, Drive, Evidence, Cleanup and Helpers
  sections: write its path in the analysis file; the calling flow verifies live
  with it. No README.md but a NONE file there: write "no verify profile: <the
  reason in NONE>" and say nothing more. Neither, or a section missing: say so at
  the first checkpoint and point to /bgw-verify-setup. A repo with no app to run gets a NONE file holding
  the reason instead, written on my yes.
  This flow never starts the app.
- Read the facts file: ~/.claude/bgw/verify/<repo>/facts.md. Missing or a line missing:
  draft the missing lines from what you can verify, label each one, and show the draft at
  the first checkpoint. It is written on my yes. Its lines: Deploy, Branches, Databases
  (one per environment), E2E (suite and command, or what replaces it), Monitoring.
- A question that blocks the whole analysis (which of two flows is the real one,
  which environment): ask it immediately, alone. Everything else waits for the checkpoint.
- A bug reported without its error text, which you cannot read yourself (logs, console,
  CI): ask for it the same way, before the first observation.

## Evidence labels

Every claim carries exactly one:
- `verified`: ran something and saw the result. Name what was run.
- `read`: read code or docs. Not executed. Code is cited as file:line.
  A sub-agent's summary is `read (sub-agent)`.
- `told`: from me, or written in the ticket.
- `assumed`: a guess. Say why it seems likely.

Reading code is not verification. Sub-agent findings are always `read (sub-agent)`.

## Round 1: the lenses

For each lens, write the questions it raises, then answer them or mark them open.
`full`: every lens in full. `small`: lenses 1, 3 and 6 in full; every other lens
gets one line, what it would check or "n/a" with the reason. Never skip one silently.

1. Code: callers, callees, data flow, state, caching.
2. Data and contracts: types, schemas, APIs, database, what goes in and out.
3. Business logic: rules, edge cases, who is affected and what they see.
   Should this state or code exist at all?
4. Processes: CI, deploy, feature flags, translations, approvals, other teams.
5. History: git log and blame, earlier PRs and tickets. Why is it like this?
6. Tests: what the current tests cover, and what they miss.
7. Failure modes: errors, concurrency, security, personal data.

Round 1 covers level 1 (the code touched directly) and level 2 (its direct
callers, callees, and consumers). Deeper levels wait for later rounds.

Observe the behaviour the problem is about once, where it runs without starting
the app: a test, a script, a read-only query on dev, a page already running.
Write what ran and what it showed, as `verified`. It cannot run: say why.

Once lens 1 names the files and symbols touched, grep ~/.claude/analyses/<repo>/
for them, this analysis file excluded. Read the verdict and summary of the five
newest matches, and give the count of the rest.
A fact taken from them is `read` until it is re-run on HEAD. No match: write
"no earlier analyses". Skip this when /bgw-review-flow called this flow, so the
reviewer forms its findings without earlier analyses.

Before asking me anything, try to answer it yourself: code, history, tests,
running it. Ask me only what the system cannot tell you: intent, business
rules, priorities, access. For a new feature, the first checkpoint's batch starts
with its constraints, unless already told: where it runs, which external services
are allowed, money (who pays, what it costs), legal or privacy limits, what must
not change.

## Later rounds

Only the branches I pick at the checkpoint, or, when the round did not stop, the ones a
decision claim depends on. One level deeper per branch.
Same labels, same file. Do not repeat the lenses that were settled.

## What it may do

Without asking:
- Read anything in the repo. Run tests, typecheck, lint.
- Read-only git and gh. Read-only database queries on dev and test.
- Open local or dev pages in the browser. Read logs.
- Write scripts in the scratchpad.
- Temporary changes in the repo, such as debug logging or a probe. List each one
  in the analysis file. Remove all of them before the checkpoint, and confirm
  `git status` matches the starting state.

Ask first: anything on staging or production, sending a message, writing to Jira,
GitHub, Slack or any external system, staging or committing.

Never copy tokens, identity numbers, salary, or bank details into chat or the file.

Sub-agents: the main session drives and connects the lenses. Use a sub-agent only
for a broad search (every caller of X, a module's history), with a narrow brief.
It returns conclusions, not file contents.

## Checkpoint (end of every round)

In chat, short:
- What this round found, with labels.
- Decision claims not yet `verified` or `told`, each with what would settle it.
- Questions for me, in one batch, each with your recommended answer.
- Open branches: the level each needs and what it would settle. Recommend which to take.
- Temporary changes: all removed, `git status` matches the start.

Then stop, or go on as the top of this skill says.

## Done

Complete when every decision claim is `verified` or `told`, and every
open question is answered or written down with the reason it cannot be.
If it is not complete, say so plainly and name what is missing.

The analysis part of the file has this shape:
- Problem: in plain words.
- What we know: every claim, labelled.
- Decision claims: the claims the decision rests on, each with its label.
- Adjacent impact: what else is touched, and how.
- Open questions: for me, and for yourself.
- Risks.
- Verdict: complete, or what is missing.

The calling flow starts its plan phase from this file.
