# Threads

Read by /bgw-review-flow phase 2, unless the target has no PR or this is a replay.

Read what other reviewers already left:
`bash "$(cd -P "<this skill's folder>" && pwd)/../../scripts/review-threads.sh" <PR URL or owner/repo#n>`.
Given a bare number, build `owner/repo#n` from the PR's repository first.
Any other error, exit 2, or exit 127 (then the `ls` check from lesson-scripts.md too):
`Threads: not read`, with the output, at the checkpoint.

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
