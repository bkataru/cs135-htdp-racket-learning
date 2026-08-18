# Unit 02 — Structured Data

**Time budget:** ~3 h (two ~1.5 h concept lessons + assignments) · **Language:**
Beginning Student (BSL) · **Prerequisites:** Unit 01 (numbers, strings,
booleans, symbols, `cond`, `define`, `check-expect`).

## What This Unit Is About

Structured data is the first step from "computing with numbers" to "computing
with *things*." A struct bundles named fields into one value; a **mixed data**
definition ("one of") lets one value be several kinds of thing. The headline
skill of the unit — and the one CS135 assesses — is **deriving a function's
template from the data definition**: one `cond` clause per case, the case's
predicate as the question, the case's selectors in the body.

## Files in This Unit

| File | What it is | How to use |
|---|---|---|
| `01-structs.md` | Lesson 1: `define-struct`, constructors, selectors, predicates, data-definition comments, structs holding structs, immutability | Read, then run `01-structs.rkt` |
| `01-structs.rkt` | All Lesson 1 code, verified | `racket 01-structs.rkt` |
| `02-mixed-data.md` | Lesson 2: "one of" types, template derivation, struct unions, struct-or-primitive (`Number` or `#false`), symbol unions, built-in predicates | Read, then run `02-mixed-data.rkt` |
| `02-mixed-data.rkt` | All Lesson 2 code, verified | `racket 02-mixed-data.rkt` |
| `assignments.md` | 12 problems: 5 in-class, 7 homework (tiered easy → challenge). **No solutions inside** | Work in DrRacket |
| `answers.md` | Full solutions + reasoning + substitution traces | Check after attempting |
| `solutions.rkt` | Every assignment solved, verified | `racket solutions.rkt` |

## Suggested Route (≈3 h)

1. **`01-structs.md`** (~1 h). Run each code block in DrRacket as you read.
   Do the six worked examples with the design recipe; write the substitution
   traces by hand before reading them.
2. **`02-mixed-data.md`** (~1 h). The template derivation in Section 2 is the
   exam skill — practice it on every function in the file. Note the `Tender`
   clause-ordering trap in Section 11: it's a real BSL error, and knowing why
   it errors is half the lesson.
3. **`assignments.md`** (~1 h). In-class problems 1–5 first (with a tutor or
   solo), then homework 6–12. The challenge (Problem 12) requires a
   *documented design decision* — that's deliberate.
4. Check against **`answers.md`** and **`solutions.rkt`**.

## Verification

Every `.rkt` file in this unit was run through the Racket CLI:

```
racket 01-structs.rkt
racket 02-mixed-data.rkt
racket solutions.rkt
```

All three exit with code 0, and each file ends with top-level expressions
whose printed values are the expected answers (the `check-expect`s are kept
for DrRacket teaching value only — the printed stdout is the CLI proof).
Every code block in the `.md` files is copied verbatim from one of these
verified files.

## Key Terms Checklist

After this unit, you can define each of these in one sentence:

`define-struct` · constructor (`make-X`) · selector (`X-field`) · predicate
(`X?`) · data definition comment · interpretation (`interp.`) · "one of" type
· mixed data · template derivation · struct union · struct-or-primitive ·
`MaybeNumber` · `else` clause · built-in predicates (`number?` `string?`
`boolean?` `symbol?`) · zero-field struct · immutability

**Next:** Unit 03 (Syntax & Semantics) formalizes the grammar you've been
using; Unit 04 (Lists) applies this unit's "data definition → template" method
to the most important recursive data type of all.
