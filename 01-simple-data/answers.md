# 01 — Simple Data: Answers

**Solutions to every problem in `assignments.md`** (A1–A7, B1–B7, plus the B7
stretch). The full verified code lives in `solutions.rkt` — every block below
is copied from that file, which runs clean with `racket solutions.rkt`
(EXIT:0, all printed values as shown). Read each solution *after* attempting
the problem, and for the marked problems, hand-trace the substitution before
reading the trace here.

---

## Part A — In-class

### A1. Bare expressions

Four one-shot expressions — no `define`, just arithmetic composed the way
lesson 01 taught:

```racket
;; (a) area of a circle with radius 7:
(* 3.14159 7 7)                     ; => 153.93791
;; (b) hypotenuse of a 3-4 right triangle:
(sqrt (+ (sqr 3) (sqr 4)))          ; => 5
;; (c) mean of 12, 18, and 27:
(/ (+ 12 18 27) 3)                  ; => 19
;; (d) tens digit of 1234:
(quotient (remainder 1234 100) 10)  ; => 3
;;    (remainder 1234 100) => 34, then (quotient 34 10) => 3
```

**Why each works:**

- (a) is just the formula `πr²` written in prefix notation: the operator
  `*` first, then the three operands.
- (b) evaluates inside-out: `(sqr 3)` → 9, `(sqr 4)` → 16, `(+ 9 16)` → 25,
  `(sqrt 25)` → 5. This is the substitution rule, end to end.
- (c) is `(+ 12 18 27) = 57`, then `(/ 57 3) = 19`. Note `(/ 57 3)` is exact
  `19`, not `19.0`.
- (d) peels digits with the lesson-01 technique: `(remainder 1234 100)` is
  `34` (the last two digits); `(quotient 34 10)` is `3` (the tens digit).
  Chain them and you've extracted one digit — the same machinery you'll use
  on lists of digits later.

### A2. `circle-circumference`

```racket
;; Signature:   circle-circumference : Number -> Number
;; Purpose:     produces the circumference of a circle: 2 * pi * r
;; Examples:    (circle-circumference 1) ~ 6.28318
;; Template:    (define (circle-circumference r) ...)
(define (circle-circumference r)
  (* 2 3.14159 r))
(check-within (circle-circumference 1) 6.28318 0.001)
(check-within (circle-circumference 2) 12.56636 0.001)
```

**Why `check-within`, not `check-expect`?** The purpose comment says "2 · π · r"
and we're using `3.14159` as π. In BSL this is all exact rational arithmetic,
so the values happen to come out exactly — but the *habit* matters: any
computation that could involve a genuinely inexact value (like `(sqrt 2)`,
or any port of this code outside BSL) needs a tolerance. The `0.001` says
"within a thousandth of a unit is close enough." Inexact results →
`check-within`; exact results → `check-expect`. Both tests pass:
`(circle-circumference 1)` → `6.28318`.

### A3. `strictly-between?`

```racket
;; Signature:   strictly-between? : Number Number Number -> Boolean
;; Purpose:     produces #true if x is strictly between lo and hi
;;              (both inequalities exclusive)
;; Examples:    (strictly-between? 15 10 20) => #true
;;              (strictly-between? 10 10 20) => #false
;;              (strictly-between? 20 10 20) => #false
;; Template:    combine the two exclusive comparisons with and
(define (strictly-between? x lo hi)
  (and (< lo x) (< x hi)))
(check-expect (strictly-between? 15 10 20) #true)
(check-expect (strictly-between? 10 10 20) #false)
(check-expect (strictly-between? 20 10 20) #false)
```

**The whole point of this problem is the boundaries.** `in-range?` used
`<=` (inclusive) on both ends; `strictly-between?` uses `<` on both ends.
The difference is exactly visible in the tests: `x = 10` with `lo = 10` is
`#false` here (it was `#true` there). When a spec says "strictly between,"
read it as "both comparisons exclusive" — one flipped operator changes the
function's entire meaning. Trace: `(strictly-between? 15 10 20)` →
`(and (< 10 15) (< 15 20))` → `(and #true #true)` → `#true`.

### A4. `one-or-three-true?`

```racket
;; Signature:   one-or-three-true? : Boolean Boolean Boolean -> Boolean
;; Purpose:     produces #true if exactly one OR exactly three of the
;;              inputs are #true (odd number of trues)
;; Examples:    (one-or-three-true? #true #false #false) => #true
;;              (one-or-three-true? #true #true #true) => #true
;;              (one-or-three-true? #true #true #false) => #false
;;              (one-or-three-true? #false #false #false) => #false
;; Template:    or of the four "count" cases; each case is an and
(define (one-or-three-true? p q r)
  (or (and p q r)                    ; exactly three trues
      (and p (not q) (not r))        ; exactly one: only p
      (and (not p) q (not r))        ; exactly one: only q
      (and (not p) (not q) r)))      ; exactly one: only r
(check-expect (one-or-three-true? #true #false #false) #true)
(check-expect (one-or-three-true? #true #true #true) #true)
(check-expect (one-or-three-true? #true #true #false) #false)
(check-expect (one-or-three-true? #false #false #false) #false)
```

**How to think about it:** enumerate the *cases that should answer
`#true`*, then write one clause per case and join with `or`. The cases:
"all three true" (one clause), and "exactly one true" — which splits into
*three* sub-cases: only `p`, only `q`, only `r` — each written as an `and`
that asserts the one true input and *negates the other two*. The `not`s are
what enforce "exactly": without `(not q)`, the clause `(and p ...)` would
also fire when both `p` and `q` are true.

Trace the tricky middle case: `(one-or-three-true? #true #true #false)` →
clause 1: `(and #true #true #false)` → `#false`; clause 2: `(and #true
(not #true) (not #false))` → `(and #true #false #true)` → `#false`; clause 3:
`(and (not #true) #true (not #false))` → `#false`; clause 4: `(and (not
#true) (not #true) #false)` → `#false`. All four clauses fail → the whole
`or` is `#false`. Two trues, correctly rejected.

### A5. `cube` (full recipe)

```racket
;; STEP 1 — Data Definition: the input is a Number, the output is a Number.
;; STEP 2 — Signature:       cube : Number -> Number
;; STEP 3 — Purpose:         produces the cube of x: x * x^2
;; STEP 4 — Examples:        (cube 2) => 8, (cube 3) => 27, (cube -2) => -8
;; STEP 5 — Template:        (define (cube x) ...)
;; STEP 6 — Body + tests:    composition: cube calls sqr
(define (cube x)
  (* x (sqr x)))
(check-expect (cube 2) 8)
(check-expect (cube 3) 27)
(check-expect (cube -2) -8)
```

**Recipe notes:**

- Step 4 is written *before* the body — the three examples pin down the
  behavior (including the negative case, which catches sign errors).
- The body uses **composition**: `cube` doesn't know what "square" is; it
  calls `sqr`. Trace: `(cube 3)` → `(* 3 (sqr 3))` → `(* 3 9)` → `27`.
- `(cube -2)` → `(* -2 (sqr -2))` → `(* -2 4)` → `-8`. The `sqr` handles
  the sign correctly (square is always positive); only the outer `*` keeps
  the sign.

### A6. `sign` with symbols

```racket
;; Signature:   sign : Number -> Symbol
;; Purpose:     produces 'negative, 'zero, or 'positive for a number
;; Examples:    (sign -5) => 'negative, (sign 0) => 'zero, (sign 5) => 'positive
;; Template:    cond with one clause per case, else as catch-all
(define (sign n)
  (cond
    [(< n 0) 'negative]
    [(= n 0) 'zero]
    [else 'positive]))
(check-expect (sign -5) 'negative)
(check-expect (sign 0) 'zero)
(check-expect (sign 5) 'positive)
```

**The design decisions:**

- The output type is **Symbol** — `'negative` is a tag, not text. This is
  exactly the "symbols as tags" pattern from lesson 04, and it's why the
  expected values in the tests carry the quote: `'negative`.
- `else` is used for the last clause. Since the first two clauses rule out
  `< 0` and `= 0`, everything that remains is `> 0` — `else` is the honest
  spelling of "positive."
- Clause order here is safe because the cases are mutually exclusive
  (a number can't be both negative and zero). Contrast `bmi-category`,
  where order was *the* logic.

### A7. `initials` and `shout`

```racket
;; Signature:   initials : String String -> String
;; Purpose:     produces the initials of a first and last name
;; Examples:    (initials "Aaron" "Turner") => "AT"
(define (initials first last)
  (string-append (substring first 0 1) (substring last 0 1)))
(check-expect (initials "Aaron" "Turner") "AT")
(check-expect (initials "Grace" "Hopper") "GH")
```

```racket
;; Signature:   shout : String -> String
;; Purpose:     produces the input with "!!!" appended
;; Examples:    (shout "help") => "help!!!"
(define (shout s)
  (string-append s "!!!"))
(check-expect (shout "help") "help!!!")
(check-expect (shout "no") "no!!!")
```

**Why these work:**

- `initials` uses the lesson-05 half-open range: `(substring first 0 1)` is
  the first character (index 0, one character long). `string-append` joins
  the two single-character strings. `(initials "Aaron" "Turner")` →
  `(string-append "A" "T")` → `"AT"`.
- `shout` is composition in its simplest form: one `string-append` with a
  literal operand. The literal `"!!!"` is data, not magic.

---

## Part B — Homework

### B1. `distance-2d`

```racket
;; Signature:   distance-2d : Number Number Number Number -> Number
;; Purpose:     produces the Euclidean distance between (x1,y1) and (x2,y2)
;; Examples:    (distance-2d 0 0 3 4) => 5, (distance-2d 1 1 1 1) => 0
;; Trace:
;;   (distance-2d 0 0 3 4)
;; = (sqrt (+ (sqr (- 0 3)) (sqr (- 0 4))))
;; = (sqrt (+ (sqr -3) (sqr -4)))
;; = (sqrt (+ 9 16))
;; = (sqrt 25)
;; = 5
(define (distance-2d x1 y1 x2 y2)
  (sqrt (+ (sqr (- x1 x2)) (sqr (- y1 y2)))))
(check-expect (distance-2d 0 0 3 4) 5)
(check-expect (distance-2d 1 1 1 1) 0)
(check-expect (distance-2d 0 0 5 12) 13)
;; (distance-2d 1 1 2 2) would be (sqrt 2) — irrational, so a check-within
;; case would be the right test for that input:
(check-within (distance-2d 1 1 2 2) 1.41421 0.001)
```

**The structure:** this is lesson 01's `hypotenuse` generalized — the
distance formula is just the Pythagorean theorem on the *differences* of the
coordinates. `(- x1 x2)` and `(- y1 y2)` are the two legs; square them, add,
take the root.

**The testing subtlety:** `(distance-2d 0 0 3 4)` → 5 is *exact*, so
`check-expect` is right. But `(distance-2d 1 1 2 2)` → `(sqrt 2)`, an
irrational number — BSL can only approximate it, so the correct test is
`check-within`. This is the exact-vs-inexact rule from lesson 01 applied to
test choice: exact result → `check-expect`; irrational/inexact →
`check-within`.

### B2. `is-teen?`

```racket
;; Signature:   is-teen? : Number -> Boolean
;; Purpose:     produces #true if age is between 13 and 19, INCLUSIVE
;; Examples:    (is-teen? 13) => #true, (is-teen? 19) => #true
;;              (is-teen? 12) => #false, (is-teen? 20) => #false
;; Template:    one and: the two inclusive bounds
(define (is-teen? age)
  (and (>= age 13) (<= age 19)))
(check-expect (is-teen? 13) #true)
(check-expect (is-teen? 19) #true)
(check-expect (is-teen? 12) #false)
(check-expect (is-teen? 20) #false)
```

**Why the tests are the point:** the word *inclusive* is the entire
specification. Testing exactly at the boundaries (13 and 19) plus just
outside them (12 and 20) proves both `>=` and `<=` are doing their job — if
you'd written `>` or `<` by mistake, the boundary tests fail. This is the
lesson-02 `in-range?` pattern with a different name: one `and`, two
comparisons, "at least lo AND at most hi."

### B3. `donut-area` (composition)

```racket
;; Signature:   circle-area : Number -> Number
;; Purpose:     produces the area of a circle: pi * r^2
(define (circle-area r)
  (* 3.14159 (sqr r)))
;; Signature:   donut-area : Number Number -> Number
;; Purpose:     produces the area of a ring with outer radius R and
;;              inner radius r: outer circle area minus inner circle area
;; Examples:    (donut-area 2 1) => 9.42477, (donut-area 3 0) => 28.27431
;; Template:    call circle-area twice and subtract
(define (donut-area R r)
  (- (circle-area R) (circle-area r)))
(check-within (donut-area 2 1) 9.42477 0.001)
(check-within (donut-area 3 0) 28.27431 0.001)
```

**The composition lesson:** the temptation is to inline the formula —
`(- (* 3.14159 (sqr R)) (* 3.14159 (sqr r)))`. Don't. `donut-area` *is* the
difference of two circle areas, so it calls `circle-area` twice. Benefits:
the formula lives in exactly one place; if π's precision changes, one edit
fixes everything; and the function reads as its own purpose comment. The
edge case `(donut-area 3 0)` — a donut with a zero hole is a circle — falls
out for free, because `(circle-area 0)` is `0`. Compute:
`(donut-area 2 1)` → `(- 12.56636 3.14159)` → `9.42477`. The values are
exact in BSL, but `check-within` is the safe habit (see A2).

### B4. `days-in-month`

```racket
;; Signature:   days-in-month : Number -> Number
;; Purpose:     produces the number of days in month m (1-12); February
;;              has 28 (no leap years); returns 0 for invalid months
;; Examples:    (days-in-month 1) => 31, (days-in-month 2) => 28,
;;              (days-in-month 4) => 30, (days-in-month 12) => 31
;; Template:    one cond; or-of-= clauses group the same-length months
(define (days-in-month m)
  (cond
    [(or (= m 1) (= m 3) (= m 5) (= m 7) (= m 8) (= m 10) (= m 12)) 31]
    [(or (= m 4) (= m 6) (= m 9) (= m 11)) 30]
    [(= m 2) 28]
    [else 0]))
(check-expect (days-in-month 1) 31)
(check-expect (days-in-month 2) 28)
(check-expect (days-in-month 4) 30)
(check-expect (days-in-month 12) 31)
(check-expect (days-in-month 13) 0)
```

**The structure:** months with 31 days form one `or`-of-`=` clause; 30-day
months another; February its own clause; `else` catches invalid inputs
(purpose comment says so explicitly — a deliberate spec decision). The
`or`-of-`=` pattern is lesson 04's `season` structure: one question per
*group* of cases, not one per month. This is how you avoid a 12-clause
`cond` — group first, then ask.

### B5. `fizzbuzz-word` (the clause-order test)

```racket
;; Signature:   fizzbuzz-word : Number -> String
;; Purpose:     produces "fizzbuzz" if n is divisible by 3 and 5,
;;              "fizz" if divisible by 3, "buzz" if divisible by 5,
;;              otherwise the number itself as a string
;; Examples:    (fizzbuzz-word 15) => "fizzbuzz", (fizzbuzz-word 9) => "fizz",
;;              (fizzbuzz-word 10) => "buzz", (fizzbuzz-word 7) => "7"
;; Template:    cond; the combined case MUST come first (else 15 would
;;              match "fizz" and never reach "fizzbuzz")
;; Trace — why the combined clause must come FIRST:
;;   (fizzbuzz-word 15)
;; = (cond [(and (= 0 (remainder 15 3)) (= 0 (remainder 15 5))) "fizzbuzz"] ...)
;; = (cond [(and #true #true) "fizzbuzz"] ...)
;; = "fizzbuzz"
(define (fizzbuzz-word n)
  (cond
    [(and (= 0 (remainder n 3)) (= 0 (remainder n 5))) "fizzbuzz"]
    [(= 0 (remainder n 3)) "fizz"]
    [(= 0 (remainder n 5)) "buzz"]
    [else (number->string n)]))
(check-expect (fizzbuzz-word 15) "fizzbuzz")
(check-expect (fizzbuzz-word 9) "fizz")
(check-expect (fizzbuzz-word 10) "buzz")
(check-expect (fizzbuzz-word 7) "7")
(check-expect (fizzbuzz-word 30) "fizzbuzz")
```

**Why the order is the answer.** `cond` takes the first `#true` question. If
the "divisible by 3" clause came first, then `(fizzbuzz-word 15)` would
match it (15 is divisible by 3) and return `"fizz"` — wrong. The combined
clause must win the race for numbers divisible by *both* — the trace above
shows 15's first question evaluating to `#true` and claiming the result.

The `else` branch uses `number->string` because the output type is String —
the number must be *converted*, not returned as a number. This problem
touches everything from the unit: `remainder` (01), `and` (02), `cond`
order (04), `number->string` (05).

### B6. `vowel?`

```racket
;; Signature:   vowel? : Character -> Boolean
;; Purpose:     produces #true if ch is a lowercase vowel (a, e, i, o, u);
;;              uppercase letters are out of scope
;; Examples:    (vowel? #\a) => #true, (vowel? #\b) => #false,
;;              (vowel? #\A) => #false
;; Template:    one big or of char=? comparisons — no cond needed
(define (vowel? ch)
  (or (char=? ch #\a)
      (char=? ch #\e)
      (char=? ch #\i)
      (char=? ch #\o)
      (char=? ch #\u)))
(check-expect (vowel? #\a) #true)
(check-expect (vowel? #\e) #true)
(check-expect (vowel? #\b) #false)
(check-expect (vowel? #\A) #false)
```

**Why no `cond`?** The function is a single yes/no question: "is the input
one of these five characters?" That's exactly what `or` of equality
comparisons expresses — the same shape as `days-in-month`'s 31-day clause,
just for characters. A `cond` version would be five clauses, each answering
`#true` or falling through — more typing, same semantics. The purpose
comment scopes the contract: uppercase letters are deliberately *out of
scope*, and the `(vowel? #\A)` test documents that this is a decision, not
an oversight. (Making it case-insensitive would be a design change — e.g.
`char-downcase` first — not a bug fix.)

### B7. `username` (challenge)

```racket
;; Signature:   username : String String -> String
;; Purpose:     produces first-initial (lowercased) + last name (lowercased)
;; Examples:    (username "Aaron" "Turner") => "aturner"
;;              (username "Grace" "Hopper") => "ghopper"
;; Template:    compose substring, string-downcase, string-append
(define (username first last)
  (string-append (string-downcase (substring first 0 1))
                 (string-downcase last)))
(check-expect (username "Aaron" "Turner") "aturner")
(check-expect (username "Grace" "Hopper") "ghopper")
```

**How it composes:** three string operations in one expression.
`(substring first 0 1)` → `"A"`; `(string-downcase "A")` → `"a"` — that's
the first piece. `(string-downcase "Turner")` → `"turner"` — the second.
`string-append` joins them: `"a" + "turner"` = `"aturner"`. Each function
does one job; the expression reads left-to-right like a pipeline: *take the
first character, lowercase it, then lowercase the whole last name, then
glue.* This is the lesson-05 "compose three primitives" pattern — the same
shape as `initials`, one level deeper.

**Stretch — `initials3`:** trivial generalization of `initials` to three
names:

```racket
;; Signature:   initials3 : String String String -> String
;; Purpose:     produces the three initials of first, middle, last names
;; Examples:    (initials3 "Alan" "Mathison" "Turing") => "AMT"
(define (initials3 first middle last)
  (string-append (substring first 0 1)
                 (substring middle 0 1)
                 (substring last 0 1)))
(check-expect (initials3 "Alan" "Mathison" "Turing") "AMT")
```

`(initials3 "Alan" "Mathison" "Turing")` → `(string-append "A" "M" "T")` →
`"AMT"`. The pattern scales: two names, three names — same idea, one more
`substring` + argument.

---

## Marking guide (what your tutor checks)

For every problem, in order of importance:

1. **Recipe discipline:** data definition, signature, purpose, examples
   before body — all present, in comments.
2. **Type correctness:** `Symbol` vs `String` vs `Number` outputs used
   consistently (A6's `'negative` vs `"negative"` is the classic slip).
3. **Test choice:** `check-expect` for exact, `check-within` for inexact
   (A2, B1).
4. **Ordering logic:** `fizzbuzz-word`'s combined clause first (B5);
   `days-in-month`'s groups (B4).
5. **Composition over copy-paste:** `cube` calls `sqr` (A5); `donut-area`
   calls `circle-area` (B3).
6. **Boundary honesty:** `is-teen?`'s tests at 13 and 19 (B2);
   `strictly-between?`'s tests at the bounds (A3).

All of these are *habits*, not knowledge — the assignments are how they
become habits. `solutions.rkt` runs clean end to end (EXIT:0) as the final
proof.
