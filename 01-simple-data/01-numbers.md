# 01. Numbers: The First Data Type

**File:** `01-numbers.md` · **Code:** `01-numbers.rkt` (verified: `racket 01-numbers.rkt`, EXIT:0)

Before you can write a single program that means anything, you need to know what a
*number* is in Racket, and that turns out to be richer than in most languages.
Racket has **exact** numbers (fractions that never lose precision), **inexact**
numbers (floating point), and a whole family of operators for dividing, squaring,
and comparing them. This lesson teaches the number toolbox *and* the single most
important mental tool in the entire course: **evaluation by substitution**.

---

## Learning goals

By the end of this lesson you will be able to:

1. Read and write Racket's prefix notation `(operator operand ...)` fluently.
2. Distinguish exact numbers (`3`, `1/2`, `3.0`) from inexact numbers (`(sqrt 2)`, `#i3.0`) and predict
   what happens when you mix them.
3. Evaluate any nested arithmetic expression by hand using substitution, one
   step at a time.
4. Use the full arithmetic toolbox: `+ - * / sqr sqrt expt abs min max`.
5. Explain exactly what `quotient`, `remainder`, and `modulo` do, including on
   negative inputs, where most people get it wrong.
6. Package a computation into a first function with `define` (full recipe comes
   in lesson 03).

---

## 1. The one syntax rule that explains everything

Racket has exactly one syntax rule. Not "mostly one". One.

> **Everything is `(thing thing thing ...)`**: the first thing inside the
> parentheses is *what to do*, everything after it is an *input*.

```racket
(+ 1 2)              ; => 3        (+ is the operator, 1 and 2 are inputs)
(* 3 4)              ; => 12
(sqrt 16)            ; => 4
(sqrt 2)             ; => 1.4142135623730951   (inexact, see Section 2)
```

There is **no** `2 + 3` in Racket. Ever. For any operator, function, or keyword
in the entire language, the operator comes first. This is called **prefix
notation**, and it has a wonderful side effect: there is no operator precedence
to memorize. `2 + 3 * 4` is famously ambiguous in other languages (is it 14 or
20?); in Racket you write the grouping explicitly:

```racket
(+ 2 (* 3 4))        ; => 14
```

...and the parentheses *are* the grammar. An entire class of bugs disappears.

Most arithmetic operators accept **any number of inputs**:

```racket
(+ 1 2 3 4 5)        ; => 15
(* 2 2 2)            ; => 8
(- 10 3)             ; => 7
(- 10)               ; => -10      (one argument to - = negate)
(/ 10 2)             ; => 5
(/ 1 3)              ; => 1/3      (exact fraction! not 0.333...)
```

Note that last one: `(/ 1 3)` produces **`1/3`**, not `0.3333333...`. That is
not a display quirk. That is the language refusing to throw away precision. We
talk about that now.

---

## 2. Exact vs. inexact numbers: Racket's superpower

Every number in Racket is one of two kinds:

| Kind | Examples | Stored as | Precision |
|---|---|---|---|
| **Exact** | `3`, `-7`, `1/2`, `3.14` | integer or exact rational | *Perfect*, forever |
| **Inexact** | `#i1.4142...`, `#i0.5` | floating point | Approximate (64-bit float) |

And here's the surprise that flips the usual story on its head:

> **In this BSL, decimal literals like `3.0` and `0.5` are read as *exact*
> rationals.** `3.0` is the exact value `3`; `0.5` is `1/2`; `3.14` is
> `157/50`. There is no floating point in sight until you explicitly ask for
> it.

`1/2` is not "one divided by two" as a computation you have to do; it is a
*first-class value*, a single number. And in BSL it prints as `0.5`, because
it *has* a terminating decimal expansion:

```racket
3                     ; exact integer
3.0                   ; BSL reads this as the exact value 3. No rounding!
1/2                   ; exact rational, prints as 0.5 (its decimal form)
-7
3.14159               ; exact too: the rational 157/50
```

Don't take my word for it; ask the language:

```racket
;; Proof that decimal literals are exact in this BSL:
(exact? 3.0)          ; => #true    not floating point!
(exact? 0.5)          ; => #true
(exact? 3.14)         ; => #true
(= 0.1 1/10)          ; => #true    same exact value
(+ 0.1 0.2)           ; => 0.3      EXACTLY 0.3, no float drift
```

`(+ 0.1 0.2)` is *exactly* `0.3`. In most languages this is the classic
floating-point gotcha (you get `0.30000000000000004`); in BSL it's exact.
That's the "repeating-decimal" behavior of the Beginning Student reader, a
deliberate teaching design: you get exact arithmetic by default, so you never
fight rounding errors while learning the fundamentals.

Exact arithmetic **stays exact forever**, and the only way to get a
floating-point value is to ask for it:

```racket
;; Exact arithmetic stays exact forever:
(+ 1/2 1/3)           ; => 5/6      exact stays exact
(* 1/2 1/2)           ; => 0.25    (printed as decimal; exact rational 1/4)
(exact->inexact 1/2)  ; => #i0.5    explicit conversion to float
;; (exact->inexact is how you ASK for floating point in BSL)
```

So where does genuine inexactness come from? Operations whose results can't
be exact, such as square roots of non-perfect-squares. And once an
inexact value enters a computation, it spreads:

```racket
;; Inexactness enters through operations that can't be exact
;; (irrational results), and once in, it spreads:
(sqrt 2)              ; => #i1.4142135623730951   genuinely inexact
(+ 1/2 (sqrt 2))      ; => #i1.9142135623730951   exact + inexact => inexact
```

The mixing rule is one line and worth memorizing:

> **Exact + Inexact → Inexact.** If any input to an arithmetic operation is
> genuinely inexact, the result is inexact.

(In the CLI, inexact values print with a `#i` prefix, e.g. `#i1.4142135623730951`;
that's the command line being explicit that the value is inexact. DrRacket's
interactions window omits the prefix.)

Why does this matter? Because exact arithmetic **stays exact forever**, and
inexact arithmetic silently accumulates rounding error. A fraction like `1/3`
cannot be represented exactly in floating point; try it in any other language
and you'll get `0.3333333333333333`. Racket just... keeps it as `1/3`. CS135
students routinely use this to their advantage: computations on money or
geometry stay exact until the very last step, when you explicitly convert with
`exact->inexact`.

---

## 3. Evaluation is substitution

This is the single most powerful teaching tool in the whole course, so we stop
and give it real estate. **Every expression in Racket reduces to a value by
substitution, exactly like algebra.**

Consider `(+ 2 (* 3 4))`. To evaluate it you can't add `2` to anything until you
know what `(* 3 4)` is. So you evaluate the inner expression first:

```racket
;;   (+ 2 (* 3 4))
;; = (+ 2 12)      ; evaluate the inner expression first
;; = 14
(+ 2 (* 3 4))        ; => 14
```

Nested parentheses = nested substitution steps. Each step replaces one
application with its result, working inside-out, until nothing is left but a
value:

```racket
;;   (* (+ 1 1) (+ 2 2))
;; = (* 2 4)
;; = 8
(* (+ 1 1) (+ 2 2))  ; => 8
```

When you write your own functions later, the *same rule* applies: a function
call is replaced by its body with the parameters swapped for the arguments:

```racket
;; Substitution trace for circle-area:
;;   (circle-area 2)
;; = (* 3.14159 2 2)     ; replace the body, plug in r = 2
;; = (* 3.14159 4)
;; = 12.56636
```

> **Why we drill this:** every recursive program you write in this course is
> just this substitution rule applied over and over. There is no separate
> "recursion model" to learn later. If you can substitute, you can debug
> anything. Get comfortable doing these traces by hand (on paper, in comments,
> wherever) for every new function.

---

## 4. The arithmetic toolbox

Here is the complete set of arithmetic operations for this unit. Type every one
of these into DrRacket and predict the answer *before* hitting Enter.

```racket
(sqr 5)              ; => 25       square
(sqrt 25)            ; => 5        square root (exact when possible)
(sqrt 24)            ; => 4.898979485566356   (inexact otherwise)
(expt 2 10)          ; => 1024     exponentiation: 2^10
(expt 3 4)           ; => 81
(abs -7)             ; => 7        absolute value
(min 3 1 4 1 5)      ; => 1        minimum of any number of args
(max 3 1 4 1 5)      ; => 5        maximum of any number of args
(min 4 -2 9 0)       ; => -2
```

| Operator | Reads as | Notes |
|---|---|---|
| `(sqr x)` | x squared | `(sqr x)` ≡ `(* x x)` |
| `(sqrt x)` | square root of x | exact if the root is exact |
| `(expt b e)` | b to the power e | works with any exponent |
| `(abs x)` | absolute value of x | strips the sign |
| `(min a b ...)` | minimum | any number of inputs |
| `(max a b ...)` | maximum | any number of inputs |

Two subtleties worth noting:

- `(sqrt 25)` returns the *exact* `5`, but `(sqrt 24)` returns an inexact
  approximation. Racket is exact when it can be, inexact when it must be.
- `min`/`max` take **any number** of arguments: `(min 3 1 4 1 5)` works, no
  need for a special "minimum of five" variant.

---

## 5. The division family: `quotient`, `remainder`, `modulo`

`/` gives you exact division, but programmers constantly need *integer*
division: "how many whole times does 5 fit into 17, and what's left over?"
That's what this trio is for. They are the workhorses of digit extraction,
clock arithmetic, hashing, and, later in this course, recursion on natural
numbers.

```racket
(quotient 17 5)      ; => 3        5 goes into 17 three times
(remainder 17 5)     ; => 2        ... with 2 left over
(modulo 17 5)        ; => 2        same as remainder when both positive
```

For **positive** inputs, `remainder` and `modulo` agree. For **negative**
inputs they deliberately disagree, and this is a classic exam gotcha:

```racket
(quotient -17 5)     ; => -3       -3*5 = -15, then -2 left over
(remainder -17 5)    ; => -2       result keeps the sign of n (-17)
(modulo -17 5)       ; => 3        result keeps the sign of d (5): -17 = -4*5 + 3
```

| Expression | Result | Rule |
|---|---|---|
| `(quotient -17 5)` | `-3` | rounds toward 0 |
| `(remainder -17 5)` | `-2` | keeps the sign of the **dividend** (n) |
| `(modulo -17 5)` | `3` | keeps the sign of the **divisor** (d) |

There is also an iron invariant that always holds; use it to sanity-check any
division work:

```racket
(= 17 (+ (* 5 (quotient 17 5)) (remainder 17 5)))   ; => #true
(= -17 (+ (* 5 (quotient -17 5)) (remainder -17 5))) ; => #true
```

That reads as: **n = d × quotient + remainder**. If you ever doubt what a
division result should be, check this equation.

### Digit extraction: the classic use

`quotient`/`remainder` by 10 peel a number apart digit by digit:

```racket
(quotient 123 100)   ; => 1        hundreds digit of 123
(remainder 123 100)  ; => 23       the rest
(quotient (remainder 123 100) 10)  ; => 2    tens digit
(remainder 123 10)   ; => 3        ones digit
```

This "divide by 10, take the remainder" pattern is how you'll later implement
functions like "sum the digits of a number", and it's the *exact same* pattern
you'll use on lists of digits in the lists unit.

---

## 6. Worked examples (full mini-recipe)

From here on, every function gets the **design recipe** treatment: data
definition → signature → purpose → examples → template → body. For simple
data the template step is nearly trivial (there's nothing to destructure), but
we write it anyway; the habit is what scales to complex data later.

### Example 1: `circle-area`

**Problem:** Given a circle's radius, produce its area.

```racket
;; Data: the input is a Number (the radius), the output is a Number (the area).
;; Signature:   circle-area : Number -> Number
;; Purpose:     produces the area of a circle with the given radius: pi * r^2
;; Examples:    (circle-area 1) => 3.14159,  (circle-area 2) => 12.56636
;; Template:    (define (circle-area r) ...)   ; simple data: nothing to take apart
(define (circle-area r)
  (* 3.14159 r r))
```

**Trace:**

```racket
;;   (circle-area 2)
;; = (* 3.14159 2 2)     ; replace the body, plug in r = 2
;; = (* 3.14159 4)
;; = 12.56636
```

**Output:** `(circle-area 2)` → `12.56636`

### Example 2: `hypotenuse`

**Problem:** Given the two legs of a right triangle, produce the hypotenuse.

```racket
;; Signature:   hypotenuse : Number Number -> Number
;; Purpose:     produces the length of the hypotenuse of a right triangle
;;              with legs a and b (Pythagoras: c^2 = a^2 + b^2)
;; Examples:    (hypotenuse 3 4) => 5,  (hypotenuse 5 12) => 13
;; Template:    two independent inputs, no structure: just combine them
(define (hypotenuse a b)
  (sqrt (+ (sqr a) (sqr b))))
```

**Trace:**

```racket
;;   (hypotenuse 3 4)
;; = (sqrt (+ (sqr 3) (sqr 4)))
;; = (sqrt (+ 9 16))
;; = (sqrt 25)
;; = 5
```

**Output:** `(hypotenuse 3 4)` → `5`

### Example 3: `average3`

**Problem:** Given three numbers, produce their mean.

```racket
;; Signature:   average3 : Number Number Number -> Number
;; Purpose:     produces the mean of three numbers
;; Examples:    (average3 1 2 3) => 2,  (average3 10 20 30) => 20
;; Trace:
;;   (average3 1 2 3)
;; = (/ (+ 1 2 3) 3)
;; = (/ 6 3)
;; = 2
(define (average3 a b c)
  (/ (+ a b c) 3))
```

**Output:** `(average3 1 2 3)` → `2`

### Example 4: `compound-interest`

**Problem:** Given principal, annual rate (as a decimal), and years, produce
the account balance after compound interest.

```racket
;; Signature:   compound-interest : Number Number Number -> Number
;; Purpose:     produces principal * (1 + rate)^years  (rate as a decimal)
;; Examples:    (compound-interest 1000 0.05 2) => 1102.5
(define (compound-interest p rate years)
  (* p (expt (+ 1 rate) years)))
```

**Output:** `(compound-interest 1000 0.05 2)` → `1102.5`. (With BSL's exact
rationals, `1.05` is `21/20` and the whole computation is exact; the
`check-within` is the safe habit, not a necessity here; see Section 7.)

### Example 5: `distance-1d`

**Problem:** Given two positions on a number line, produce the distance
between them.

```racket
;; Signature:   distance-1d : Number Number -> Number
;; Purpose:     produces the distance between two points on a number line
;; Examples:    (distance-1d 3 10) => 7,  (distance-1d 10 3) => 7
;;              (distance-1d -2 2) => 4
(define (distance-1d x y)
  (abs (- x y)))
```

**Output:** `(distance-1d 3 10)` → `7` and `(distance-1d 10 3)` → `7`. The
`abs` makes it symmetric; order of arguments doesn't matter. That's the
definition of a distance.

### Example 6: `discriminant`

**Problem:** Given the coefficients `a b c` of a quadratic `ax² + bx + c`,
produce `b² − 4ac` (the discriminant, which tells you how many real roots the
quadratic has: positive → two, zero → one, negative → none).

```racket
;; Signature:   discriminant : Number Number Number -> Number
;; Purpose:     produces b^2 - 4ac for the quadratic formula
;; Examples:    (discriminant 1 -5 6) => 1,  (discriminant 1 0 -4) => 16
(define (discriminant a b c)
  (- (sqr b) (* 4 a c)))
```

**Output:** `(discriminant 1 -5 6)` → `1`, `(discriminant 1 0 -4)` → `16`,
`(discriminant 2 4 2)` → `0`. (The last one is the "exactly one root" case;
note the `-4ac` term: use `(* 4 a c)`, not `(* 4 a) c`.)

---

## 7. How the tests work: `check-expect` and `check-within`

You saw these at the bottom of the code file. They are the second most
important habit in the course (after the design recipe itself):

```racket
(check-expect (hypotenuse 3 4) 5)
(check-within (circle-area 2) 12.56636 0.001)
```

- `check-expect` asks: "does this expression produce *exactly* this value?"
  Use it when the expected result is exact: integers, fractions, exact roots.
- `check-within` asks: "is this expression within `tolerance` of this value?"
  Use it whenever floating-point arithmetic is involved (such as `(sqrt 2)` or
  `pi`). Even on exact decimal formulas like `(circle-area 2)`, `check-within`
  with tolerance `0.001` is good habit, because real floating-point approximations
  differ in the last digits.

The rule of thumb: **inexact result → `check-within`, exact result →
`check-expect`.** Getting this wrong (using `check-expect` on floats) is a
common source of "my tests fail randomly" confusion in week one.

---

## Gotchas

1. **`(/ 1 3)` is not `0.333...`.** It's the exact fraction `1/3`. If you
   expected a decimal, you need `(exact->inexact (/ 1 3))`; writing
   `1.0/3` won't help, because in BSL `1.0` is itself exact.
2. **`2 + 3` doesn't parse.** Prefix notation is not optional. Every operator
   goes first. If DrRacket highlights something weird, check the order of your
   operands.
3. **`(- 10)` is `-10`, not an error.** With one argument, `-` negates.
4. **`remainder` vs `modulo` on negatives.** Memorize: remainder keeps the
   sign of `n`, modulo keeps the sign of `d`. They only agree when `n` and `d`
   have the same sign.
5. **Mixing exact and genuinely inexact silently degrades precision.**
   `(+ 1/2 (sqrt 2))` gives an inexact result. If you need exact answers,
   keep everything exact until the final step, and convert with
   `exact->inexact` only at the end.
6. **The invariant `n = d * quotient + remainder`:** if your digit math
   looks off, check it against this equation before debugging anything else.
7. **CLI prints inexact numbers with a `#i` prefix** (`#i1.4142135623730951`).
   That's normal; it's the CLI being explicit, not a bug.

---

## Why this matters

Every program (a calculator, a physics sim, a game engine, a database) is
ultimately arithmetic over numbers, and the two ideas in this lesson (exact vs
inexact, evaluation by substitution) are the foundation everything else sits
on. The substitution rule, in particular, is the *one* debugging tool you will
use every single session for the rest of this course: when a function returns
something unexpected, you trace by hand, substituting step by step, until the
wrong step announces itself. And exact rational arithmetic is a genuine Racket
superpower. Later, when other students' floating-point money calculations
drift by a cent, yours won't.

## Fun hook

`quotient`/`remainder` by 10 is literally how a digital clock counts time, how
credit-card numbers are checksummed, and how your computer's hash table finds
your data. And here's a party trick: Racket computes `2^1024` **exactly**;
try `(expt 2 1024)` in DrRacket. That's a 309-digit number, and the language
doesn't blink. In most languages that overflows instantly. Exact arithmetic
isn't a classroom nicety; it's a feature you'll keep discovering uses for.

---

## Practice pointers

- Re-run `01-numbers.rkt` and read the CLI output. Every printed value should
  match the `; =>` comment above it.
- Do the bare-expression drills from the assignment sheet: "area of a circle
  with radius 7", "hypotenuse of a 3-4-5 triangle", as *expressions*, no
  `define` needed.
- Hand-trace `(compound-interest 1000 0.05 2)` by substitution before you
  check the output. Substitution is a skill; drills are how it becomes reflex.
