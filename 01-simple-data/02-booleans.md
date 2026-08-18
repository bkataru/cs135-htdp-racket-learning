# 02 — Booleans: True, False, and Everything In Between

**File:** `02-booleans.md` · **Code:** `02-booleans.rkt` (verified: `racket 02-booleans.rkt`, EXIT:0)

Numbers alone can't make decisions. This lesson introduces the second data
type of the course — the **Boolean** — and with it the ability to *ask
questions* about your data: is this number positive? is it within range? is it
a leap year? Booleans are the fuel for every `if` and `cond` in the next
lessons, so we build the foundation here: the two values, the comparison
operators, the logic combinators `and`/`or`/`not`, and the family of
**predicates** that answer yes/no questions.

---

## Learning goals

By the end of this lesson you will be able to:

1. Name the two Boolean values and their shorthand forms.
2. Compare numbers with `< > <= >= =`, including chained comparisons.
3. Explain precisely when to use `=` vs `equal?` — and why `(= "cat" "cat")`
   is an *error*, not `#false`.
4. Combine Booleans with `and`, `or`, `not` and hand-evaluate them by
   substitution.
5. Recognize and use the built-in predicates: `zero?`, `positive?`,
   `negative?`, `even?`, `odd?`, and the type predicates `number?`,
   `boolean?`, `string?`, `symbol?`.
6. Write your own Boolean-producing functions from a spec.

---

## 1. The two Boolean values

A **Boolean** is a value that is either `#true` or `#false` — nothing else.
That's the whole type: two values.

```racket
#true                 ; the one true value
#false                ; the one false value
#t                    ; shorthand for #true (same value, same printing)
#f                    ; shorthand for #false
```

Two things worth noting immediately:

- The hash signs are part of the syntax — `#true` is not a variable named
  "true", it's a literal, just like `3` is a literal.
- `#t` and `#true` are literally the *same value*. They print as `#true`.
  Same for `#f`/`#false`. Pick one spelling and be consistent; this course
  uses the long forms for readability.

Where do Booleans come from? **Comparisons.** Any expression of the shape
`(< a b)` produces a Boolean:

```racket
(< 3 5)               ; => #true
(> 3 5)               ; => #false
(<= 5 5)              ; => #true
(>= 5 5)              ; => #true
(= 3 3)               ; => #true    numeric equality ONLY
(= 3 3.0)             ; => #true    3.0 is the exact value 3 in BSL
(= 3 4)               ; => #false
```

The table of comparison operators:

| Operator | Means | Example → result |
|---|---|---|
| `<` | strictly less than | `(< 3 5)` → `#true` |
| `>` | strictly greater than | `(> 3 5)` → `#false` |
| `<=` | less than or equal | `(<= 5 5)` → `#true` |
| `>=` | greater than or equal | `(>= 5 5)` → `#true` |
| `=` | numerically equal | `(= 3 3.0)` → `#true` |

### Chained comparisons

Like `+` and `*`, the comparisons accept **more than two arguments** — and
the meaning is the intuitive one: every adjacent pair must satisfy the
relation.

```racket
(= 4 4 4)             ; => #true    all equal
(< 1 2 3)             ; => #true    chained: 1<2 AND 2<3
(< 1 3 2)             ; => #false
```

`(< 1 2 3)` reads as "1 is less than 2 AND 2 is less than 3". This is exactly
the kind of multi-way check you'd otherwise write with two comparisons joined
by `and` — and indeed that's what it compiles to in your head.

---

## 2. `=` vs `equal?` — the gotcha that bites everyone

Here is the single most common Boolean mistake in week one:

> **`=` works on numbers only. `equal?` works on any data.**

```racket
(equal? 3 3)          ; => #true    same as (= 3 3) for numbers
(equal? 3 3.0)        ; => #true    both are the exact value 3 in BSL
(equal? "cat" "cat")  ; => #true    works on strings
(equal? #true #true)  ; => #true    works on booleans
(equal? 'a 'a)        ; => #true    works on symbols
```

And the classic mistake:

```racket
;; (= "cat" "cat")   ; ERROR: = expects numbers!
```

The error message matters. Racket does **not** quietly answer `#false` when
you feed `=` the wrong types — it refuses to run the program. That's the BSL
philosophy: catch mistakes *before* they become silent wrong answers. (Why
does `(equal? 3 3.0)` return `#true`? Because in BSL, `3.0` is read as the
exact value `3` — they are literally the same number. And in general, `=` and
`equal?` agree on numbers, since for numbers "equal" means "the same
value".)

For this unit the rule is simple:

- **Comparing numbers** → `=` (or `< > <= >=`).
- **Comparing anything else** (strings, symbols, booleans, later: lists and
  structs) → `equal?` (or the specialized `string=?`, `symbol=?`, which we
  meet in lesson 05).

---

## 3. `and`, `or`, `not` — combining Booleans

Real questions are rarely a single comparison. "Is this a valid date?" is
"month is 1–12 AND day is 1–31". Racket gives you three combinators:

- **`(and a b ...)`** — `#true` only if *every* input is `#true`.
- **`(or a b ...)`** — `#true` if *any* input is `#true`.
- **`(not a)`** — flips the value.

```racket
(and #true #true)     ; => #true
(and #true #false)    ; => #false
(or #false #true)     ; => #true
(or #false #false)    ; => #false
(not #true)           ; => #false
(not #false)          ; => #true
```

Like `+`, they take any number of arguments:

```racket
(and (> 5 3) (< 5 10) (even? 4))   ; => #true
(or (= 1 2) (= 1 3) (= 1 1))       ; => #true
```

The two-row summary worth memorizing:

| Expression | Result | Reads as |
|---|---|---|
| `(and #false anything)` | `#false` | one "no" kills the whole `and` |
| `(and #true anything)` | `anything` | `and` is "all must hold" |
| `(or #true anything)` | `#true` | one "yes" wins the whole `or` |
| `(or #false anything)` | `anything` | `or` is "at least one must hold" |

### Substitution, as always

`and`/`or`/`not` evaluate by the same substitution rule as arithmetic:

```racket
;;   (and (> 5 3) (< 5 10) (even? 4))
;; = (and #true #true #true)
;; = #true
(and (> 5 3) (< 5 10) (even? 4))   ; => #true
```

```racket
;;   (not (and #true #false))
;; = (not #false)
;; = #true
(not (and #true #false))           ; => #true
```

The nesting is the same inside-out pattern as `(+ 2 (* 3 4))` from lesson 01:
evaluate the innermost expressions first, then work outward. `and` and `or`
are the first place you'll see expressions *inside* expressions that aren't
pure arithmetic — the substitution habit pays off immediately.

---

## 4. Predicates — questions as functions

A **predicate** is any function that produces a Boolean. Racket's built-in
predicates form a family, and the naming convention is the giveaway: they all
end in `?`. The `?` is not decoration — it tells you "this is a yes/no
question".

### Numeric predicates

```racket
(zero? 0)             ; => #true
(zero? 5)             ; => #false
(positive? 5)         ; => #true
(positive? -5)        ; => #false
(negative? -5)        ; => #true
(even? 4)             ; => #true
(even? 7)             ; => #false
(odd? 4)              ; => #false
(odd? 7)              ; => #true
```

| Predicate | `#true` when... |
|---|---|
| `(zero? n)` | `n` is 0 |
| `(positive? n)` | `n > 0` |
| `(negative? n)` | `n < 0` |
| `(even? n)` | `n` is divisible by 2 |
| `(odd? n)` | `n` is not divisible by 2 |

### Type predicates

Every data type has a "is this value one of these?" predicate, which will
become central when we meet mixed data later:

```racket
(number? 3)           ; => #true
(number? "three")     ; => #false
(boolean? #true)      ; => #true
(boolean? 3)          ; => #false
(string? "hi")        ; => #true
(string? 'hi)         ; => #false
(symbol? 'hi)         ; => #true
(symbol? "hi")        ; => #false
```

Notice the pattern: `string?` is `#false` for a symbol, and `symbol?` is
`#false` for a string. Each type predicate is picky about *its own* type and
rejects everything else. This exact discipline is what makes BSL programs
fail loudly instead of silently misbehaving.

---

## 5. Worked examples (full mini-recipe)

### Example 1 — `in-range?`

**Problem:** Given a number `x` and bounds `lo`, `hi`, answer: is `x` between
`lo` and `hi` **inclusive**?

```racket
;; in-range? : Number Number Number -> Boolean
;; produces #true if x is between lo and hi, inclusive
;; Examples:    (in-range? 15 10 20) => #true
;;              (in-range? 10 10 20) => #true   (inclusive at lo)
;;              (in-range? 9 10 20)  => #false
;; Template:    simple data: combine the two comparisons with and
(define (in-range? x lo hi)
  (and (<= lo x) (<= x hi)))
```

**Trace:**

```racket
;;   (in-range? 15 10 20)
;; = (and (<= 10 15) (<= 15 20))
;; = (and #true #true)
;; = #true
```

**Output:** `(in-range? 15 10 20)` → `#true`, `(in-range? 9 10 20)` → `#false`.

Why two comparisons and not one? "Between lo and hi" is *two* facts: "at
least lo" AND "at most hi". Each fact is one comparison; `and` joins them.
This is the template for a huge class of "is it in this range?" functions.

### Example 2 — `leap-year?`

**Problem:** Given a year, answer: is it a leap year? The full rule is
three-tiered: divisible by 4, **except** centuries (divisible by 100),
**unless** also divisible by 400.

```racket
;; leap-year? : Number -> Boolean
;; produces #true if y is a leap year: divisible by 4, except centuries,
;; unless also divisible by 400
;; Examples:    (leap-year? 2024) => #true
;;              (leap-year? 2023) => #false
;;              (leap-year? 2000) => #true   (century, but /400)
;;              (leap-year? 1900) => #false  (century, not /400)
(define (leap-year? y)
  (and (= 0 (remainder y 4))
       (or (not (= 0 (remainder y 100)))
           (= 0 (remainder y 400)))))
```

**How to read it:** "divisible by 4" is the outer `and`. Then the exception —
"not a century, OR (a century that is divisible by 400)" — is the inner `or`.
Translation: *y is leap iff it's divisible by 4 AND (it's not a century OR
it's a /400 century).* The `remainder` trick `(= 0 (remainder y 4))` is the
standard "is divisible by" idiom, worth memorizing.

**Output:** `(leap-year? 2024)` → `#true`, `(leap-year? 1900)` → `#false`,
`(leap-year? 2000)` → `#true`.

### Example 3 — `right-triangle?`

**Problem:** Given three side lengths `a b c` with `c` the longest, answer:
does `a² + b² = c²` hold (the Pythagorean theorem)?

```racket
;; right-triangle? : Number Number Number -> Boolean
;; produces #true if a^2 + b^2 = c^2, given c is the longest side
;; Examples:    (right-triangle? 3 4 5) => #true
;;              (right-triangle? 2 2 3) => #false
(define (right-triangle? a b c)
  (= (+ (sqr a) (sqr b)) (sqr c)))
```

**Output:** `(right-triangle? 3 4 5)` → `#true`, `(right-triangle? 5 12 13)`
→ `#true`, `(right-triangle? 2 2 3)` → `#false`.

Note the shape: `(= <computed-value> <expected-value>)`. The left side
computes the sum of squares; the right side squares the hypotenuse; the `=`
asks whether they match. This "compute both sides, then compare" pattern is
how most Boolean functions on numbers are built.

### Example 4 — `all-same-sign?`

**Problem:** Given three numbers, answer: are they all positive or all
negative?

```racket
;; all-same-sign? : Number Number Number -> Boolean
;; produces #true if all three inputs are positive, or all three are negative
;; Examples:    (all-same-sign? 1 2 3) => #true
;;              (all-same-sign? -1 -2 -3) => #true
;;              (all-same-sign? 1 -2 3) => #false
;;              (all-same-sign? 0 1 2) => #false  (zero is neither sign)
(define (all-same-sign? a b c)
  (or (and (positive? a) (positive? b) (positive? c))
      (and (negative? a) (negative? b) (negative? c))))
```

**How to read it:** "all positive" is one `and`; "all negative" is another
`and`; the `or` says *either* case is acceptable. This is a clean example of
`or` of `and`s — a pattern you'll see constantly (it's how "X is one of these
several bundled conditions" gets written).

**Output:** `(all-same-sign? -1 -2 -3)` → `#true`, `(all-same-sign? 1 -2 3)`
→ `#false`.

### Example 5 — `is-close?`

**Problem:** Given two numbers and a tolerance, answer: are they within the
tolerance of each other?

```racket
;; is-close? : Number Number Number -> Boolean
;; produces #true if |a - b| is less than the given tolerance
;; Examples:    (is-close? 3.14 3.14159 0.01) => #true
;;              (is-close? 3.14 3.14159 0.0001) => #false
(define (is-close? a b tol)
  (< (abs (- a b)) tol))
```

**Output:** `(is-close? 3.14 3.14159 0.01)` → `#true` (they differ by about
0.0016, which is under 0.01), `(is-close? 3.14 3.14159 0.0001)` → `#false`.

This function is a *generalization* of `=` for floating-point work — and it's
exactly the comparison `check-within` uses internally. Every time you write
`(check-within f x 0.001)`, you're asking this question.

### Example 6 — `xor` (exclusive or)

**Problem:** Given two Booleans, answer: is **exactly one** of them `#true`?
(BSL has no built-in `xor` — build it from `and`, `or`, `not`.)

```racket
;; xor : Boolean Boolean -> Boolean
;; produces #true if exactly one input is #true
;; Examples:    (xor #true #false) => #true
;;              (xor #true #true) => #false
;;              (xor #false #false) => #false
;; (BSL has no built-in xor — build it from and/or/not)
(define (xor p q)
  (or (and p (not q))
      (and (not p) q)))
```

**How to read it:** "p is true and q is not" OR "q is true and p is not".
Exactly one true. Note how the two `and`s each *exclude* the other input —
that's what makes it exclusive.

**Trace:**

```racket
;;   (xor #true #false)
;; = (or (and #true (not #false)) (and (not #true) #false))
;; = (or (and #true #true) (and #false #false))
;; = (or #true #false)
;; = #true
```

**Output:** `(xor #true #false)` → `#true`, `(xor #true #true)` → `#false`.

---

## 6. Full truth tables (reference)

| `p` | `q` | `(and p q)` | `(or p q)` | `(xor p q)` | `(not p)` |
|---|---|---|---|---|---|
| `#true` | `#true` | `#true` | `#true` | `#false` | `#false` |
| `#true` | `#false` | `#false` | `#true` | `#true` | `#false` |
| `#false` | `#true` | `#false` | `#true` | `#true` | `#true` |
| `#false` | `#false` | `#false` | `#false` | `#false` | `#true` |

Drill: cover the answer columns and reproduce the table from the definitions
in Section 3. Two minutes of this now saves an hour of debugging later.

---

## Gotchas

1. **`(= "cat" "cat")` is an error, not `#false`.** `=` is numbers-only.
   For strings use `equal?` (or `string=?` from lesson 05).
2. **`#t` and `#true` are the same value** — don't treat them as different
   "kinds" of true. Pick one spelling and stick to it.
3. **`(and ...)` vs `(or ...)` direction.** `and` needs *all*; `or` needs
   *any*. One flipped letter (writing `or` where you meant `and`) is a
   classic silent bug — check your logic words, not just your parens.
4. **Inclusive vs exclusive bounds.** `(in-range? 10 10 20)` is `#true`
   because `<=` is inclusive. If a spec says "strictly between", you need
   `<` — read specs for "between" vs "strictly between".
5. **`even?`/`odd?` on inexact numbers** — `(even? 4.0)` is `#true`, but
   `(even? 4.5)` errors. Evenness is an integer concept.
6. **Zero is neither positive nor negative.** `(positive? 0)` and
   `(negative? 0)` are both `#false`. If a spec must include zero, handle it
   explicitly (you'll see this bite in the `sign` function next lesson).
7. **`(not (= 0 (remainder y 100)))` reads awkwardly — that's normal.** The
   "is not divisible by" idiom always looks like that. Write it once, then
   reuse.

---

## Why this matters

Every decision a program makes — routing a packet, approving a loan,
validating a form, moving a game piece — is ultimately a Boolean computation
composed from comparisons and `and`/`or`/`not`. The predicates and combinators
in this lesson are the raw material of *all* control flow: next lesson's
`if`/`cond` literally *are* "do this when the Boolean is `#true`, that when
it's `#false`". And the `leap-year?` rule is your first taste of turning a
messy real-world spec ("except centuries, unless...") into precise, testable
logic — which is what a programmer does all day.

## Fun hook

The `xor` you just built from scratch is the same logic gate that lives
inside your CPU by the billion — every adder circuit in every processor is
built from `and`/`or`/`not` gates combined exactly the way you combined them.
You didn't just write a toy function; you reimplemented a piece of a
microprocessor. Also: the leap-year rule exists because the Earth's orbit is
365.2422 days — the Gregorian calendar's three-tier correction accumulates
to a drift of about one day per 3,300 years. Your `(leap-year? 2100)` will
return `#false`, and it will be *right*.

---

## Practice pointers

- Re-run `02-booleans.rkt` and match every printed value against the
  `; =>` comments.
- Hand-trace `(xor #true #true)` by substitution before checking the file.
  Expect `#false`.
- Before next session, write `leap-year?` from memory without looking. If
  you can reproduce the "divisible by 4, except centuries, unless /400"
  structure cold, you've internalized `and`/`or` nesting for good.
