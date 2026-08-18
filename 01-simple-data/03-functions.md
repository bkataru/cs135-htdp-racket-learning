# 03 — Functions and the Design Recipe: How CS135 Actually Works

**File:** `03-functions.md` · **Code:** `03-functions.rkt` (verified: `racket 03-functions.rkt`, EXIT:0)

Up to now you've written *expressions*. This lesson is where you become a
programmer: you learn to **name** computations (`define`), to **compose**
small functions into bigger ones, and — most importantly — the **6-step
Design Recipe**, the methodology that CS135 grades you on. Not "the
methodology we like", the methodology *the course is built around*. Syntax is
incidental; the recipe is the curriculum. Get comfortable with it here, on
trivial functions, where the "waste" is cheap — the habit is what carries you
through lists, trees, and abstraction later.

---

## Learning goals

By the end of this lesson you will be able to:

1. Bind names to values and to functions with `define`.
2. Read `(define (double x) (* 2 x))` aloud as "to compute `(double x)`,
   compute `(* 2 x)`".
3. Explain why BSL rejects `(define (f) 42)` — and what to write instead.
4. Compose functions: a function whose body calls another function you
   defined.
5. Walk the **6-step design recipe** cold: data definition → signature →
   purpose → examples → template → body (then test).
6. Choose between `check-expect` (exact) and `check-within` (tolerance).

---

## 1. Why name anything?

Consider the two expressions you wrote in lesson 01:

```racket
;; Two expressions that compute the right answer but can't be reused:
;;   (* 3.14159 2 2)
;;   (sqrt (+ (sqr 3) (sqr 4)))
;; Fine as one-off arithmetic; useless as a program. define fixes this.
```

They compute the right answers — but they're *dead on arrival* as programs.
You can't reuse them without copying; if the value of π changes in your head
you must rewrite every occurrence; and nothing tells a reader what these
numbers *mean*. `define` fixes all three problems at once:

```racket
(define pi-ish 3.14159)     ; bind the name pi-ish to the value 3.14159
(define gravity 9.8)        ; m/s^2 — a constant worth naming
```

A **definition** (a `define`) makes a permanent *binding*: from this line on,
the name **is** that value. Use it anywhere a value is expected:

```racket
pi-ish                      ; => 3.14159    using a defined name
(* pi-ish 2)                ; => 6.28318    names plug into expressions
(* 2 pi-ish gravity)        ; => 61.575164  multiple names at once
```

And the evaluation rule is the one you already know — **substitution**:

```racket
;; Substitution: the name is REPLACED by its value.
;;   (* pi-ish 2)
;; = (* 3.14159 2)
;; = 6.28318
```

Nothing new to learn. A name is a shorthand for its value, full stop.

---

## 2. Naming a *computation*: functions

A value definition names a *thing*. A **function definition** names a
*computation that takes inputs*:

```racket
(define (double x) (* 2 x))
```

Read it as a sentence:

> "To compute `(double x)`, compute `(* 2 x)`."

The pieces: `double` is the function's name; `x` is the **parameter** — a
placeholder for whatever input arrives; `(* 2 x)` is the **body** — the
computation, using the placeholder.

- `double` — the function's name.
- `x` — the parameter: a *placeholder* for whatever input arrives.
- `(* 2 x)` — the body: the computation, using the placeholder.

Calling the function substitutes the argument for the parameter, exactly like
lesson 01's arithmetic traces:

```racket
(double 5)                  ; => 10
(double 21)                 ; => 42
(double -3)                 ; => -6
```

```racket
;; Substitution trace — the parameter x is replaced by the argument:
;;   (double 21)
;; = (* 2 21)
;; = 42
```

The power should be obvious: one definition, infinitely many calls. `double`
doesn't "know" about 5 or 21 or -3 — it knows the *shape* of the computation,
and substitution fills in the specifics per call.

More examples of the same shape — different arities (number of parameters):

```racket
(define (add a b) (+ a b))
(add 3 4)                   ; => 7
```

```racket
(define (square x) (* x x))
(square 5)                  ; => 25
(square -4)                 ; => 16
```

```racket
(define (greet name) (string-append "Hello, " name))
(greet "Aaron")             ; => "Hello, Aaron"
```

Note that functions don't have to be numeric — `greet` takes a String and
produces a String. The substitution rule is identical.

---

## 3. Zero-argument functions — the BSL surprise

Your source material probably shows this:

```racket
;; (define (pi-approx) 3.14159)   ; works in full Racket...
```

**It does not work in BSL.** The Beginning Student language requires a
function definition to have at least one parameter. Try it and DrRacket (or
the CLI) reports:

> `define: expected at least one variable after the function name`

This is deliberate: in BSL, if something takes no inputs, it's not a function
— it's a **value**, and you define it as one:

```racket
(define pi-approx 3.14159)     ; a named value, not a function
(define greeting "welcome")
(define always-42 42)
```

```racket
pi-approx                   ; => 3.14159   use the name directly
greeting                    ; => "welcome"
always-42                   ; => 42
```

And here's the corollary that bites people:

```racket
;; IMPORTANT: a named value is NOT a function — no parentheses!
;;   (pi-approx)   ; ERROR: pi-approx is a number, not a procedure
```

Empty parentheses after a name say "call this function" — but `pi-approx` is
a *number*. The error "not a procedure" is BSL telling you: you defined a
value but you're calling it like a function. **The fix is to change the
definition, not the call.** This is a genuine BSL-vs-Racket difference worth
knowing cold, because full Racket *will* accept `(define (f) 42)`, and when
you graduate language levels later, the syntax suddenly works — but in BSL,
constants are values.

---

## 4. Functions with several parameters

Nothing new here — just more placeholders:

```racket
(define (avg3 a b c) (/ (+ a b c) 3))
(avg3 1 2 3)                ; => 2
```

```racket
(define (volume-of-box l w h) (* l w h))
(volume-of-box 2 3 4)       ; => 24
```

```racket
(define (full-name first last) (string-append first " " last))
(full-name "Aaron" "Turner") ; => "Aaron Turner"
```

```racket
(define (is-adult? age) (>= age 18))
(is-adult? 18)              ; => #true
(is-adult? 17)              ; => #false
```

Three habits to start now (they'll be graded later):

- **Parameter order matters.** `(avg3 1 2 3)` vs `(avg3 3 2 1)` — the
  *positions* are the contract, not the names.
- **Descriptive names.** `a b c` for a mean is fine; `x` for a width is not.
  The signature comment (Section 7) makes the meaning official.
- **Predicates end in `?`** — `is-adult?` is the predicate convention you met
  in lesson 02, and it applies to functions you write too.

---

## 5. Function composition — building with building blocks

The single most important engineering idea in the course, and it's three
words: **functions call functions.** A function's body can use *anything*
defined before it — including your own functions:

```racket
(define (cube x) (* x (square x)))       ; cube calls square
(cube 3)                                ; => 27
(cube 5)                                ; => 125
```

`cube` doesn't know or care how `square` works internally — it only needs
`square`'s *contract* (Number in, Number out). That's **abstraction**: you
reason about `cube` using `square`'s behavior, not its implementation.

Functions can also use *values* you defined:

```racket
(define (circle-area r) (* pi-ish (sqr r)))  ; uses the value pi-ish
(circle-area 1)                         ; => 3.14159
```

```racket
(define (fall-distance t) (* 0.5 gravity (sqr t)))  ; 3 pieces at once
(fall-distance 2)                       ; => 19.6
```

And composition chains can be arbitrarily deep. Here a three-level chain —
`triangle-semi-perimeter` calls `triangle-perimeter`, which uses `+`:

```racket
(define (triangle-perimeter a b c) (+ a b c))
(define (triangle-semi-perimeter a b c)
  (/ (triangle-perimeter a b c) 2))
```

```racket
(triangle-perimeter 3 4 5)      ; => 12
(triangle-semi-perimeter 3 4 5) ; => 6
```

```racket
;; Substitution trace through the chain:
;;   (triangle-semi-perimeter 3 4 5)
;; = (/ (triangle-perimeter 3 4 5) 2)
;; = (/ (+ 3 4 5) 2)
;; = (/ 12 2)
;; = 6
```

The substitution rule never changes — it just applies to *your* functions
now. Trace through the chain and watch `triangle-semi-perimeter`'s body
replace itself with `triangle-perimeter`'s body, which itself becomes
`(+ 3 4 5)`. One rule, applied recursively — the call chain flows
`semi-perimeter → perimeter → +`, three levels deep, all the way down to a
primitive. This is the entire mental model.

---

## 6. THE 6-STEP DESIGN RECIPE — the course's core methodology

Here is the method CS135 uses for *every single function*, and the one you
will repeat hundreds of times. Learn the six steps in order, cold:

1. **Data Definition** — What data describes the problem? (inputs/outputs)
2. **Signature** — What types go in → what type comes out?
3. **Purpose** — One sentence: what does this produce?
4. **Examples** — `check-expect`s written BEFORE the body exists
5. **Template** — Skeletal shape derived from the data definition
6. **Body + Tests** — Fill in the template; run the tests

The steps are deliberately ordered: you decide *what* before *how*. Steps 1–5
cost nothing to redo; step 6 costs hours if you guessed wrong. That's why the
recipe exists.

### Why examples *before* the body? (Step 4)

This looks backwards, and it is — on purpose. `check-expect`s written before
implementation are not "tests you write afterward to be thorough". They are
part of *specifying* the function. They force you to answer, before writing
any logic: "what should this produce, concretely?" If you can't write
examples, you don't understand the problem yet — and that's exactly when
you want to find out, not after 40 lines of code.

### Full walkthrough 1 — `rect-perimeter`

**Problem:** Given a rectangle's width and height, produce its perimeter.

```racket
;; STEP 1 — Data Definition:
;;   A Number is a Racket number (exact or inexact).
;;   Inputs: width and height of a rectangle, both Numbers.
;;   Output: a Number (the perimeter).
;;   Example values: 2, 5 (a 2-by-5 rectangle).

;; STEP 2 — Signature:
;;   rect-perimeter : Number Number -> Number

;; STEP 3 — Purpose:
;;   produces the perimeter of a rectangle: 2 * (width + height)

;; STEP 4 — Examples (written FIRST, before the body):
;;   (rect-perimeter 2 5) => 14
;;   (rect-perimeter 1 1) => 4
;;   (rect-perimeter 0 3) => 6

;; STEP 5 — Template (simple data: nothing to take apart, just combine):
;;   (define (rect-perimeter w h) ...)

;; STEP 6 — Body + tests:
(define (rect-perimeter w h) (* 2 (+ w h)))
(check-expect (rect-perimeter 2 5) 14)
(check-expect (rect-perimeter 1 1) 4)
(check-expect (rect-perimeter 0 3) 6)
```

Note what steps 1–5 are *not*: they're not code, they're **thinking, written
down**. In the first weeks of CS135 you'll be expected to produce all six
steps on paper — yes, on assignments, the comments count. On simple data the
template step feels silly (there's nothing to take apart), but writing it
builds the muscle that matters later, when the data *is* structured and the
template *isn't* obvious.

### Full walkthrough 2 — `fahrenheit->celsius`

**Problem:** Given degrees Fahrenheit, produce degrees Celsius
(`C = (F − 32) × 5/9`).

```racket
;; STEP 1 — Data Definition: input is a Number (degrees F).
;;   Output is a Number (degrees C).
;; STEP 2 — Signature: fahrenheit->celsius : Number -> Number
;; STEP 3 — Purpose: produces degrees Celsius from degrees Fahrenheit
;; STEP 4 — Examples: (fahrenheit->celsius 32) => 0
;;                    (fahrenheit->celsius 212) => 100
;; STEP 5 — Template: (define (fahrenheit->celsius f) ...)
;; STEP 6 — Body + tests (inexact arithmetic => check-within):
(define (fahrenheit->celsius f)
  (* (- f 32) 5/9))
(check-expect (fahrenheit->celsius 32) 0)
(check-expect (fahrenheit->celsius 212) 100)
(check-within (fahrenheit->celsius 98.6) 37 0.001)
```

```racket
;; Substitution trace:
;;   (fahrenheit->celsius 212)
;; = (* (- 212 32) 5/9)
;; = (* 180 5/9)
;; = 100
```

Notice the design choice hiding in plain sight: `5/9` is written as the exact
fraction, so `(fahrenheit->celsius 212)` computes `(* 180 5/9) = 100`
**exactly**. Body temperature is exact too: BSL reads `98.6` as the rational
`493/5`, so the formula actually lands on exactly `37`. The test still uses
`check-within` — the safe habit for any computation that might touch a
genuinely inexact value (like `(sqrt 2)`), and the form you'll rely on once
you leave BSL. Rule of thumb: exact inputs + exact formula → `check-expect`;
anything that might involve inexactness → `check-within`.

### Full walkthrough 3 — `kinetic-energy`

**Problem:** Given mass (kg) and velocity (m/s), produce kinetic energy
`½mv²`.

```racket
;; STEP 1 — Data: mass (kg) and velocity (m/s), both Numbers.
;; STEP 2 — Signature: kinetic-energy : Number Number -> Number
;; STEP 3 — Purpose: produces (1/2) * mass * velocity^2
;; STEP 4 — Examples: (kinetic-energy 2 3) => 9
;; STEP 5 — Template: (define (kinetic-energy m v) ...)
;; STEP 6 — Body + tests:
(define (kinetic-energy m v)
  (* 1/2 m (sqr v)))
(check-expect (kinetic-energy 2 3) 9)
(check-expect (kinetic-energy 1 0) 0)
(check-expect (kinetic-energy 4 1) 2)
```

`(kinetic-energy 2 3)` = `½ · 2 · 3²` = `9`. Again the exact-fraction trick:
`1/2` (not `0.5`) keeps everything exact.

---

## 7. `check-expect` vs `check-within` — choosing the right test

You've seen both used. The rule:

| Test | Means | Use when |
|---|---|---|
| `(check-expect expr expected)` | result is *exactly* expected | result is exact (integers, fractions) |
| `(check-within expr expected tol)` | result is within `tol` of expected | floating point is involved |

Worked example — Celsius again, both directions:

```racket
(define (celsius->fahrenheit c) (+ 32 (* c 9/5)))
(check-expect (celsius->fahrenheit 0) 32)
(check-expect (celsius->fahrenheit 100) 212)
(check-within (celsius->fahrenheit 37) 98.6 0.5)
```

`(celsius->fahrenheit 37)` = `32 + 66.6` = `98.6` — and in BSL this computes
*exactly*, since `37` and `66.6` are both exact rationals. So why use the
`0.5` tolerance at all? Because `check-within` is the honest test for the
inexact world: operations like `(sqrt 2)` are genuinely floating-point, and
once an inexact value enters a computation, its result is inexact too
(lesson 01). The tolerance says "within half a degree is close enough" and
keeps your tests from breaking on last-digit rounding:

```racket
;; Why not check-expect on floats? Try to predict the problem:
;;   (check-expect (sqrt 2) 1.4142135623730951)
;; Floating point can differ in the last digits — check-within is honest
;; about "close enough".
```

---

## 8. Gotchas

1. **`(define (f) 42)` is a syntax error in BSL.** Functions need ≥ 1
   parameter. Zero-input things are **values**: `(define f 42)`.
2. **`(pi-approx)` when `pi-approx` is a value → "not a procedure".** Empty
   parens call a function; if you get this error, your name is a value, not
   a function. Fix the *definition*.
3. **Redefinition is an error.** `(define (rect-perimeter w h) ...)` twice in
   one file fails: "this name was defined previously". Don't re-`define` —
   rename or delete the first.
4. **Parameter order is a contract.** `(volume-of-box 2 3 4)` is 24, but
   `(volume-of-box 3 4 2)` is also 24 — lucky. `(full-name "Turner" "Aaron")`
   is *not* lucky. The signature pins the order; respect it at call sites.
5. **Names substitute at *use*, not at definition.** `(define x 5)` then
   `(define y (+ x 1))` — `y` is 6 forever, even if you later `define x 100`
   (which, see gotcha 3, you can't easily do anyway — BSL's single-binding
   rule makes this a non-issue, which is a *feature*).
6. **Skip steps 4–5 and you'll pay later.** On simple data the recipe looks
   like bureaucracy. It isn't — it's the difference between "I wrote a
   function that seems right" and "I specified, derived, and verified a
   function". The examples step, in particular, is where half of all
   misunderstandings die.
7. **`check-expect` on floats.** `(check-expect (sqrt 2) 1.4142135623730951)`
   can fail for reasons invisible to you. Inexact result → `check-within`.
   Always.

---

## Why this matters

This is the lesson where you stop being a person typing expressions and start
being a programmer. Three skills here compound for the rest of the course:
**naming** (definitions are how you make ideas reusable), **composition**
(every serious program is a tower of small functions, each doing one thing),
and the **design recipe** (the method that turns an informal problem into a
correct, tested function — and the thing CS135 literally grades). Everything
after this — structs, lists, trees, abstraction — is the same recipe applied
to progressively richer data. If you own the recipe here, the rest of the
course is *learning new data shapes*, not new methodology.

## Fun hook

The "functions call functions" tower you just built — `semi-perimeter` →
`perimeter` → `+` — is the same shape as the layers of a real operating
system: your app calls a library calls a kernel call calls a hardware
instruction. Programming at every scale is "build a small correct thing, then
build bigger things out of it". Also: `(cube 3)` using `square` might feel
like over-engineering — but it's exactly how Racket itself is built, and
later you'll write functions that *produce functions* (yes, really), at which
point composition stops being a trick and becomes the whole game.

---

## Practice pointers

- Re-run `03-functions.rkt` and verify every printed value against its
  `; expect` comment.
- **Drill the recipe:** take `half : Number -> Number` and produce all six
  steps *in writing* before typing anything. Time yourself — it should take
  under a minute once the habit is in.
- Deliberately type `(define (f) 42)` in DrRacket and read the error. Then
  type `(pi-approx)` (a value with parens) and read *that* error. Making
  these mistakes now, on purpose, immunizes you later.
- Before the next lesson, rewrite `fahrenheit->celsius` from memory with the
  full recipe, then verify with `check-expect`s on 32 and 212.
