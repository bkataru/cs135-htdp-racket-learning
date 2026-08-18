# Unit 04 — Lists and Structural Recursion (≈6 hours)

**The conceptual core of the course.** Everything before this unit was vocabulary; everything after it is this unit's idea applied to stranger data. The thesis, stated once and repeated everywhere: **the structure of the data dictates the structure of the code.**

## Learning goals (by file)

| File | Topic | You'll be able to |
|---|---|---|
| `01-building-lists.md` | Building and taking apart lists | Build any list with `empty`/`cons`; read it with `first`/`rest`; use `empty?`/`cons?`, `length`, `append`, `reverse`, `member?`, `list-ref`; write tiny `first`/`rest` helpers; recognize `(list ...)` sugar (and the `'(...)` BSL+ unlock) |
| `02-structural-recursion.md` | Structural recursion on lists | Write the `List-of-numbers` data definition; derive the template mechanically; fill it for `sum`, `my-length`, `all-positive?`, `double-all`, `product`, `sum-of-squares`, `count-evens`, `contains?`; hand-trace any of them; apply the base-case-type rule |
| `03-natural-numbers.md` | Natural numbers as recursive data | See `Nat` as `0` or `(add1 Nat)`; implement `factorial`, `sum-to`, `pow2`, `countdown`, `count-up`, `star-string`, `rocket-line`, `digit-sum`; trace them by substitution |
| `assignments.md` | Practice bank | 14 problems, tiered from "build a list three ways" to `zip-sum`/`running-sum`/`longest-string` (no solutions) |
| `answers.md` + `solutions.rkt` | Solutions | Full reasoning, hand-traces, and verified code for every assignment problem |

## Prerequisites

- Units 01–03: numbers and exact arithmetic, booleans and comparisons, `define`, `cond`, substitution traces, strings, structs, mixed data. If you can hand-trace `(cond [(> 5 3) 1] [else 0])` and read a data definition comment, you're ready.

## File map

```
04-lists-recursion/
  README.md                     <- you are here
  01-building-lists.md   (+ .rkt)   BSL      lists: build, take apart, built-ins
  02-structural-recursion.md (+ .rkt)  BSL+    the template: sum, length, all-positive?, double-all, ...
  03-natural-numbers.md  (+ .rkt)   BSL      Nat: factorial, countdown, count-up, ...
  assignments.md                       14 tiered problems, no solutions
  answers.md                           solutions + hand-traces
  solutions.rkt                        all solutions, verified
```

## Language-level unlocks

- **BSL** for files 01 and 03: full cons/empty structure, no abbreviations. This is deliberate — you must *see* the cons chains before you're allowed to hide them.
- **BSL+** starting at file 02: adds `'(1 2 3)` abbreviation, so later examples are readable. All three spellings of a list — nested `cons`, `(list ...)`, `'(...)` — are verified equal in `02-structural-recursion.rkt`.

## How to verify your work (mandatory protocol)

Every `.rkt` file in this unit was verified by running it under the Racket CLI. Do the same:

```
racket 01-building-lists.rkt
racket 02-structural-recursion.rkt
racket 03-natural-numbers.rkt
racket solutions.rkt
```

Expect `EXIT:0` and a stream of printed values (listed per file below). `check-expect` passes are silent on the CLI — they exist for DrRacket's teaching value — so the printed top-level expressions are your real proof. If a file prints the documented values and exits 0, the code is verified; if you edit a file, re-run it.

### Expected printed output (proof values)

- `01-building-lists.rkt`: 51 lines — starts `'()`, `#true`, `#false`, then the cons chains `(cons 1 (cons 2 (cons 3 '())))`, element access `1`, `42`, `2`, `3`, predicate answers, `length` counts, `append`/`reverse` chains, `member?`/`list-ref` lookups, the three-way squares build, and the two last-element idioms ending in `30`, `30`.
- `02-structural-recursion.rkt`: 29 lines — template strings, the three equal list spellings + `#true`, then `0 6 12` (sum), `0 4` (length), `#true #true #false` (all-positive?), `'()` `(list 2 4 6)` (double-all), `1 24` (product), `0 14` (sum-of-squares), `0 3 0` (count-evens), `#true #false` (contains?), and the side-by-side `6 #true (list 2 4 6)`.
- `03-natural-numbers.rkt`: 25 lines — the `add1` chain `1 2 3 4`, predicates, cancel pairs `5 5`, template strings, `1 120` (factorial), `0 10` (sum-to), `1 32` (pow2), `'()` + countdown chains, `'()` + count-up chain, `"" "****" "*******"` (star-string), `"LIFTOFF!"` + the full rocket line, `0 10 27` (digit-sum).
- `solutions.rkt`: 30 lines — the exact recap block printed at the bottom of `answers.md`.

## Session plan (suggested, 1h sessions)

1. **Session 1** — `01-building-lists.md` sections 1–14; do the exercises; build something silly (a list of your last five meals).
2. **Session 2** — `02-structural-recursion.md` sections 1–5. Hand-trace `sum` and `my-length` until they're boring. Then sections 6–9.
3. **Session 3** — `02` sections 10–12; in-class problems 1–5.
4. **Session 4** — `03-natural-numbers.md`; hand-trace `factorial` and `countdown`; homework problems 6–9.
5. **Session 5** — homework problems 10–14 (the challenge set); compare with `answers.md` + `solutions.rkt`.

## Source material mined

Built from the CS135 course notes; content re-derived and verified in
these files. See `cheat-sheet.md` at the course root for the BSL
reference.
