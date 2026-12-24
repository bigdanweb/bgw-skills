---
name: bgw-qa-walk
description: Browser walkthrough of a UI change. Use when a change affects rendering, routing, forms, or anything a user sees.
---

# QA walk

## Before starting

State the URL, route, tenant, user role, and any feature flag or seed data the paths
depend on. On a local app with a local or test database, start right away.
Ask first, and wait, when:
- one of them is missing and neither the plan nor the repo gives it;
- the app is not local, its database is not a local or test one, or you have not checked which one it uses;
- a path would reach a real external service: an email, a payment, a paid API.

## Walking

Walk the happy path first, then each edge case named in the plan.
Screenshot the final state of each path, and every failure. Not every click.
Check console and network once per path.

Then walk the fixed rules in `~/Desktop/WORK/-- TOOLS --/design-system/REGULI-FIXE.md` that apply to the change.
The ids in brackets point to `ghiduri/` and `VOCE.md`, where a "Verificare" line says what to measure.
Only when the repo's `DESIGN.md` says `Stil: casa` or has no `Stil:` line, and the repo is not a client's:
also the other checks of `ghiduri/aplicatii.md` (work screens) or `ghiduri/marketing.md` (public pages),
with the design-system `DESIGN.md` for tokens. With `Stil: propriu`, the repo's `DESIGN.md` takes their place.
Respect the repo `DESIGN.md` Exceptions. A house-style rule that is not also fixed is a recommendation:
a departure from it is a note, not a fail. The values in the design-system `DESIGN.md` are not recommendations.
- A check whose result can change with the width: at 375 and 1440px. Also at
  1024 and 1920px when the change touches layout or breakpoints.
- Any other check: once, at 1440px.
- Dark as well as light only when the app has a dark theme.
Name what was skipped and why in one line of the report.
File missing: say so in the report, and walk the repo `DESIGN.md` only.

## Reporting

A table: path | expected | observed | pass/fail.
"Observed" describes what is on the screen. If it is empty, you did not look.

Any state you could not reach: name it and say why.
Never infer a pass from code you read.

Write the report into the task's analysis file, the one in ~/.claude/analyses/<repo>/
with `## Plan` for this work, as `## QA (<HEAD>)`. None: into
~/.claude/analyses/<repo>/qa-<branch>.md, `/` in the branch name turned into `-`.
`<repo>` is the name /bgw-analysis-flow uses. A new walk adds a new section.

The report names the code it ran on: `git rev-parse --short HEAD` and the tree id
from `bash "$(cd -P "<this skill's folder>" && pwd)/../../scripts/tree-id.sh"`.
Use the folder the "Base directory for this skill" line gives, as written, or
else the folder of the SKILL.md you read: bash does not expand `~` inside quotes.
A walk whose tree id is not the current one covers older code: walk it again
before calling the change checked.
