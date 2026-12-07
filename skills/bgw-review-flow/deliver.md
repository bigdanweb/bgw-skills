# Deliver a review on GitHub

Read by /bgw-review-flow phase 5, only for someone else's PR, after my yes.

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
