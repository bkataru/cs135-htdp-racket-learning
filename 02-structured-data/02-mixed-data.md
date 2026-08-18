# 02 — Mixed Data: When a Value Is "One Of" Several Types

**File:** `02-mixed-data.rkt` (run it: `racket 02-mixed-data.rkt`) · **Time:** ~1.5 h

## Learning Goals

By the end of this lesson you can:

- Write a **"one of" data definition**: `;; A Shape is one of: …` with one line
  per case.
- **Derive the function template mechanically from the data definition**: one
  `cond` clause per case, the case's predicate as the question, the case's
  selectors available in the body. *This is the skill CS135 actually assesses.*
- Handle unions of structs (`circle` or `square`), unions of structs with
  *different* fields (`manager` or `worker`), struct-or-primitive unions
  (`Number` or `#false`), and unions of symbols (`'red` `'yellow` `'green`).
- Use the built-in type predicates `number?`, `string?`, `boolean?`, `symbol?`
  as clause questions, exactly like struct predicates.
- Predict what happens (and why) when a clause's question can't handle another
  case's values — and order your clauses safely.

## The Problem: One Value, Several Possible Shapes

Last lesson every function consumed exactly one kind of struct. But the real
world is full of "or": a shape is a circle **or** a square; a grade is a number
**or** an excuse; a payment is cash **or** a card **or** a check. A function
that handles a *shape* has to cope with any of the possibilities.

The whole trick: **write down the possibilities as a data definition, and the
data definition tells you how to write the function.** Nothing is memorized;
everything is read off the comment.

## 1. The "One Of" Data Definition

Here is the notation, exactly as you'll write it every time:

```racket
;; A Shape is one of:
;; - (make-circle Number)      -- a circle; field is the radius
;; - (make-square Number)      -- a square; field is the side length

(define-struct circle (radius))
(define-struct square (side))

(make-circle 2)
(make-square 5)
(circle? (make-circle 2))
(square? (make-circle 2))
(square? (make-square 5))
```

**Output:** `(make-circle 2)`, `(make-square 5)`, `#true`, `#false`, `#true`.

Three pieces of notation to internalize:

- `;; A Shape is one of:` — the headline: "values of type Shape come in more
  than one flavor."
- One bullet per flavor. Each bullet names a *constructor pattern* with
  placeholder types for its fields: `(make-circle Number)` means "any value
  `(make-circle r)` where `r` is a number."
- The `--` trailing comment gives the **interpretation** of the case: what that
  flavor *means*. Same job as `interp.` in a plain struct data definition.

`square?` on a circle is `#false` — the predicates are what make mixed data
manageable. Every case gets a question you can ask a value.

## 2. THE Key Skill: Deriving the Template from the Data Definition

This is the one thing the exam will hammer. It's also completely mechanical.
Look at the two sides:

| In the data definition… | In the function template… |
|---|---|
| a **case** `- (make-circle Number)` | a **`cond` clause** `[(circle? s) ...]` |
| the case's **type predicate** `circle?` | the clause's **question** |
| the case's **fields** `radius` | the clause's body ingredients: `(circle-radius s)` |
| the type's **name** `Shape` | the parameter name (e.g. `s`) |

So: **one clause per case, predicate as question, selectors in the body.** That
rule converts this data definition…

```racket
;; A Shape is one of:
;; - (make-circle Number)      -- a circle; field is the radius
;; - (make-square Number)      -- a square; field is the side length
```

…into this skeleton *before you've thought about a single computation* — here
is the exact comment block from `02-mixed-data.rkt`:

```racket
;; One case in the data definition = one cond clause.
;; The case's type predicate is the clause's question.
;; The case's fields (via selectors) are available in the body.
;;
;;   ;; A Shape is one of:
;;   ;; - (make-circle Number)
;;   ;; - (make-square Number)
;;
;;   (define (shape-fn s)
;;     (cond
;;       [(circle? s) ... (circle-radius s) ...]
;;       [(square? s) ... (square-side s) ...]))
```

Every part of the skeleton's *shape* came from the comment. The only thing left
is the thinking: what goes in the dots. That's the entire design recipe for
mixed data, in one paragraph:

> **Write the data definition. Copy it into a `cond` skeleton — one clause per
> case, predicate as question, selectors listed in the body. Fill in the dots.**

Writing that skeleton as a comment first is a habit worth keeping — it's also
exactly what your grader wants to see when they read your code.

## 3. Worked Example 1: area of a shape

**Problem.** `shape-area : Shape -> Number`, where a circle's area is
`π r²` and a square's is `side²`.

**Recipe steps.**
1. *Data definition:* the `one of` comment above.
2. *Template:* the skeleton above — two clauses, `circle?`/`square?` questions.
3. *Body (circle clause):* needs `radius` → `(circle-radius s)`; area is
   `(* pi (sqr (circle-radius s)))`.
4. *Body (square clause):* needs `side` → `(square-side s)`; area is
   `(sqr (square-side s))`.

**Code** (from `02-mixed-data.rkt`):

```racket
(define (shape-area s)
  (cond
    [(circle? s) (* pi (sqr (circle-radius s)))]
    [(square? s) (sqr (square-side s))]))

(shape-area (make-circle 2))
(shape-area (make-square 5))
```

**Substitution trace** for `(shape-area (make-circle 2))`:

| Step | Expression |
|---|---|
| 1 | `(shape-area (make-circle 2))` |
| 2 | `(cond [(circle? (make-circle 2)) (* pi (sqr (circle-radius (make-circle 2))))] [(square? (make-circle 2)) ...])` |
| 3 | `(cond [#true (* pi (sqr 2))] [#false ...])` |
| 4 | `(* pi (sqr 2))` |
| 5 | `#i12.566370614359172` |

The cond asks `circle?` first; it's `#true`, so it takes that branch and the
`square?` clause is never reached. Then `(sqr 2)` → `4`, `(* pi 4)` →
`#i12.566370614359172`.

**Output:** `#i12.566370614359172` then `25`.

## 4. Worked Example 2: describing a shape in words

**Problem.** `shape-description : Shape -> String` producing e.g.
`"a circle of radius 2"` or `"a square of side 5"`.

**Recipe steps.** Same template — new bodies. Each clause's answer must be a
string; `number->string` converts the field before `string-append` mixes it in.

**Code** (from `02-mixed-data.rkt`):

```racket
(define (shape-description s)
  (cond
    [(circle? s) (string-append "a circle of radius "
                                (number->string (circle-radius s)))]
    [(square? s) (string-append "a square of side "
                                (number->string (square-side s)))]))
(shape-description (make-circle 2))
(shape-description (make-square 5))
```

**Output:** `"a circle of radius 2"` then `"a square of side 5"`.

Note the *discipline*: in the circle clause you only ever use `circle-radius`;
in the square clause, only `square-side`. Using the wrong case's selector in a
clause is a logic error waiting to happen — the template keeps you honest.

## 5. A Three-Case Union: circle, rect, triangle

Same drill, one more clause:

```racket
(define-struct rect (width height))
(define-struct triangle (base height))
;; A Shape3 is one of:
;; - (make-circle Number)          -- radius
;; - (make-rect Number Number)     -- width, height
;; - (make-triangle Number Number) -- base, height

(define (area3 s)
  (cond
    [(circle? s) (* pi (sqr (circle-radius s)))]
    [(rect? s) (* (rect-width s) (rect-height s))]
    [(triangle? s) (/ (* (triangle-base s) (triangle-height s)) 2)]))

(area3 (make-circle 2))
(area3 (make-rect 2 5))
(area3 (make-triangle 3 4))
```

**Output:** `#i12.566370614359172` then `10` then `6`.

### Worked Example 3: perimeter, with a design decision

**Problem.** `perimeter3 : Shape3 -> Number`. Circle: `2πr`. Rect:
`2(w+h)`. Triangle: here's where it gets interesting.

**Recipe steps.** The template is identical. The triangle clause makes you
*notice an assumption*: with only base and height, the perimeter is not
determined in general. A documented decision fixes it: **assume the triangle is
right-angled, with base and height as the two legs**, so the third side is
`(sqrt (+ (sqr base) (sqr height)))`. In real code, that assumption lives in a
comment next to the function — a grader can then see you *knew* it was an
assumption.

**Code** (from `02-mixed-data.rkt`):

```racket
;; One union, two functions: same template, different bodies.
;; perimeter3 assumes the triangle is right-angled with base and
;; height as its two legs, so the third side is sqrt(base^2+height^2).
(define (perimeter3 s)
  (cond
    [(circle? s) (* 2 pi (circle-radius s))]
    [(rect? s) (* 2 (+ (rect-width s) (rect-height s)))]
    [(triangle? s) (+ (triangle-base s) (triangle-height s)
                      (sqrt (+ (sqr (triangle-base s)) (sqr (triangle-height s)))))]))
(perimeter3 (make-circle 2))
(perimeter3 (make-rect 2 5))
(perimeter3 (make-triangle 3 4))
```

**Output:** `#i12.566370614359172` then `14` then `12` (3 + 4 + 5).

Two functions, one union — `area3` and `perimeter3` have the *same template*
and different bodies. That's the point: the template comes from the data
definition; the bodies come from the problem.

## 6. Built-In Type Predicates: `number?` `string?` `boolean?` `symbol?`

Structs aren't the only kinds of values. Mixed data can mix structs with plain
values, and plain values with each other. For that you need predicates for the
*primitive* types, and BSL ships exactly four:

```racket
(number? 42)
(number? "42")
(string? "hello")
(string? 42)
(boolean? #true)
(boolean? 0)
(symbol? 'red)
(symbol? "red")
```

**Output:** `#true`, `#false`, `#true`, `#false`, `#true`, `#false`, `#true`, `#false` — exactly mirroring the eight expressions above.

| predicate | `#true` for | `#false` for |
|---|---|---|
| `number?` | `42`, `3.14`, `1/2`, `-7` | `"42"`, `'red`, `#true` |
| `string?` | `"hi"`, `""` | `'hi`, `42` |
| `boolean?` | `#true`, `#false` | `0`, `"true"`, `'true` |
| `symbol?` | `'red`, `'green` | `"red"`, `42`, `#false` |

They behave *exactly* like struct predicates — they answer "is this value of
this type?" and never error. In a mixed-data `cond`, they play the same role
`circle?` does: the question for a clause.

## 7. Struct-or-Primitive: `MaybeNumber`

The single most common mixed type in real code is "a number, or `#false`" —
"a value, or nothing":

```racket
;; A MaybeNumber is one of:
;; - Number
;; - #false
;; interp. a number, or #false meaning "no number here"

(define (double-if-present mn)
  (cond
    [(number? mn) (* 2 mn)]
    [else mn]))
(double-if-present 5)
(double-if-present #false)
```

**Substitution trace** for `(double-if-present #false)`:

| Step | Expression |
|---|---|
| 1 | `(double-if-present #false)` |
| 2 | `(cond [(number? #false) (* 2 #false)] [else #false])` |
| 3 | `(cond [#false (* 2 #false)] [else #false])` |
| 4 | `#false` |

**Output:** `10` then `#false`.

Notes on this little function:

- The `#false` case has **no predicate of its own** — `else` catches it.
  That's idiomatic: after `number?` fails, whatever is left (per the data
  definition) must be `#false`. `else` here means "the remaining case(s)".
- `(double-if-present #false)` returns `#false` unchanged. A function that
  takes "maybe a number" often returns "maybe a number" — the `#false`
  *passes through* untouched. That pass-through is a hugely useful pattern:
  it means you can chain maybe-functions without checking anything between
  calls.

A second function on the same type, converting to a human-readable string:

```racket
(define (describe-maybe-number mn)
  (cond
    [(number? mn) (string-append "found: " (number->string mn))]
    [else "not found"]))
(describe-maybe-number 7)
(describe-maybe-number #false)
```

**Output:** `"found: 7"` then `"not found"`.

## 8. Worked Example 4: `SearchResult`

Same skeleton, new meaning — this is the "found vs not found" pattern that
every search function in every language eventually returns:

```racket
;; A SearchResult is one of:
;; - Number     -- index where the value was found
;; - #false     -- value not found
(define (describe-search sr)
  (cond
    [(number? sr) (string-append "found at index " (number->string sr))]
    [else "not found"]))
(describe-search 3)
(describe-search #false)
```

**Output:** `"found at index 3"` then `"not found"`.

## 9. Worked Example 5: a Union of Symbols — `TrafficSignal`

Data definitions can list *values* as cases, not just structs. Symbols are
perfect for small fixed sets of named choices:

```racket
;; A TrafficSignal is one of:
;; - 'red
;; - 'yellow
;; - 'green

(define (safe-to-go? signal)
  (cond
    [(symbol=? signal 'red) #false]
    [(symbol=? signal 'yellow) #false]
    [(symbol=? signal 'green) #true]))
(safe-to-go? 'red)
(safe-to-go? 'yellow)
(safe-to-go? 'green)
```

**Substitution trace** for `(safe-to-go? 'green)`:

| Step | Expression |
|---|---|
| 1 | `(safe-to-go? 'green)` |
| 2 | `(cond [(symbol=? 'green 'red) #false] [(symbol=? 'green 'yellow) #false] [(symbol=? 'green 'green) #true])` |
| 3 | `(cond [#false #false] [#false #false] [#true #true])` |
| 4 | `#true` |

**Output:** `#false`, `#false`, `#true`.

The question for a symbol case is `(symbol=? signal 'red)` — the symbol
comparison — and each case is one clause. `next-signal` in the file shows the
same shape with a *cycle* (red → green → yellow → red):

```racket
(define (next-signal signal)
  (cond
    [(symbol=? signal 'red) 'green]
    [(symbol=? signal 'green) 'yellow]
    [(symbol=? signal 'yellow) 'red]))
(next-signal 'red)
(next-signal 'green)
```

**Output:** `'green` then `'yellow`.

## 10. Worked Example 6: Zero-Field Structs — `Grade`

A struct with **no fields** is legal and useful: it's a value that carries no
data, only its own existence. The `make-excused` case of a grade is exactly
that — "this student was excused" needs no payload:

```racket
(define-struct excused ())
;; A Grade is one of:
;; - Number            -- a score out of 100
;; - (make-excused)    -- student was excused

(define (grade->points g)
  (cond
    [(number? g) g]
    [(excused? g) 100]))
(grade->points 88)
(grade->points (make-excused))
```

**Output:** `88` then `100`.

The `excused?` predicate is the clause question, just like any struct predicate.
And since a zero-field struct has no selectors, the clause body has nothing to
extract — it just returns the answer for that case.

`grade->letter` in the file layers a *nested* `cond` inside the number case —
the outer cond dispatches on the union, the inner cond grades the number:

```racket
(define (grade->letter g)
  (cond
    [(number? g) (cond
                   [(>= g 90) 'A]
                   [(>= g 80) 'B]
                   [(>= g 70) 'C]
                   [(>= g 60) 'D]
                   [else 'F])]
    [(excused? g) 'EX]))
(grade->letter 88)
(grade->letter 59)
(grade->letter (make-excused))
```

**Output:** `'B`, `'F`, `'EX`.

## 11. Worked Example 7: Symbol + Structs — `Tender`

Now all the pieces at once: a union whose cases are a symbol, a struct, and
another struct:

```racket
(define-struct card (issuer))
(define-struct check (amount))
;; A Tender is one of:
;; - 'cash
;; - (make-card String)     -- credit card; field is the issuer
;; - (make-check Number)    -- bank check; field is the amount in dollars
;;
;; The cash case is asked with (symbol? t), NOT (symbol=? t 'cash):
;; cond questions run in order, and symbol=? would ERROR on a card or
;; check, because it demands two symbols. Order matters!

(define (tender-summary t)
  (cond
    [(symbol? t) "cash"]
    [(card? t) (string-append "card (" (card-issuer t) ")")]
    [(check? t) (string-append "check for $" (number->string (check-amount t)))]))
(tender-summary 'cash)
(tender-summary (make-card "Visa"))
(tender-summary (make-check 50))
```

**Output:** `"cash"`, `"card (Visa)"`, `"check for $50"`.

Read the comment above the function twice — it records a **real bug we hit
while writing this file**. The first version asked `(symbol=? t 'cash)` first.
That works for `'cash`… and then `(tender-summary (make-card "Visa"))` crashed,
because `symbol=?` demands *two symbols* and got a struct. `cond` asks
questions in order, and every question must be safe for every value that can
reach it. The fix — ask `(symbol? t)` (safe for anything) first — is the
pattern to copy. This ordering hazard is exactly why the template says "one
clause per case": each case's question must handle *every earlier case's
values*, so put the broadest, safest questions first.

The file's `tender-value` shows a numeric function over the same union
(`'cash` → 20, card → 100, check → its amount):

```racket
(define (tender-value t)
  (cond
    [(symbol? t) 20]
    [(card? t) 100]
    [(check? t) (check-amount t)]))
(tender-value 'cash)
(tender-value (make-card "Visa"))
(tender-value (make-check 50))
```

**Output:** `20`, `100`, `50`.

## 12. Worked Example 8: Unions of Structs with Different Fields — `Employee`

The most general flavor of union: each case is a struct, and the structs don't
share fields. A manager has `department` and `team-size`; a worker has
`hourly-rate`. A single function still handles both — it just uses *different
selectors in different clauses*:

```racket
(define-struct manager (name department team-size))
(define-struct worker (name hourly-rate))
;; An Employee is one of:
;; - (make-manager String String Natural)
;;     name, department, size of the team they manage
;; - (make-worker String Number)
;;     name, hourly pay in dollars

(define (employee->string e)
  (cond
    [(manager? e) (string-append (manager-name e) " manages "
                                 (manager-department e) " (team of "
                                 (number->string (manager-team-size e)) ")")]
    [(worker? e) (string-append (worker-name e) " earns $"
                                (number->string (worker-hourly-rate e)) " per hour")]))
(employee->string (make-manager "Ava" "Engineering" 4))
(employee->string (make-worker "Ben" 22))
```

**Output:** `"Ava manages Engineering (team of 4)"` then
`"Ben earns $22 per hour"`.

Two habits visible here: the data definition **annotates each case with what
the fields mean**, and each clause **only touches its own case's selectors**.
A numeric function over the same union:

```racket
(define (weekly-pay e)
  (cond
    [(manager? e) 2000]
    [(worker? e) (* 40 (worker-hourly-rate e))]))
(weekly-pay (make-manager "Ava" "Engineering" 4))
(weekly-pay (make-worker "Ben" 22))
```

**Output:** `2000` then `880`.

## 13. Worked Example 9: Full Derivation, End to End

Watch the whole pipeline once, from comment to finished function. The data
definition (two struct cases plus a primitive case):

```racket
(define-struct temperature (celsius location))
(define-struct wind (speed direction))
;; A SensorReading is one of:
;; - (make-temperature Number String)  -- degrees C, location
;; - (make-wind Number String)         -- km/h, compass direction
;; - #false                            -- sensor offline
;;
;; Skeleton -- always write this first:
;;   (define (sensor->string r)
;;     (cond
;;       [(temperature? r) ... (temperature-celsius r) (temperature-location r) ...]
;;       [(wind? r) ... (wind-speed r) (wind-direction r) ...]
;;       [else ...]))          ; the #false case
```

Step by step: three cases → three clauses. Questions: `temperature?`, `wind?`,
and `else` for `#false` (it has no predicate — the remaining case). Bodies:
each clause builds a string from *its own* selectors. The skeleton in the
comment was written before any thought about content; the function is the
skeleton with the dots filled:

```racket
(define (sensor->string r)
  (cond
    [(temperature? r) (string-append (number->string (temperature-celsius r))
                                     " C at " (temperature-location r))]
    [(wind? r) (string-append (number->string (wind-speed r))
                              " km/h from the " (wind-direction r))]
    [else "sensor offline"]))
(sensor->string (make-temperature 22 "Kitchener"))
(sensor->string (make-wind 30 "north"))
(sensor->string #false)
```

**Output:** `"22 C at Kitchener"`, `"30 km/h from the north"`, `"sensor offline"`.

That's the entire lesson in miniature: **data definition → skeleton → bodies.**
If you can do that, you can write a function for *any* "one of" type, no matter
how many cases or how different their fields.

## Gotchas — Read Before You Code

1. **One clause per case, in the same order as the data definition.** If the
   comment lists circle then square, the cond lists circle then square. A
   missing clause is a silent bug — the function just never handles that case.
2. **Clause order can cause *errors*, not just wrong answers.** `symbol=?`
   (and `string=?`, `=`) demand specific types. If a value of a later case can
   reach an earlier clause's question, that question must be *safe* for it:
   `(symbol? t)` is safe, `(symbol=? t 'cash)` is not. Struct predicates and
   `number?`/`string?`/`boolean?`/`symbol?` are always safe — use them as the
   questions.
3. **Each clause uses only its own case's selectors.** In the circle clause,
   `(square-side s)` is a bug, full stop. If you ever want a square field in
   the circle clause, you've mis-designed the data.
4. **`else` means "the remaining case(s)"** — use it only for the last case,
   and only when the data definition guarantees nothing else can arrive. It
   *is* the right question for `#false` and for a lone symbol case.
5. **The predicate order in the data definition matters for reading, not
   computing.** The cond follows the comment's order, so write the comment in
   the order you want questions asked (broad/safe questions first).
6. **Struct predicates never error; `symbol=?`/`string=?`/`=` do.** This
   asymmetry trips everyone once. `(circle? 5)` → `#false`; `(symbol=? 5 'x)`
   → error. Remember the tender bug above.
7. **Don't write `(number? x)` as `(number? (x))`** or vice versa — and don't
   confuse `number?` (predicate) with `number->string` (converter). Same word,
   different jobs.
8. **A zero-field struct is still a struct.** `(define-struct excused ())`
   generates `make-excused` and `excused?` — just no selectors. It's the
   type-safe replacement for "some magic string" when a case carries no data.
9. **Symbols are not strings.** `'red` and `"red"` are different types
   (`symbol?` vs `string?`), different comparisons (`symbol=?` vs `string=?`),
   and a `cond` on symbols can't use `string=?`. Pick one and be consistent.
10. **The template works even when you can't think of the body.** If you're
    stuck on a mixed-data function, write the skeleton first, list every
    selector per clause, and the *data available* will usually show you the
    *computation*.

## Why This Matters

"One of" types are the backbone of data modeling. Every language has them —
C unions, Java sealed classes, Python `Union`, TypeScript discriminated unions,
Rust enums — and the idea is always the same: *enumerate the shapes a value
can take, then handle each shape separately.* The HtDP discipline of deriving
the `cond` from the data definition means you literally cannot forget a case:
the template shows you exactly how many clauses you need. When professional
programmers "miss a case" in a `switch`, they've skipped the step you're about
to automate.

Also, `MaybeNumber`-style types (value or `#false`) are the ancestor of
`Option`/`Maybe` types in modern languages — the single most common way
production code expresses "this might not exist." You're learning the pattern
at its most naked, which is the best time to learn it.

## Fun Hook

The `MaybeNumber` pattern (Section 7) answers a question every programmer has
faced: what should a function return when there's nothing to return? C says
"here's a garbage value, good luck" — the infamous *null pointer*, which
invented an entire category of crashes. Racket's answer is *a type*: "Number
or #false" — and the `cond` forces you to handle both branches. Decades of
`null` bugs, and the fix is one comment and one `else` clause. You just learned
the pattern that the most-used programming language in the world is still
catching up to.

## Summary

| Idea | Takeaway |
|---|---|
| "one of" data definition | `;; A Shape is one of:` + one bullet per case, with field types and `--` meaning |
| template rule | one `cond` clause per case; predicate as question; case's selectors in the body |
| struct union | `[(circle? s) ...]` `[(square? s) ...]` — different fields per clause |
| struct-or-primitive | `[(number? mn) ...] [else ...]` — `else` covers `#false` |
| symbol union | `[(symbol=? signal 'green) ...]` — one clause per symbol value |
| built-in predicates | `number?` `string?` `boolean?` `symbol?` — safe questions, never error |
| clause order | questions must be safe for all values that can reach them; `symbol?` before `symbol=?` |
| zero-field struct | `(define-struct excused ())` — a payload-free case with `make-excused` and `excused?` |
| the assessed skill | data definition → skeleton → bodies; the comment *is* the plan |

**Next:** `assignments.md` — twelve problems from both lessons, in-class first,
homework after, one genuine challenge at the end. Then check your work against
`answers.md` and `solutions.rkt`.
