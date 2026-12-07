---
name: bgw-verify-setup
description: Create or maintain a repo's verify profile - how to launch the app locally, check it, drive its endpoints, capture evidence, and clean up - in ~/.claude/bgw/verify/<repo>/. Use for /bgw-verify-setup, when /bgw-analysis-flow says the profile is missing or incomplete, or to check that an existing profile still works.
---

# Verify setup

Writes the repo's verify profile: the steps the bgw flows follow to drive the app
live, locally, and prove what a call did. A session that has never seen the app
reads it mid-task, so every command in it is real and runs as written.
Local or dev only. Never staging or production.

## Setup

- `<repo>` is the main checkout's folder name, also from a worktree:
  `basename "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"`.
- Record `git status`.
- The profile folder is ~/.claude/bgw/verify/<repo>/.
  - Missing: set it up, phases 1 to 3.
  - README.md with Ports, Launch, Doctor, Drive, Evidence and Cleanup: go to
    "Maintain".
  - A NONE file and no README.md: show the reason in it, and ask whether to
    replace it with a profile.
  - Anything else (a section missing, a run that stopped half-way): show what is
    there, and ask before overwriting it.

## 1. Read the repo

Answer from the code. Ask me only what it cannot tell you.
- How the app starts for local work: README, scripts, launch settings, AppHost.
  Its ports, environment variables, and how a test run gets its data.
- How to call it: the endpoints, plus any HTTP file, Postman collection or E2E
  helper the repo already has.
- A test user: only from the repo's seed data or example config, or from me.
  None there: ask me. Never invent credentials. Load their values into the
  environment without printing them, for example `set -a; . ./.env.example; set +a`.
- How to read back what a call stored: a read-only query, a GET, a file.
- Whether a second instance can run beside mine. If not, the profile says so.

The repo does not build or start as it is: show the command and the error, and stop.
The repo has no app to run (a library, a docs or skills repo): on my yes, write a
NONE file in the profile folder holding the reason, and stop.

## 2. Write the profile

Before the first Launch, tell me the command, its ports and the data plan, and
wait for my yes.

README.md has these sections, each from what phase 1 found, no placeholders:
- **Ports:** every port the app and its services listen on. Busy means a
  LISTENING row in `netstat -ano`; closed connections in TIME_WAIT do not count.
- **Launch:** the exact command, started in the background so the call returns.
  All of Launch runs in one tool call, because `$!` is gone in the next one.
  - Any profile port busy, or `launch.pid` or anything in `run/` left over:
    refuse, and tell me. Never drive an instance you did not start.
  - Record the launcher's Windows PID in `launch.pid` in the profile folder.
    In Git Bash: `cd` to the repo (each tool call starts elsewhere), then
    `nohup <command> > run/launch.log 2>&1 &` as a plain command on its own
    line, then `cat /proc/$!/winpid > launch.pid`. `$!` alone is not the Windows
    PID. In a `&&` list, `$!` is a subshell the app does not run under. Read the
    PID again after the ready wait: the first read can be the nohup stub.
  - Start the launcher by its absolute path, so its command line names this
    checkout.
  - Ready means usable: a call that reads the data, not only an open port or a
    health call that never touches the data.
  - Data: a temporary database when the app offers one (for example a flag that
    skips the persistent volume). Otherwise Drive writes down the values it will
    change before it runs.
  - State one step passes to the next (the noted values, Doctor's list) lives in
    `run/` in the profile folder.
- **Doctor:** after Launch, changes nothing the app uses. The process in
  `launch.pid` is alive, its command line names this checkout, it or a process
  it started owns the profile's ports, and auth works, without printing a token.
  An orchestrator can leave the tree and watch the launcher instead (Aspire's
  `dcp.exe --monitor <AppHost PID>`): it counts as started by the launcher, its
  PIDs go to `run/`, and Cleanup stops any that outlive the launcher, by PID.
  Containers the run starts are recorded by id and removed by id.
  It lists the uncommitted files on the Launch path, because the run uses them,
  and keeps the tree id from
  `bash "$(cd -P "<this skill's folder>" && pwd)/../../scripts/tree-id.sh"`
  in `run/`, taken before Drive writes any data. No id: Doctor fails. Use the
  folder the "Base directory for this skill" line gives, as written, or else the
  folder of the SKILL.md you read: bash does not expand `~` inside quotes.
- **Drive:** real commands from this repo for each mapped endpoint.
- **Evidence:** the status, the one field checked, the stored value read back,
  `HEAD`, the tree id Doctor kept, and the uncommitted files Doctor listed.
  Never a whole response body: no identity numbers, salary or bank details. It
  goes to ~/.claude/bgw/verify/<repo>/evidence/ and survives Cleanup.
- **Cleanup:** first, while the app still runs, restore the noted values and
  read them back. Then stop the process tree in `launch.pid`, never by name: in
  Git Bash `taskkill //T //PID <pid> //F`. Killing only the launcher can leave
  its child on the port. Then every profile port is free, `launch.pid` is
  deleted, `run/` is empty, and the data is as before. The app stopped before
  the restore: tell me what is still changed, and keep the noted values in `run/`.
- **Helpers:** a script the profile ships sits in its folder, and README.md
  shows how to run it. No script: "none".

Feature map: features/README.md as an index, and one file per endpoint, the top 3
to 5 to start. Each has four H2s: `Sub-features`, `How to get to it (caller POV)`,
`Driving it`, `Gotchas`. A precondition the data lacks fails the journey, and the
reason goes in `Gotchas`. Never weaken a journey so it passes.

Credentials appear only as the names of the environment variables that hold them.

## 3. Prove it once

Run the profile end to end: Launch, Doctor, Drive one mapped endpoint, Evidence,
Cleanup. Then check the evidence still exists and every port is free. Run
Cleanup after every failed attempt too.
- The app does not start: show the command and the error. The profile is not ready.
- Not run end to end: README.md's first line says "draft, never run".
- Proven on a stand-in (another machine, a container): list what the stand-in did
  that the real target will not.

## Maintain

The profile exists. Check it still works. Fix the profile, never the product code.
- features/ matches its index. Fix missing or dead entries.
- Launch, Doctor, drive every mapped endpoint once, Cleanup. Cleanup also after
  any failure.
- A step fails because the profile drifted (a renamed port, command or field):
  fix the profile, run it again once. It fails again: blocked, with the reason.
- The app no longer does what the map says, and the code shows a bug: a product
  regression. Report it to me. The map stays as it is.
- End with one word: clean (nothing changed), changed (what was fixed, proven by
  the rerun), or blocked (why).

## Never

- Touch staging or production.
- Write a token, password or secret into the profile, the evidence or the chat.
- Kill a process by name, or drive an instance you did not start.
- Edit product code.
