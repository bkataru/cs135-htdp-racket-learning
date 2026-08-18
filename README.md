# CS135: Complete Tutoring Course

A complete, self-contained course for **CS135: Designing Functional Programs** (University of Waterloo), built for 1:1 tutoring. Instructive by design: every topic is *explained*, *shown*, then *practiced*, with no "guess what's broken" puzzles. Everything runs in DrRacket's teaching languages (BSL → BSL+ → ISL → ISL+), and **every code snippet in this course has been executed and verified** with the Racket CLI.

## How this course is organized

```
01-simple-data/          Numbers, booleans, functions, conditionals: the foundations
02-structured-data/      structs, mixed data, data definitions
03-syntax-semantics/     How BSL evaluates: substitution, grammar, language levels
04-lists-recursion/      Lists + structural recursion: the conceptual core
05-nonlinear-structures/ Trees, mutual recursion, multi-clausal data
06-abstraction/          local, lambda, closures, functions that make functions
07-generative-recursion/ Generative vs structural recursion, accumulators, backtracking
08-hof-abstraction/      map / filter / foldr, generic functions, abstract tree functions
09-history/              Babbage → Turing → today, and why it explains this course
```

Each unit folder contains:

| File | What it is |
|---|---|
| `README.md` | Unit map: goals, prerequisites, navigation |
| `NN-topic.md` | Dense teaching: concepts, tables, diagrams, traces, gotchas |
| `NN-topic.rkt` | The verified code from that topic; run it yourself |
| `assignments.md` | In-class + homework problems (no solutions) |
| `answers.md` | Full solutions with explanation |
| `solutions.rkt` | Every assignment solution, verified and runnable |

## How to work through a unit (the tutor + student loop)

1. **Teach from the `.md` concept files.** They're written to be read aloud: explanation → example → "why this matters" → gotcha.
2. **Run the `.rkt` files together.** `racket 04-lists-recursion/02-structural-recursion.rkt` and watch the outputs appear.
3. **Type, don't paste.** Have the student retype the code in DrRacket. Muscle memory is the point.
4. **Assign from `assignments.md`.** Start with In-class together, finish Homework solo.
5. **Check against `answers.md` and `solutions.rkt`.** Only after attempting.

## Verification guarantee

Every `.rkt` file passes:

```bash
racket <unit>/<file>.rkt   # EXIT:0, stdout shows expected values
```

`check-expect` lines are kept in every file for DrRacket's test window; the CLI run is the independent proof. All snippets in the `.md` files are copied verbatim from verified `.rkt` files, so what you read is what ran.

## Session pacing (from the official syllabus)

| Sessions | Unit |
|---|---|
| 1-4 | 01 Simple Data |
| 5-8 | 02 Structured Data |
| 9 | 03 Syntax & Semantics |
| 10-17 | 04 Lists |
| 18-25 | 05 Non-Linear Structures |
| 26-37 | 06 + 08 Abstraction (local, lambda, HOFs) |
| 38-45 | 07 Generative Recursion |
| 46 | 09 History |
| 47-55 | Buffer: assignments, revision, exam prep |

See `course-plan.md` for the full syllabus mapping and hour budget.
