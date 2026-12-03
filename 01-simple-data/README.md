# Unit 01: Simple Forms of Data

The opening unit of CS135: numbers, booleans, functions, conditionals, and
text data, plus the **6-step Design Recipe**, the methodology the whole
course runs on. By the end of this unit you can turn an informal problem
statement into a specified, tested, working function.

**Estimated time:** ~3 hours of guided work (+ assignments).

---

## What this unit covers

| Lesson | Files | Core ideas |
|---|---|---|
| 01. Numbers | `01-numbers.md` / `.rkt` | Prefix notation, exact vs inexact numbers, substitution evaluation, `+ - * / sqr sqrt expt abs min max`, the division family (`quotient`/`remainder`/`modulo`), first functions |
| 02. Booleans | `02-booleans.md` / `.rkt` | `#true`/`#false`, comparisons `< > <= >= =`, `=` vs `equal?`, `and`/`or`/`not`, predicates (`zero? positive? negative? even? odd?` + type predicates), Boolean functions |
| 03. Functions | `03-functions.md` / `.rkt` | `define` for values and functions, BSL's no-zero-arg rule, function composition, **the 6-step Design Recipe**, `check-expect` vs `check-within` |
| 04. Conditionals | `04-conditionals.md` / `.rkt` | `if` (exactly two branches), `cond` (multi-branch), `else`, clause order as logic, symbols as tags (`'positive`, `'red`) |
| 05. Strings & Symbols | `05-strings-symbols-chars.md` / `.rkt` | Strings (`string-length`, `string-append`, `substring`, `string=?`, conversions), symbols vs strings, characters (`char->integer`) |

**Assignments:** `assignments.md` (7 in-class + 7 homework problems) ·
**Solutions:** `answers.md` (explanations) + `solutions.rkt` (verified code).

---

## Learning goals

After this unit you can:

1. Read and write BSL in prefix notation and evaluate any expression by
   substitution, step by step.
2. Explain exact vs inexact numbers, including BSL's exact-decimal behavior,
   and choose `check-expect` vs `check-within` accordingly.
3. Combine Booleans with `and`/`or`/`not` and use the predicate family
   fluently.
4. Define values and functions, and compose small functions into larger
   ones.
5. Walk the 6-step design recipe cold: data definition → signature →
   purpose → examples → template → body → tests.
6. Branch with `if` and `cond`, order clauses correctly, and use symbols as
   data tags.
7. Manipulate strings, symbols, and characters without mixing up their
   types.

---

## Prerequisites

- Racket with DrRacket installed (Beginning Student language level).
- The `htdp-beginner-reader.ss` language header is used by every `.rkt` in
  this unit. Copy the header from any file here; do not hand-type it.
- No prior programming required. Comfort with algebra (formulas like
  `2πr`, `a² + b² = c²`) helps.

---

## How to navigate

```
README.md                    <- you are here
01-numbers.md                <- start here
02-booleans.md               <- then here (uses 01's substitution skill)
03-functions.md              <- the design recipe: the core of the course
04-conditionals.md           <- branching on what 02 and 03 built
05-strings-symbols-chars.md  <- text data; completes the type toolkit
assignments.md               <- practice: in-class then homework
answers.md / solutions.rkt   <- solutions, after you've tried
```

Recommended flow for a session: read one lesson, run its `.rkt`, do the
lesson's practice pointers, then move on. Do `assignments.md` Part A with
your tutor and Part B solo. Peek at answers only after attempting.

---

## Verification

Every `.rkt` file in this unit is CLI-verified: the file ends with
top-level expressions that print expected values, so running it *is* the
test.

From the repo root:

```
racket 01-simple-data/01-numbers.rkt
racket 01-simple-data/02-booleans.rkt
racket 01-simple-data/03-functions.rkt
racket 01-simple-data/04-conditionals.rkt
racket 01-simple-data/05-strings-symbols-chars.rkt
racket 01-simple-data/solutions.rkt
```

Each must exit 0 and print the values annotated with `; expect` comments in
the file. In DrRacket, the same files show the `check-expect`/`check-within`
results; those tests are for teaching, and the CLI print values are the proof.

---

## Gotchas introduced in this unit (quick recall)

1. `(= "cat" "cat")` is an **error**; `=` is numbers-only.
2. `(define (f) 42)` is **rejected by BSL**; zero-input things are values.
3. `'positive` is a **symbol**; `"positive"` is a **string**. Different types.
4. `cond` clauses fire **first `#true` wins**; order is logic.
5. In BSL, decimal literals are **exact rationals**: `(+ 0.1 0.2)` is
   exactly `0.3`.
6. `(string->number "0")` is `0`, not `#false`; wrap with `number?` (a non-Boolean in `cond` errors in BSL!).
7. Inexact result → `check-within`; exact result → `check-expect`.
