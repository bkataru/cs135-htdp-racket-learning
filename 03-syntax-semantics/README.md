# Unit 03: Syntax and Semantics

**Syllabus hours:** ~1.5h lecture (plus practice)
**Topics:** Prefix notation and the one syntax rule; evaluation as
substitution (hand traces); parentheses discipline; the formal BSL grammar
(primitives, variables, applications, definitions, conditionals); the
language-level ladder BSL → BSL+ → ISL → ISL+ → ASL; why teaching languages
are deliberately crippled.
**Approach:** Instructive. Explain → show (verified code) → practice.
Light-touch, mostly conceptual block: the skills here are *mental*: tracing
by hand and classifying tokens, plus a few small programs to anchor them.
**Verification:** every `.rkt` file runs clean via `racket file.rkt`; each
file's final section prints its proof values. Code shown in the `.md` files
is copied verbatim from those verified files.

## Navigation (read in order)

| File | What it is | Read/run |
|---|---|---|
| `01-evaluation.md` / `01-evaluation.rkt` | The one syntax rule, substitution traces, conditionals, paren discipline (BSL) | read → predict → run |
| `02-grammar.md` / `02-grammar.rkt` | The BSL grammar, language levels, why the levels are crippled on purpose (BSL+) | read → predict → run |
| `assignments.md` | 17 problems: hand-traces, spot-the-error, vocabulary, small programs (no solutions) | do on paper first |
| `answers.md` | Full solutions with complete traces | check after committing |
| `solutions.rkt` | All coding solutions, verified (BSL+) | `racket solutions.rkt` |

## How to verify any file

```bash
racket 01-evaluation.rkt   # BSL examples + solved exercises
racket 02-grammar.rkt      # BSL+ examples (quote literals demoed)
racket solutions.rkt       # all assignment solutions
```

Expected: no errors, exit code 0, and printed values matching the outputs
shown in the `.md` files.

## Session flow (suggested for the tutor)

1. **Warm-up (10 min):** ask Aaron to predict `(+ 2 (* 3 4))` vs
   `(* (+ 2 3) 4)` before typing, establishing that parens = structure.
2. **File 01 (30 min):** read sections 1 to 7 together; Aaron hand-traces
   `(g 5 3)` and `(sum-squares 3 4)` on paper, then we run the file and
   compare. The `(/ 1 0)` lazy-branch demo is the one "whoa" moment. Make
   it land.
3. **File 02 (30 min):** grammar buckets + classification drill (assignments
   10, 11), then the level ladder with the BSL+ `'(1 2 3)` unlock demo.
4. **Assignments:** in-class problems together; homework solo; review
   traces at the next session, not the answers.

## Prerequisites

Unit 01 (Simple Data: numbers, booleans, strings, `define`, `cond`). This
unit formalizes the vocabulary those units used informally. No new
programming constructs are introduced beyond the BSL+ non-empty `'(1 2 3)`
quote list abbreviation.

## Key ideas to keep front-of-mind

- Everything is `(operator operand ...)`: one rule, no exceptions.
- Evaluation is substitution: the same model powers recursion later.
- The grammar has three expression forms; conditionals are special forms.
- The language level IS the curriculum: the cage is the teaching.
