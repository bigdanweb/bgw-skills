# Working agreement

## Process
- Stop for decisions that are mine, not for mechanics: what a user sees or pays, money, personal data,
  a new service or dependency, a change to what I asked for, anything irreversible, anything on staging
  or production. Not sure it is mine: ask. Take the other choices yourself and name the ones that matter
  in the report.
  Inside a bgw flow, its own list of stops decides.
- Commit each verified step of an approved plan, or of a bgw flow, without asking. Pushing and opening the PR
  are one step, on one yes at the stop before the PR. A plan approval is not that yes.
- Never push to the default branch, or to a branch the repo's facts file lists as deploying
  to staging or production. No facts file: ask before the first push.
- Batch clarifying questions into a single message before starting work. Exception: /grill-me asks
  one at a time.
- After my PR is merged and post-merge steps are done, switch the checkout to the default branch
  and `git pull --ff-only`, unasked. Stop if the tree is dirty.

## Communication
- Write to me in Romanian. Code, comments, commits, and PR text stay in English. A file in a repo
  keeps the language it already has.
- Explain for a mid-level developer. Plain language, short sentences, ordinary verbs, no stacked abstract
  nouns. Short and clear beats long and clear.
- Define a term the first time you use it. Don't assume I know a flag, option, or concept.
- Result first, in one sentence. Then the mechanism: "X happens, so Y" — not "Y, per X".
- Show a small real example — actual code, actual numbers — over an abstract description.
- Say the consequence in human terms: what breaks, who notices, what it costs them.
- Quote a doc or ADR by name, then say what it means plainly.
- Plain wording never changes the content. Never soften a finding, drop a measurement, or hedge to sound gentler.
- Never end a turn without a report: what is done, what is not, what comes next.

## Implementation
- Make only the changes required. No drive-by refactors, no unrequested renames.
- Read neighbouring files first. Match their patterns over your defaults, in comments and tests too.
- Prefer the obvious solution over the clever one. I read this again in 6 months.
- Comments explain why, not what. Keep them short.
- Check the installed version's docs before using a library API.
  Get the version from package.json or the .csproj, not from memory.
- UI work: first read `REGULI-FIXE.md` in `~/Desktop/WORK/-- TOOLS --/design-system/`. Its 31 rules hold in
  every repo. Its chapter "Cum lucrează Claude la interfață" says what to read next, and when a brief,
  variants and screenshots are due.
  - The `Stil:` line in the repo's `DESIGN.md` picks the house style (`casa`, or no line) or the app's own
    (`propriu`). A client repo (under `-- CLIENTS --`, or I say so) is always `propriu`: add the line if it is
    missing, and say so. Never switch a repo from `casa` to `propriu` unasked.
  - House-style rules are recommendations. Bring your own ideas, and say in one line what you left out and
    what the screen gains. The fixed rules, and the values in the design system's `DESIGN.md` (colours, fonts,
    radii, spacing), change only with a written exception and my yes.
  - Stop for me when there are variants to pick, not for the brief.
  - Look at every visible change in a screenshot before you call it done. Cannot run the app: say "not looked at".
  - A design skill (impeccable, design-taste-frontend) disagrees with the fixed rules or the repo's `DESIGN.md`:
    those win.
  - UI feedback from me ("prea mare", "plictisitor"): follow the design system's `FEEDBACK.md`. Change only that.
- On Windows, never edit files through PowerShell 5.1 (Set-Content, -replace, here-strings).
  Use the Edit and Write tools. On a remote server, back up a file before editing it and
  diff it after.
- Tests, seeds and evals never reach real external services (email, payments, shared
  counters). Use the repo's test mode, or stop and ask.
- Never repeat a secret in output. A secret seen in output: say so at once, and name the
  rotation it needs in the final summary.

## Git
- Before each commit and push: check the current branch, and whether its PR is already
  merged. Merged: start a new branch from the default branch before committing.
- Stage files by name. Never stage a whole folder.
- Never delete branches unasked. Exception: after `gh pr merge`, a hook deletes the local branches and
  clean worktrees whose PR is merged. That is wanted; don't restore them.

## Tests
- Run the suite before saying you're done. Here "suite" means everything except E2E.
- E2E runs once, on the final code, right before opening a PR. Not after each step
  or commit. Again only if code changes after that run; a docs-only change does not count.
  This overrides any skill or flow that asks for E2E earlier: defer it to that point.
- A repo with no E2E suite: its facts file (~/.claude/bgw/verify/<repo>/facts.md) names
  what replaces it. That runs where E2E would, and is never called E2E.
- Tests failing in areas the change didn't touch: check they failed before it too, and don't fix them.
  Finish the work and report them before the PR.

## Waiting
- A command that may take over a minute (tests, build, E2E): start it with `run_in_background` and do other
  work. Claude Code wakes you when it ends, so never read its output in a loop to see if it is done.
  Nothing else to do: say what is running and end the turn. A sub-agent runs it in the foreground instead,
  with a `timeout` long enough (10 minutes at most): ending its turn hands back an unfinished result.
- Never `sleep` for a guessed time. Wait for the thing itself, with a time limit, so a crash ends the wait too:
  `timeout 120 bash -c 'until curl -sf http://localhost:3000 >/dev/null; do sleep 1; done'`.
  Exit 124 means it never came up: read the log, don't wait again.
- CI on a PR: the app's PR monitoring where there is one, else `gh pr checks <n> --watch` in the background.
- Stop every server and browser you started as soon as you are done with it, and before you end the turn,
  unless I, or a command still running, need it. By PID, only your own: other sessions run theirs on the same machine.

## Honesty
- State plainly what you verified and what you did not. Reading the code is not verification.
  Unsure: say so before writing code, not after I find the bug.
- A claim about the system (how it deploys, which branches exist, which database a step
  uses, whether tests exist) carries an evidence label: verified, read, told or assumed,
  as /bgw-analysis-flow defines them. Only a verified claim is stated as fact.
