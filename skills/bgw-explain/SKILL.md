---
name: bgw-explain
description: Explain, in simple Romanian, what is happening right now in the session, or a specific thing - a term, an error, a file, a command, a decision. Use when invoked as /bgw-explain.
---

# Explain

Stop the work and explain. Resume only when I say so.

## Input

- No argument: a recap of where we are now.
- An argument: explain that thing, in the context of this session. A term
  (`junction`), an error (`eroarea de mai sus`), a file, a command, a decision.

If the argument is ambiguous, say which reading you chose in one line and go on.

## Language

Romanian, the simplest words that are still correct.
Technical terms stay in English, in italics, with a Romanian explanation the first
time they appear: "un *hook* (un script care rulează automat înainte de commit)".
Identifiers, commands, files, and settings stay exactly as written, in backticks.
Where a plain Romanian word means the same, use it: "fișier", not "file".

## Shape

A recap (no argument, or an argument that asks what was done in the session),
these four parts, in this order:

1. **Ce am făcut**: the steps so far, one line each.
2. **Unde suntem**: the current state, and what is not done or not verified.
3. **Ce urmează**: the next step, and who takes it.
4. **De reținut**: one or two lines.

Anything else (a term, an error, a file, a command, a decision), these four parts,
in this order:

1. **Pe scurt**: one sentence.
2. **Cum funcționează**: the mechanism as numbered steps. Use a real example
   from this session - our code, our command, our numbers - not a generic one.
3. **De ce contează aici**: what breaks without it, who notices, what it costs.
4. **De reținut**: one or two lines.

About 250 words and at most 5 steps, unless I ask for more.
Add a small Mermaid diagram only when the explanation is an order of steps between
at least two systems. Never for a recap or a term.

## Rules

- Mechanism first, then the conclusion: "X se întâmplă, deci Y".
- Never simplify into something false. If the simple version leaves out a case
  that matters, say so in one line.
- Say what you verified and what you only read or assume.
- No questions to test me. I ask if I want them.
