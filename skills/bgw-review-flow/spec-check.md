# Spec check

Read by /bgw-review-flow when the PR has a ticket key, or I paste a ticket.

## Phase 2: read the ticket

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

## Phase 3: judge the diff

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
