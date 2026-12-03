# 06-Abstraction, Part 2: `lambda`, functions without names

> **Language level: ISL+** (`htdp-intermediate-lambda-reader.ss`)
>
> `lambda` is the *one* thing ISL does not have. BSL rejects it, ISL
> rejects it (with `lambda: undefined`), and only ISL+ unlocks it.
> The ladder again:
>
> ```
> BSL   numbers, define, cond, structs, cons lists
> BSL+  '(...) abbreviations
> ISL   local, map, filter, foldr
> ISL+  lambda                       <-- you are here
> ```
>
> Why does a whole language level exist for one keyword? Because once
> functions are *values* you can write inline, the door opens to
> higher-order functions and to factories that return functions, the
> next two files. CS135 paces it this way on purpose: one new idea per
> level.
>
> The verified executable companion is `02-lambda.rkt`.

## Learning goals

By the end of this file you can:

1. Write a lambda: `(lambda (params...) body)`, a function value with
   no name.
2. Invoke a lambda immediately: `((lambda (x) (* x x)) 5)`.
3. Convert between the two equivalent define forms:
   `(define (f x) ...)` and `(define f (lambda (x) ...))`.
4. Use lambdas with multiple parameters, and as arguments to `map`,
   `filter`, and `foldr`.
5. Decide **when** a lambda is the right tool, and when a named
   function is better.

---

## 1. What a lambda is

A function made with `define` has two parts: a *name* and a *recipe*.
`lambda` gives you the recipe without the name:

```racket
;;   (lambda (x) (* x x))      ; one parameter, body squares it
;;   (lambda (x y) (+ x y))    ; two parameters
;; A lambda must have AT LEAST one parameter: (lambda () 42) is
;; rejected by ISL+ ("expected ... but found no variables").
```

If you think you need a zero-argument function, reconsider the design:
it usually means the computation should just be a value.

A lambda IS a function, the same kind of value as one made with define.
It can be called, passed around, stored in a variable, or returned from
another function. The only difference is the missing name, and that's
precisely the point: **some functions are used exactly once, right where
they're written, and don't deserve a permanent name cluttering your
program.**

---

## 2. Immediate invocation: build it, call it, throw it away

The pattern `((lambda (params...) body) args...)` creates a function and
calls it in the same breath. The function value never gets a name; it is
used once and gone.

```racket
((lambda (x) (* x x)) 5)
```

**Substitution trace:**

```
((lambda (x) (* x x)) 5)
⇒ (* 5 5)              ; substitute 5 for x in the body
⇒ 25
```

**Output:** `25`.

Two parameters, same idea:

```racket
((lambda (x y) (+ x y)) 3 4)
```

Trace: substitute `3` for `x`, `4` for `y` → `(+ 3 4)` → `7`. **Output:**
`7`.

The body can be *any* expression, including a `cond`:

```racket
((lambda (x) (cond [(> x 0) "positive"]
                   [(< x 0) "negative"]
                   [else "zero"])) 0)
```

Trace: substitute `0` for `x`, then run the cond: `(> 0 0)` is false,
`(< 0 0)` is false, so the answer is `"zero"`. **Output:** `"zero"`.
(The same lambda on `7` gives `"positive"`; on `-7`, `"negative"`.)

Or a string test:

```racket
;; The body can be ANY expression: a cond, a local, or another call.

((lambda (s) (even? (string-length s))) "abcd")
```

`"abcd"` has length 4, which is even → **Output:** `#true`.

**The parenthesis rule.** Read `((lambda (x) (* x x)) 5)` out loud:
*"call* ***(*** *the function* `(lambda (x) (* x x))` *on the argument* `5`*)"*.
The outer pair of parentheses is the call; the inner pair belongs to the
lambda. Losing either pair is the single most common lambda typo.

---

## 3. `define` via lambda: naming the anonymous function

If you find yourself writing the same lambda twice, or wanting to test it
in the interactions window, give it a name:

```racket
(define square (lambda (x) (* x x)))
```

This is **exactly** equivalent to:

```racket
(define (cube x) (* x x x))                ; sugar form
(define cube-lambda (lambda (x) (* x x x))) ; lambda form
(check-expect (cube 3) 27)
(check-expect (cube-lambda 3) 27)
(cube 3)                 ; => 27, sugar form
(cube-lambda 3)          ; => 27, lambda form
```

The second form is sugar for the first. Read the first form literally:
"evaluate `(lambda (x) (* x x x))`, get a function value, and store it in
`cube-lambda`." That is what `define` always does; the shorthand
`(define (f x) ...)` just hides the mechanics.

**Substitution trace** for `(square 6)`:

```
(square 6)
⇒ ((lambda (x) (* x x)) 6)   ; square is the lambda
⇒ (* 6 6)
⇒ 36
```

**Output:** `36`.

More named lambdas, all from the verified file:

```racket
(define is-teen? (lambda (age) (and (>= age 13) (<= age 19))))

(define hypot (lambda (a b) (sqrt (+ (sqr a) (sqr b)))))

(define celsius-to-kelvin (lambda (c) (+ c 273.15)))
```

**Outputs:** `(is-teen? 15)` → `#true`, `(is-teen? 12)` → `#false`,
`(is-teen? 19)` → `#true`; `(hypot 3 4)` → `5`;
`(celsius-to-kelvin 0)` → `273.15`, `(celsius-to-kelvin 100)` →
`373.15`.

---

## 4. Lambdas with multiple parameters

The parameter list is just a list of names, and the arity (how many
arguments you pass) must match:

```racket
((lambda (w h) (* w h)) 5 3)
```

**Output:** `15`, a 5×3 rectangle's area.

```racket
((lambda (a b c) (* (+ a b) c)) 2 3 4)
```

**Output:** `20`, which is `(+ 2 3)` times `4`.

One structural rule: **a lambda body is ONE expression.** In BSL-family
languages there are no multi-statement function bodies. If you want to do
several steps, wrap them in a `local` whose body is the final expression:

```racket
;; A lambda body is ONE expression. To do several things, wrap them
;; in a local whose body is the last thing you want:

((lambda (r)
   (local [(define area (* 3.14159 (sqr r)))]
     area)) 2)
```

**Output:** `12.56636`, which is $3.14159 \cdot 2^2$.

---

## 5. Where lambdas shine: arguments to `map`, `filter`, `foldr`

This is the real use case. `map`, `filter`, and `foldr` each take a
function as an argument, and that function is usually a one-off.
Writing a named top-level function for every one of them would bury your
program in names. Write the lambda inline instead:

```racket
;; The one-off function never needs a name, so write it inline:

(map (lambda (x) (* 2 x)) (list 1 2 3))
```

**Substitution trace:** `map` walks the list, applying the lambda to
each element:

```
(map (lambda (x) (* 2 x)) (list 1 2 3))
⇒ (cons ((lambda (x) (* 2 x)) 1)
        (map (lambda (x) (* 2 x)) (list 2 3)))
⇒ (cons 2 (map (lambda (x) (* 2 x)) (list 2 3)))
⇒ (cons 2 (cons 4 (map (lambda (x) (* 2 x)) (list 3))))
⇒ (cons 2 (cons 4 (cons 6 empty)))
⇒ (list 2 4 6)
```

**Output:** `(list 2 4 6)`.

More of the same pattern, all verified:

```racket
(map (lambda (s) (string-append s "!")) (list "hi" "bye"))
```

**Output:** `(list "hi!" "bye!")`.

```racket
(filter (lambda (x) (> x 10)) (list 4 12 7 20))
```

`filter` keeps the elements where the lambda returns `#true`:
**Output:** `(list 12 20)`.

```racket
(filter (lambda (s) (> (string-length s) 3))
        (list "a" "abcd" "ab" "abcde"))
```

**Output:** `(list "abcd" "abcde")`.

`foldr` combines right-to-left, and the lambda takes *two* parameters,
the element and the running answer:

```racket
(foldr (lambda (x acc) (+ acc (* x x))) 0 (list 1 2 3))
```

Trace: foldr applies `(lambda (x acc) ...)` as
`(+ acc (* x x))`, i.e. *"add the square of the element to what we
have so far"*:

```
(foldr (lambda (x acc) (+ acc (* x x))) 0 (list 1 2 3))
⇒ ((lambda (x acc) (+ acc (* x x))) 1
   ((lambda (x acc) (+ acc (* x x))) 2
    ((lambda (x acc) (+ acc (* x x))) 3 0)))
⇒ ((lambda (x acc) (+ acc (* x x))) 1
   ((lambda (x acc) (+ acc (* x x))) 2 9))
⇒ ((lambda (x acc) (+ acc (* x x))) 1 13)
⇒ 14
```

**Output:** `14`, which is $3^2 + 2^2 + 1^2$.

And a predicate-style fold, "are all elements positive?":

```racket
(foldr (lambda (x acc) (and (positive? x) acc)) #true (list 1 2 3))
```

**Output:** `#true`.

---

## 6. When lambda is the right tool, and when it is not

Use the decision table:

| Situation | Tool |
|---|---|
| Function used once, as an argument to `map`/`filter`/`foldr` | **lambda** |
| Function is trivial (one short expression) | **lambda** |
| Same function needed in several places | **name it** (`define`) |
| Function is long / needs its own tests | **name it** |
| You want a private helper inside one function | **name it with `local`** (previous file) |

Named versions of the one-off lambdas: writing these at the top level
pollutes the namespace with names you'll never use again:

```racket
(define (double-all lst)
  (map (lambda (x) (* 2 x)) lst))

(define (square-evens lst)
  (map (lambda (x) (sqr x)) (filter even? lst)))
```

`(double-all (list 1 2 3))` → `(list 2 4 6)`.
`(square-evens (list 1 2 3 4 5 6))` → `(list 4 16 36)`; filter first,
then square: $2^2, 4^2, 6^2$.

Reused functions deserve a real name at the top level:

```racket
;; Reused functions deserve a name at the top level:

(define (add10 x) (+ x 10))
```

`(add10 5)` → `15`, `(add10 90)` → `100`. If `add10` were needed in
five places, five identical lambdas would be five places to update.

---

## 7. `lambda` inside `local`: a private named function

Want the *benefits* of a name (no duplication, readable) without leaking
it globally? Put the lambda in a `local`:

```racket
;; If you need the SAME lambda twice inside one function, name it
;; with local instead of duplicating the lambda text:

(define (double-all-local lst)
  (local [(define dbl (lambda (x) (* 2 x)))]
    (map dbl lst)))
```

`(double-all-local (list 1 2 3))` → `(list 2 4 6)`. This is the meeting
point of the two previous files: `local` provides the block, the lambda
provides the anonymous function, and the name `dbl` is visible only
inside `double-all-local`.

---

## 8. A lambda can produce a lambda: the next file

One preview, because it's the bridge to closures:

```racket
;; The inner lambda remembers n. That is the whole topic of 03:

(( (lambda (n) (lambda (x) (+ x n))) 5) 10)
```

Trace: the outer lambda runs with `n = 5` and *returns* the inner lambda
`(lambda (x) (+ x 5))`; the outer call's parentheses then apply that
result to `10`:

```
(( (lambda (n) (lambda (x) (+ x n))) 5) 10)
⇒ ((lambda (x) (+ x 5)) 10)
⇒ (+ 10 5)
⇒ 15
```

**Output:** `15`. That "the returned lambda remembers `n`" idea is the
entire subject of `03-closures`.

---

## Gotchas

1. **`lambda` needs ISL+.** BSL reports `lambda: found a lambda that is not a function definition`, and ISL rejects lambda-call expressions (`function call: expected a function after the open parenthesis, but found a part`).
   Check the reader header: `htdp-intermediate-lambda-reader.ss`.
2. **Parenthesis pairs.** `((lambda (x) ...) arg)`: outer call parens +
   inner lambda parens. Count them in DrRacket; don't count by eye.
3. **At least one parameter.** `(lambda () 42)` is rejected by ISL+.
4. **One expression per body.** No multi-statement lambdas; use `local`
   inside the body for extra steps.
5. **Arity must match.** `((lambda (x) (* x x)) 1 2)` is an error: two
   arguments for a one-parameter lambda.
6. **Don't name every lambda; don't inline every name.** The decision
   table in §6 is the taste you're developing. A giant inline lambda
   that does five things is worse than a named function.
7. **`define` sugar hides what's happening.** Remember
   `(define (f x) body)` ≡ `(define f (lambda (x) body))`. When a later
   lesson says "functions are values," this equivalence is the proof.

## Why this matters

Lambdas are what make functions *composable parts* rather than
procedures with fixed names. Every modern language has them (Python's
`lambda`, JS arrow functions, Java's lambdas) for the same reason: most
of the time a function passed to another function is a one-off detail,
and forcing a name on it is noise. More importantly, "a function is a
value" is the load-bearing idea for the rest of this block; closures
next, then `map`/`filter`/`foldr` as first-class citizens in Unit 08.

## Fun hook

A lambda is like a post-it note: you write a recipe on it, stick it to
whatever is being processed at that moment, and throw it away when done.
A named function is a chapter in a cookbook, worth the permanence only
if you'll cook it again. The joke every PL professor tells: "What did the
anonymous function say at its funeral? No one attended; it had no
`name`." (In ISL+ terms: no one called it.)

## Practice pointers

Run `racket 06-abstraction/02-lambda.rkt` and match the printed values
line by line. Then try In-class problems 5 to 6 in `assignments.md`, and
re-derive the §5 traces by hand before checking with DrRacket.
