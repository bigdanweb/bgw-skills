---
name: bgw-qa-walk
description: Browser walkthrough of a UI change. Use when a change affects rendering, routing, forms, or anything a user sees.
---

# QA walk

## Before starting

State and get confirmation on: URL, route, tenant, user role, and any feature
flag or seed data the paths depend on. Do not start until I confirm.

## Walking

Walk the happy path first, then each edge case named in the plan.
Screenshot the final state of each path, and every failure. Not every click.
Check console and network once per path.

Then walk the checks of `~/Desktop/WORK/app-ui-guidelines.md` that
apply to the change, at 375, 1024, 1440 and 1920px, light and dark.
Each check's "Verificare" line says what to measure. Respect the repo `DESIGN.md` Exceptions.
File missing: say so in the report, and walk the repo `DESIGN.md` only.

## Reporting

A table: path | expected | observed | pass/fail.
"Observed" describes what is on the screen. If it is empty, you did not look.

Any state you could not reach: name it and say why.
Never infer a pass from code you read.
