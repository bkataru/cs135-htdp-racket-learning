# Unit 07 — Generative Recursion

> ~6h · BSL + ISL · the pivot from "programming by template" to "algorithm design"

## What this unit is

Every recursive function up to now recursed on a **structural subpiece** of its input — `(rest lst)`, `(node-left t)` — and terminated for free, because the data definition proved it. This unit is where that safety net comes off. **Generative recursion** computes its own next argument algorithmically: halve `n`, replace `(a, b)` with `(b, a mod b)`, split a sorted list in half. With the template gone, you must argue in prose why the recursion stops — a *termination argument* (measure + strict decrease + base case). That argument-writing skill is the unit's real payload, and it shows up in every CS135 exam.

The unit also covers the two most important recursive techniques you'll meet for the rest of the degree: **accumulators** (threading state through the recursion — the conceptual basis of every `for` loop) and **backtracking** (choice trees — the basis of search, AI, and constraint solving), plus the algorithms that made the modern world: Euclid's gcd, binary search, fast exponentiation, and Newton's method.

## Learning goals

- State the qualitative difference between structural and generative recursion; classify any given function.
- Write termination arguments (measure, strict decrease, base case) in prose for any generative function — and know when no such argument exists (Collatz).
- Rewrite structural functions in accumulator style with a wrapper; explain tail calls and constant stack space.
- Build output lists with accumulators (countdown, reverse) — including the "cons to the front" trick.
- Implement and trace: `power-of-two?`, Euclidean `gcd`, fast exponentiation, binary search (list and range), all subsets, all permutations, Newton's `sqrt-approx`, merge sort.
- Understand convergence as a third kind of termination argument, and the exponential cost of backtracking (`2^n`, `n!`).

## Prerequisites

- Unit 04 (lists + structural recursion), Unit 05 (trees — for the template contrast), Unit 06 (`local`). Comfort with the design recipe.

## Files in this unit

| File | What it is | Language | Verify |
|---|---|---|---|
| `01-generative-vs-structural.md` / `.rkt` | The qualitative difference; `power-of-two?`, Euclid's gcd, fast exponentiation; the termination-argument recipe | BSL | `racket 01-generative-vs-structural.rkt` |
| `02-accumulators.md` / `.rkt` | Accumulative recursion, tail calls, the wrapper pattern, list-building accumulators (countdown, reverse), the call-stack difference | BSL | `racket 02-accumulators.rkt` |
| `03-backtracking-bsearch.md` / `.rkt` | Binary search (list + range), backtracking (subsets, permutations), Newton's method; convergence arguments | ISL | `racket 03-backtracking-bsearch.rkt` |
| `assignments.md` | 12 tiered problems: 6 in-class, 6 homework (no solutions) | — | — |
| `answers.md` | Full solutions + traces + termination arguments | — | — |
| `solutions.rkt` | All assignment solutions, verified | ISL | `racket solutions.rkt` |

## Suggested order

1. Read `01-generative-vs-structural.md`, run its `.rkt` alongside, do P1–P4 in class.
2. Read `02-accumulators.md`, do P5–P6.
3. Read `03-backtracking-bsearch.md`, do P7–P10, then the P11 essay and P12 challenge.
4. Check yourself against `answers.md`; run `solutions.rkt` and confirm every printed value.

## Verification

Every `.rkt` in this unit is CLI-verified (exit 0 + correct stdout) with:

```
racket 01-generative-vs-structural.rkt
racket 02-accumulators.rkt
racket 03-backtracking-bsearch.rkt
racket solutions.rkt
```

All code blocks in the `.md` files are copied verbatim from these verified files. `check-expect`/`check-within` are kept for DrRacket teaching value; the printed top-level values are the CLI proof.

## Notes on the language levels

- Files 01 and 02 use BSL (Beginning Student).
- File 03 and `solutions.rkt` use ISL (Intermediate Student) because `local` is needed for the `sqrt-approx` helpers and the search-midpoint bindings.
- Fun fact that falls out of this: the student languages compute with exact rational arithmetic, so Newton's method returns exact rational approximations (e.g. `577/408` for `√2`) — worth pointing out to the student when it surprises them.
