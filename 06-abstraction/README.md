# Unit 06: Abstraction Through Local Definitions, Part 1

> **Syllabus block:** Abstraction Through Local Definitions (9h total)
> across Units 06 and 08. This unit (06) covers the *mechanics*:
> `local`, `lambda`, and functions that produce functions. Unit 08
> (HOF Abstraction) covers the *payoff*: `map`/`filter`/`foldr` and
> parametric functions.

## What this unit is

The pivot of the course. Up to now Aaron wrote functions that consumed
data and produced data. In this unit, functions themselves become
values: nameable, passable, and producible. That's the load-bearing idea
for everything after: higher-order functions, parametric polymorphism,
and (later, in any real PL) callbacks, factories, and configuration.

Three concept files, one new language level each:

| File | Topic | Language level | Unlocks |
|---|---|---|---|
| `01-local.md` / `.rkt` | `local`: naming intermediates, blocks, encapsulation, shadowing | **ISL** | `local`, `map`, `filter`, `foldr` |
| `02-lambda.md` / `.rkt` | `lambda`: anonymous functions, immediate calls, define-via-lambda | **ISL+** | `lambda` |
| `03-closures.md` / `.rkt` | Functions that produce functions: factories, captured environments, currying flavor | **ISL+** | (uses `lambda`) |

**Language-level rule to hammer home:** BSL rejects `local` and BSL/ISL
reject `lambda`. Each level is a deliberate unlock; the reader headers
in the `.rkt` files are the switch.

## Prerequisites

- Units 01 to 05: BSL data definitions, `define`, `cond`, structs,
  lists, structural recursion. In particular, comfort with the design
  recipe; every example in this unit is a design-recipe walkthrough.
- `foldr` is used freely (ISL unlocks it); a quick re-read of
  `08-hof-abstraction/01-map-filter.md` §1 is enough warm-up.

## Navigation

```
06-abstraction/
  README.md          <- you are here
  01-local.md        teaching: local definitions and block structure
  01-local.rkt       verified executable for 01 (ISL)
  02-lambda.md       teaching: anonymous functions
  02-lambda.rkt      verified executable for 02 (ISL+)
  03-closures.md     teaching: functions that produce functions
  03-closures.rkt    verified executable for 03 (ISL+)
  assignments.md     16 problems: 8 in-class + 8 homework, tiered
  answers.md         full solutions + traces (no peeking)
  solutions.rkt      verified executable with all solutions
```

## Verification

Every `.rkt` file is CLI-verified. From the repo root:

```
racket 06-abstraction/01-local.rkt
racket 06-abstraction/02-lambda.rkt
racket 06-abstraction/03-closures.rkt
racket 06-abstraction/solutions.rkt
```

Each exits 0 and prints the expected values at the bottom of the output
(the top-level expressions ARE the proof; `check-expect` is kept for
DrRacket teaching value only).

## Suggested sessions (~4.5h of the 9h block)

1. **Session A (1.5h):** `01-local.md`: naming intermediates, block
   structure, encapsulation via local helpers, shadowing. Do in-class
   problems 1 to 4.
2. **Session B (1.5h):** `02-lambda.md`: anonymous functions, the two
   define forms, lambdas with `map`/`filter`/`foldr`, when-to-name.
   In-class problems 5 to 6.
3. **Session C (1.5h):** `03-closures.md`: factories, "remembers its
   environment", currying flavor. In-class problems 7 to 8 + homework
   set (problems 9 to 16 as take-home; homework 16 is the stretch).
4. Homework review, then hand off to Unit 08 (`08-hof-abstraction`)
   for `map`/`filter`/`foldr` as first-class abstractions and
   parametric data definitions.

## Gotchas this unit pre-empts

- BSL/ISL reject the new syntax; wrong reader header = confusing
  errors (`local: undefined`, `lambda: undefined`).
- `local` definitions are mutually visible: a define whose body mentions
  its own name errors (`local variable used before its definition`).
- `((lambda (x) ...) arg)`: two pairs of parentheses, the #1 lambda
  typo.
- A factory call is not the final call: `(make-adder 5)` is a function,
  not a number; apply it with a second pair of parentheses.
- `(lambda () ...)` is illegal in ISL+: at least one parameter required.

## Fun fact to open the unit with

The syllabus block is the biggest of the course (9h), and it's the
block where Aaron stops writing "programs that shuffle data" and starts
writing "programs that *build* programs." That's also literally how the
unit title works: *abstraction* (naming what varies) *through local
definitions* (the mechanism that gives names a scope).
