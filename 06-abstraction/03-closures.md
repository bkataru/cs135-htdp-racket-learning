# 06-Abstraction, Part 3 — functions that produce functions

> **Language level: ISL+** (`htdp-intermediate-lambda-reader.ss`)
>
> This file needs `lambda` for one specific reason: a function that
> produces a function has to *construct* the new function, and
> constructing an unnamed function is exactly what `lambda` is for.
> (Other books call the result of this pattern a *closure*; CS135
> doesn't use that word — we say the returned function **remembers its
> environment**. Same idea, friendlier vocabulary. Explained in §3.)
>
> The verified executable companion is `03-closures.rkt`.

## Learning goals

By the end of this file you can:

1. Write a function that returns a lambda — a *factory* for functions.
2. Explain what "the returned function remembers its environment" means,
   and trace it step by step.
3. Recognize the factory pattern in the wild: `make-adder`,
   `make-multiplier`, `make-power`, `make-validator`, `make-discounter`.
4. Use factories to produce predicates, then hand those to `map` /
   `filter` — the factory + HOF combo.
5. Understand the *currying-flavored* style: a multi-argument function
   written as nested single-argument functions.

---

## 1. The idea: a factory for functions

So far, functions consumed data and produced data. Now flip it: a
function can consume data and produce a **function**. The simplest
version:

```racket
;; make-adder takes n and RETURNS a new function that adds n to x:

(define (make-adder n)
  (lambda (x) (+ x n)))
```

Read the body out loud: *"return a function that, given `x`, adds `n`
to it."* The `n` is not a parameter of the returned function — it is a
parameter of `make-adder`, captured at factory time.

```racket
;; Build two different functions from the same factory:

(define add5 (make-adder 5))
(define add100 (make-adder 100))
```

`(make-adder 5)` builds and returns a new function that adds 5.
`(make-adder 100)` builds a different function that adds 100. Same
factory, different products.

**Outputs:** `(add5 10)` → `15`, `(add5 100)` → `105`,
`(add100 1)` → `101`.

---

## 2. Worked example — trace the factory

**Problem.** Evaluate `(add5 10)` where `add5` came from
`(define add5 (make-adder 5))`.

**Step 1 — the factory call.** `(make-adder 5)` substitutes `5` for `n`
in the body:

```
(make-adder 5)
⇒ (lambda (x) (+ x 5))
```

The value of the expression is a *function value*. `define` stores it in
`add5`, so:

```
add5  =  (lambda (x) (+ x 5))
add100 = (lambda (x) (+ x 100))
```

**Step 2 — the call.** Now calling `add5` is just calling a lambda:

```
(add5 10)
⇒ ((lambda (x) (+ x 5)) 10)
⇒ (+ 10 5)
⇒ 15
```

**Output:** `15`.

Notice the crucial asymmetry: `5` (the *captured* value) was fixed when
the factory ran; `10` (the *argument*) is supplied at call time. The
returned lambda kept the `5` around — it **remembers** `n` even though
`make-adder` finished long ago.

Each call to the factory makes a fresh function with its own `n`:

```racket
;; ------------------------------------------------------------
;; 2. Each call builds a FRESH function with its OWN n
;; ------------------------------------------------------------
;; (make-adder 5) evaluates the lambda with n = 5 and returns that
;; function value. add5 and add100 are different functions that
;; behave differently, because each one captured a different n.
```

`add5` and `add100` are different values that behave differently —
because each captured a different `n`. If you build two adders with the
same `n`, they behave identically but are still two separate function
values.

---

## 3. "Remembers its environment" — the concept, in CS135 words

When `make-adder` returns `(lambda (x) (+ x n))`, the lambda doesn't just
carry its parameter list and body — it also carries a snapshot of the
environment it was created in: *"at creation time, `n` had value 5."*
Call it a **function that remembers its environment**.

(Footnote for your wider reading: PL textbooks call this package of code
+ remembered environment a **closure**, from *closed expression* — an
expression with no free variables left, because the environment fills
them in. CS135 deliberately doesn't use the word; if you meet it in other
books, this is what it means.)

Three mental rules that make every factory example predictable:

1. **The factory's parameters are frozen at creation.** Whatever
   `make-adder`'s `n` was when it ran is the `n` the lambda uses forever.
2. **Each factory call creates an independent function.** Changing
   `add5`'s behavior never affects `add100`.
3. **The lambda's own parameters are still live.** `x` is bound fresh on
   every call of the returned function.

---

## 4. Worked example — `make-multiplier`

**Problem.** Write `make-multiplier : Number -> (Number -> Number)` so
that `(make-multiplier 3)` returns a function that triples its input.

**Design steps.** (1) Return a lambda. (2) The lambda multiplies its
argument by the captured `factor`. Signature first:
`make-multiplier : Number -> (Number -> Number)` — read that as *"a
function from Number to (a function from Number to Number)"*.

```racket
;; 3. make-multiplier: same shape, different operation
;; ------------------------------------------------------------
(define (make-multiplier factor)
  (lambda (x) (* x factor)))

(define double (make-multiplier 2))
(define triple (make-multiplier 3))
```

**Trace** of `(double 21)`:

```
(double 21)
⇒ ((lambda (x) (* x 2)) 21)
⇒ (* 21 2)
⇒ 42
```

**Outputs:** `(double 21)` → `42`, `(double 5)` → `10`,
`(triple 10)` → `30`. The shape is identical to `make-adder` — only the
operation changed. That's the pattern: *a factory captures data, returns
a function that uses it.*

---

## 5. Worked example — `make-power`

**Problem.** Write `make-power : Number -> (Number -> Number)` where
`(make-power 2)` returns a function that squares, `(make-power 3)` cubes,
and so on. (Hint: `expt`.)

```racket
;; 4. make-power: the returned function picks its own recipe
;; ------------------------------------------------------------
(define (make-power n)
  (lambda (x) (expt x n)))

(define square (make-power 2))
(define cube (make-power 3))
```

**Trace** of `(square 5)`:

```
(square 5)
⇒ ((lambda (x) (expt x 2)) 5)
⇒ (expt 5 2)
⇒ 25
```

**Outputs:** `(square 5)` → `25`, `(square 9)` → `81`,
`(cube 2)` → `8`, `(cube 3)` → `27`.

Now you can generate an entire family of power functions from one
factory — no need to hand-write `square`, `cube`, `fourth`, `fifth`, ...

---

## 6. Factories for predicates: `make-validator`

Factories need not return arithmetic functions. They can return
**predicates** — functions that answer yes/no. A validator is a
predicate with built-in bounds:

```racket
;; The returned function answers "is x inside [min-val, max-val]?"
;; Both bounds are captured when the factory is called:

(define (make-validator min-val max-val)
  (lambda (x) (and (>= x min-val) (<= x max-val))))

(define valid-percentage? (make-validator 0 100))
(define in-teens? (make-validator 13 19))
```

**Trace** of `(valid-percentage? 50)`:

```
(valid-percentage? 50)
⇒ ((lambda (x) (and (>= x 0) (<= x 100))) 50)
⇒ (and (>= 50 0) (<= 50 100))
⇒ (and #true #true)
⇒ #true
```

**Outputs:** `(valid-percentage? 50)` → `#true`, `(valid-percentage?
150)` → `#false`, `(valid-percentage? 0)` → `#true`,
`(valid-percentage? -1)` → `#false`; `(in-teens? 15)` → `#true`,
`(in-teens? 21)` → `#false`.

Two captured values (`min-val` and `max-val`) — a factory can freeze any
number of parameters this way.

---

## 7. Worked example — `make-discounter`

**Problem.** Write `make-discounter : Number -> (Number -> Number)` —
`(make-discounter 0.2)` returns a function that reduces a price by 20%.
This is the business-logic flavor of the pattern: one factory, many
policies, zero duplicated code.

```racket
;; One factory, many discount policies — no duplicated code:

(define (make-discounter pct)
  (lambda (price) (- price (* price pct))))

(define twenty-off (make-discounter 0.2))
(define half-off (make-discounter 0.5))
```

**Trace** of `(twenty-off 50)`:

```
(twenty-off 50)
⇒ ((lambda (price) (- price (* price 0.2))) 50)
⇒ (- 50 (* 50 0.2))
⇒ (- 50 10)
⇒ 40
```

**Outputs:** `(twenty-off 50)` → `40`, `(twenty-off 100)` → `80`,
`(half-off 80)` → `40`, `(half-off 40)` → `20`.

If the store later adds a 15% sale, you don't write a new function — you
call the factory: `(define fifteen-off (make-discounter 0.15))`. The
policy lives in the data, not in five near-identical function bodies.

---

## 8. Currying-flavored: arguments one at a time

A normal two-argument function is called `(f x y)`. The *currying-flavored*
version (named after logician Haskell Curry) feeds arguments one at a
time: `((f x) y)`. `f` takes `x`, returns a function, and that function
takes `y`.

```racket
;; (curried-add 3) returns the function "add 3". Calling the result
;; with 4 gives 7. Total = two calls, one argument each:

(define (curried-add x)
  (lambda (y) (+ x y)))

(define add3 (curried-add 3))
```

**Trace** of `((curried-add 3) 4)` — read it *"call `curried-add` on 3,
then call the result on 4"*:

```
((curried-add 3) 4)
⇒ ((lambda (y) (+ 3 y)) 4)    ; (curried-add 3) => (lambda (y) (+ 3 y))
⇒ (+ 3 4)
⇒ 7
```

**Outputs:** `((curried-add 3) 4)` → `7`, `(add3 9)` → `12`,
`(add3 1)` → `4`.

The curried version's superpower: you can **partially apply** it. `add3`
is `curried-add` with the first argument already filled in — a reusable
specialized function. That's why `add3` works so well with `map`:

```racket
(map add3 (list 1 2 3))
```

**Output:** `(list 4 5 6)` — the partially-applied function rides along
the list.

The nesting can go deeper — a factory that returns a factory:

```racket
;; Nesting goes deeper: a factory that returns a factory:

(define (add-three-of a)
  (lambda (b)
    (lambda (c) (+ a b c))))
```

**Trace** of `(((add-three-of 1) 2) 3)`:

```
(((add-three-of 1) 2) 3)
⇒ (((lambda (b) (lambda (c) (+ 1 b c))) 2) 3)
⇒ ((lambda (c) (+ 1 2 c)) 3)
⇒ (+ 1 2 3)
⇒ 6
```

**Output:** `6`. Each nested lambda captured one more value (`1`, then
`2`), until the innermost one finally had everything it needed. This is
the "one argument at a time" idea taken to its logical end.

---

## 9. The payoff: factories + higher-order functions

A factory produces a function; `map` and `filter` consume functions.
Together they're unstoppable:

```racket
;; This is the real payoff — make-greater-than is a tiny predicate
;; factory, and filter consumes the result:

(define (make-greater-than n)
  (lambda (x) (> x n)))
```

```racket
(filter (make-greater-than 3) (list 1 5 2 8))
```

**Trace:**

```
(filter (make-greater-than 3) (list 1 5 2 8))
⇒ (filter (lambda (x) (> x 3)) (list 1 5 2 8))
⇒ (list 5 8)
```

**Output:** `(list 5 8)`. Compare with hand-writing
`(lambda (x) (> x 3))` inline every time — the factory version reads
"*filter by greater-than-3*", and the threshold is data, not syntax.

Same idea with `map`:

```racket
(map (make-multiplier 10) (list 1 2 3))
```

**Output:** `(list 10 20 30)`.

---

## 10. Two more from the exercise bank

`make-counter-from : Number -> (Number -> Number)` — a counter factory:

```racket
(define (make-counter-from start)
  (lambda (x) (+ start x)))
```

`((make-counter-from 10) 3)` → `13`, `((make-counter-from 0) 5)` → `5`.

And `make-range-checker` — `make-validator` rebuilt from scratch, to
prove you can produce the same idea independently:

```racket
(define (make-range-checker lo hi)
  (lambda (x) (and (>= x lo) (<= x hi))))

(define is-percent? (make-range-checker 0 100))
```

`(is-percent? 50)` → `#true`, `(is-percent? 200)` → `#false`. Same
behavior as `make-validator`; different factory. Both follow the same
recipe: *capture the bounds, return the test.*

---

## Gotchas

1. **A factory call is not the final call.** `(make-adder 5)` is a
   function value, not a number. Applying it needs a second pair of
   parentheses: `((make-adder 5) 10)`. Printing `(make-adder 5)` alone
   shows `#<procedure>` — the interpreter telling you it's a function.
2. **Captured values are frozen at creation.** If you *could* change a
   global `n` later (in languages that allow mutation), the lambda still
   sees its creation-time `n`. In ISL nothing mutates, so this is
   automatic — but keep the mental model: capture happens at factory
   time.
3. **The factory's parameters are not the lambda's parameters.** In
   `make-adder`, `n` belongs to the factory; `x` belongs to the returned
   lambda. Mixing them up produces wrong arity or wrong behavior.
4. **Each call, fresh function.** `(eq? (make-adder 1) (make-adder 1))`
   is not guaranteed — don't compare functions for identity; compare
   what they do.
5. **One-level-at-a-time discipline.** Currying is readable only up to a
   point. Two levels is a great teaching example; ten levels is
   punishment. If a factory chain gets deep, a plain multi-parameter
   function is the better design.
6. **`lambda` is still required.** This whole file runs only under
   ISL+ — the reader header is `htdp-intermediate-lambda-reader.ss`.

## Why this matters

Factories are how real software stops repeating itself. A GUI library
creates button handlers with a factory; a testing framework creates
assertions with a factory; a web framework creates middlewares with a
factory. Every one of those is `make-adder` wearing different clothes:
*capture some configuration, hand back a function that uses it.* The
"remembers its environment" idea is also the mechanism behind callbacks,
event handlers, and configuration objects in every modern language.
And the factory + `map`/`filter` combo is the exact bridge to Unit 08's
higher-order function abstractions.

## Fun hook

A function factory is like a vending machine with a dial: set the dial to
5 and out pops a machine that adds 5 to whatever you feed it; set it to
100 and out pops a different machine. The dial setting is frozen into the
machine it dispenses — you can't reach back in and change it, and each
machine lives its own life. CS135's version of the old riddle: *how many
function factories does it take to add five?* One to make the adder, and
the adder itself — two, if you count the joke.

## Practice pointers

Run `racket 06-abstraction/03-closures.rkt` and match the printed
values. Hand-trace `(add5 10)`, `(twenty-off 50)`, and
`(((add-three-of 1) 2) 3)` before looking at the file's comments. Then
do In-class problems 7–8 and the Homework set in `assignments.md` —
several of them are factories built from this exact pattern.
