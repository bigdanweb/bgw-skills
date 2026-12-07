# Replay a miss

Read by /bgw-task-flow phase 4, only for a skill change made because a review
missed something.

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
