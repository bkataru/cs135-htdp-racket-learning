# 01 — map and filter: the thing that changes becomes a parameter

**Language:** ISL+ — needs `lambda`, `map`, `filter`. Run the companion file with `racket 01-map-filter.rkt`; every top-level expression in it prints its value, and those printed values are the proof that everything below actually runs.

**Learning goals.** After this file you can:

- explain why `double-all` and `square-all` are "the same function with one line changed";
- perform the abstraction move: *the thing that changes becomes a parameter*;
- write any "transform every element" computation with `map` and a `lambda`;
- write any "keep the ones that pass a test" computation with `filter` and a predicate;
- chain `filter` then `map` in one expression — and predict when swapping the order changes the answer;
- state the two invariants of `map` and the one invariant of `filter` from memory.

---

## 1. The recursion you keep writing

Since unit 05 you've written a lot of list recursions. Here is the very first one:

```racket
;; double-all : List-of-Number -> List-of-Number
;; produces a new list with every element doubled
(define (double-all lst)
  (cond
    [(empty? lst) empty]
    [else (cons (* 2 (first lst)) (double-all (rest lst)))]))

(check-expect (double-all empty) empty)
(check-expect (double-all (list 1 2 3)) (list 2 4 6))
```

The template shape: base case returns `empty` (the output is a *list*), and the recursive case `cons`es a transformed first element onto the recursively transformed rest.

Now answer a question that looks trivial: **what if we want to square every element instead?**

## 2. Worked example 1 — two functions, one changed line

**Problem.** Produce `square-all`, which squares every element.

**Design-recipe steps.** Data definition: `List-of-Number`. Signature: `List-of-Number -> List-of-Number`. Template: the list template, unchanged. The *only* decision is what to do with `(first lst)` in the recursive case.

**Code.** Copy `double-all`, change the operation:

```racket
;; square-all : List-of-Number -> List-of-Number
;; produces a new list with every element squared
(define (square-all lst)
  (cond
    [(empty? lst) empty]
    [else (cons (sqr (first lst)) (square-all (rest lst)))]))

(check-expect (square-all (list 1 2 3)) (list 1 4 9))
```

**Substitution trace** (for the record, this is what the recursion actually does):

```
(square-all (list 1 2 3))
= (cons (sqr 1) (square-all (list 2 3)))
= (cons 1 (cons (sqr 2) (square-all (list 3))))
= (cons 1 (cons 4 (cons (sqr 3) (square-all empty))))
= (cons 1 (cons 4 (cons 9 empty)))
= (list 1 4 9)
```

**Output.** `racket 01-map-filter.rkt` prints `(list 1 4 9)`.

Now lay the two definitions side by side:

```
double-all:  (cons (* 2 (first lst)) (double-all (rest lst)))
square-all:  (cons (sqr (first lst)) (square-all (rest lst)))
```

Identical except the operation. And `all-caps` from unit 05 is the same story again: identical except `string-upcase`. This is not a coincidence — it's a *pattern*. When you see three functions with identical shape, abstraction is calling.

## 3. The derivation: the thing that changes becomes a parameter

This is the central move of the whole unit — read it twice.

1. **Find the thing that changes.** In `double-all` vs `square-all` vs `all-caps`, the recursion, the base case, and the `cons` are all fixed. Only the *operation applied to each element* changes: `(* 2 x)`, `(sqr x)`, `(string-upcase x)`.
2. **Name the thing that changes.** The operation is a *function* from one element to another: `X -> Y`.
3. **Make it a parameter.** The recursion is written once; the operation is handed in as an argument:

```racket
;; list-transform : (X -> Y) List-of-X -> List-of-Y
;; produces a new list by applying f to every element of lst
(define (list-transform f lst)
  (cond
    [(empty? lst) empty]
    [else (cons (f (first lst)) (list-transform f (rest lst)))]))

(check-expect (list-transform (lambda (x) (* 2 x)) (list 1 2 3)) (list 2 4 6))
(check-expect (list-transform sqr (list 1 2 3)) (list 1 4 9))
(check-expect (list-transform string-upcase (list "hi" "yo")) (list "HI" "YO"))
```

Now `double-all`, `square-all`, and `all-caps` are *not three functions* — they are three *uses* of one function. `(list-transform (lambda (x) (* 2 x)) lst)` *is* `double-all`; `(list-transform sqr lst)` *is* `square-all`. The recursion you would have copy-pasted a third time is gone; what remains is a single generic function and, at each call site, only the one thing that differs.

**Worked example 2 — trace the generalized function.**

**Problem.** Trace `(list-transform (lambda (x) (* 2 x)) (list 1 2 3))`.

**Code.** As above. **Trace:**

```
(list-transform (lambda (x) (* 2 x)) (list 1 2 3))
= (cons ((lambda (x) (* 2 x)) 1) (list-transform (lambda (x) (* 2 x)) (list 2 3)))
= (cons 2 (list-transform (lambda (x) (* 2 x)) (list 2 3)))
= (cons 2 (cons 4 (list-transform (lambda (x) (* 2 x)) (list 3))))
= (cons 2 (cons 4 (cons 6 (list-transform (lambda (x) (* 2 x)) empty))))
= (cons 2 (cons 4 (cons 6 empty)))
= (list 2 4 6)
```

**Output.** `(list 2 4 6)` — identical to `(double-all (list 1 2 3))`. Same function, same answer.

> **The one-sentence takeaway:** `list-transform` is exactly the built-in `map`. From here on, "transform every element" is spelled `map`, not recursion.

## 4. map: the built-in version

```racket
(map sqr (list 1 2 3 4))                     ; => (list 1 4 9 16)
(map (lambda (x) (* 2 x)) (list 1 2 3))      ; => (list 2 4 6)
(map (lambda (x) (+ 10 x)) (list 1 2 3))     ; => (list 11 12 13)
```

The first argument is the per-element operation (a named function or a `lambda`); the second is the list. `map` applies the operation to each element and collects the results in order.

Two **invariants** worth memorizing — they are the *specification* of `map`:

1. `(length (map f lst)) = (length lst)` — map never changes the size of the list. Every element in, exactly one element out per element.
2. Order is preserved — the i-th output is `(f (i-th input))`.

```racket
(length (map sqr (list 1 2 3 4 5)))          ; => 5   same size as input
```

**Worked example 3 — map across types.**

**Problem.** Extract the x-coordinates from a list of points, and also produce a list of strings from a list of numbers.

**Design-recipe steps.** The signature of `map` is `(X -> Y) List-of-X -> List-of-Y` — X and Y can be *different* types. `point-x` is a function `Point -> Number`, so `(map point-x pts)` is `List-of-Point -> List-of-Number`. `number->string` is `Number -> String`, so `(map number->string lst)` is `List-of-Number -> List-of-String`. Struct accessors are ordinary functions — they plug straight into `map`:

```racket
(map string-upcase (list "racket" "bsl" "is" "fun"))
;; => (list "RACKET" "BSL" "IS" "FUN")

(map string-length (list "a" "bb" "ccc"))    ; => (list 1 2 3)
(map number->string (list 1 2 3))            ; => (list "1" "2" "3")
```

```racket
(define-struct point (x y))
(define pts (list (make-point 3 4) (make-point -1 7) (make-point 0 0)))
(map point-x pts)                            ; => (list 3 -1 0)
(map point-y pts)                            ; => (list 4 7 0)
```

**Output.** `(list 3 -1 0)` and `(list 4 7 0)` — a whole list processed with no loop, no recursion, no accumulator.

## 5. The comparison table — hand-written recursion vs map

| You want… | Hand-written (unit 05) | One line with `map` |
|---|---|---|
| double every element | `double-all` (7 lines) | `(map (lambda (x) (* 2 x)) lst)` |
| square every element | `square-all` (7 lines) | `(map sqr lst)` |
| uppercase every string | `all-caps` (7 lines) | `(map string-upcase lst)` |
| lengths of strings | `lengths-of-strings` (7 lines) | `(map string-length lst)` |

Same computation, same recursion underneath, one line of *your* code instead of seven. And the seven-line version had to be written and tested once per operation; the `map` version is one expression per operation.

## 6. filter: same derivation, different shape

`map` transforms *every* element. Sometimes you want to *keep only some* — the "filter" shape. It has the same story: hand-written versions differ only in the test.

**Worked example 4 — the filter derivation.**

**Problem.** Keep only the even elements of a list.

**Code.** The hand-written version — note the test in the recursive case:

```racket
;; keep-evens : List-of-Number -> List-of-Number
;; produces the sublist containing only the even elements
(define (keep-evens lst)
  (cond
    [(empty? lst) empty]
    [else (if (even? (first lst))
              (cons (first lst) (keep-evens (rest lst)))
              (keep-evens (rest lst)))]))

(check-expect (keep-evens (list 1 2 3 4 5 6)) (list 2 4 6))
```

Now keep only the strings longer than 3 characters:

```racket
;; keep-long-strings : List-of-String -> List-of-String
;; produces the sublist of strings with length > 3
(define (keep-long-strings lst)
  (cond
    [(empty? lst) empty]
    [else (if (> (string-length (first lst)) 3)
              (cons (first lst) (keep-long-strings (rest lst)))
              (keep-long-strings (rest lst)))]))

(check-expect (keep-long-strings (list "a" "abcd" "ab" "abcde"))
              (list "abcd" "abcde"))
```

**Recipe steps.** Same template both times. What changes? Only the test: `(even? ...)` vs `(> (string-length ...) 3)`. So the thing that changes is the *predicate* — a function `X -> Boolean`. Parameterize it:

```racket
;; list-keep : (X -> Boolean) List-of-X -> List-of-X
;; produces the sublist of lst whose elements pass the keep? test
(define (list-keep keep? lst)
  (cond
    [(empty? lst) empty]
    [else (if (keep? (first lst))
              (cons (first lst) (list-keep keep? (rest lst)))
              (list-keep keep? (rest lst)))]))

(check-expect (list-keep positive? (list -1 2 -3 4)) (list 2 4))
(check-expect (list-keep even? (list 1 2 3 4 5 6)) (list 2 4 6))
```

**Trace** of `(list-keep positive? (list -1 2 -3))`:

```
= (list-keep positive? (list 2 -3))      ; -1 fails the test: drop it
= (cons 2 (list-keep positive? (list -3))) ; 2 passes: keep it
= (cons 2 (list-keep positive? empty))   ; -3 fails: drop it
= (cons 2 empty)
= (list 2)
```

**Output.** `(list 2 4)` — and `list-keep` is exactly the built-in `filter`:

```racket
(filter positive? (list -1 2 -3 4))          ; => (list 2 4)
(filter even? (list 1 2 3 4 5 6))            ; => (list 2 4 6)

;; filter with a lambda predicate:
(filter (lambda (s) (> (string-length s) 3))
        (list "a" "abcd" "ab" "abcde"))      ; => (list "abcd" "abcde")
```

The predicate **must return a boolean**; `filter` keeps exactly the elements for which it is `#true`. (The teaching language enforces this — pass `sqr` and you get a runtime error.)

**Worked example 5 — counting with filter + length.**

**Problem.** `count-evens` and `count-long-strings` from unit 05, rewritten without recursion.

**Recipe steps.** "Count the ones that pass a test" = "filter, then measure the size of what survived." `filter` returns a list; `length` measures it.

**Code.**

```racket
(define (count-evens-v2 lst) (length (filter even? lst)))
(check-expect (count-evens-v2 (list 1 2 3 4 5 6)) 3)

(define (count-long-strings lst)
  (length (filter (lambda (s) (> (string-length s) 3)) lst)))
(check-expect (count-long-strings (list "a" "abcd" "ab" "abcde")) 2)
```

**Output.** `3` and `2`. The hand-written `count-evens` was a `cond` over a `cond`; this is one expression.

## 7. The comparison table — map vs filter

| | `map` | `filter` |
|---|---|---|
| Job | transform *every* element | keep *some* elements |
| Function argument | `(X -> Y)` — any function | `(X -> Boolean)` — a predicate |
| Number of outputs | = number of inputs, always | ≤ number of inputs |
| Output elements | transformed versions | original elements |
| Output type | `List-of-Y` — may differ from input | `List-of-X` — same as input |
| Order | preserved | preserved |

Same template, same abstraction move, different contract. The signature tells you which one you need before you write a single parenthesis.

## 8. Chaining: filter then map

The output of one HOF is a list, so it is the input of the next. Pipelines read left to right: **filter narrows, map transforms.**

```racket
(map sqr (filter even? (list 1 2 3 4 5 6)))  ; => (list 4 16 36)

;; upcase only the long words:
(map string-upcase
     (filter (lambda (s) (> (string-length s) 3))
             (list "hi" "hello" "yo" "world")))  ; => (list "HELLO" "WORLD")

;; ORDER MATTERS.  filter-then-map and map-then-filter test different
;; values.  abs "kills" negativity, so the order flips the answer:
(map abs (filter negative? (list -3 -1 2 4)))   ; => (list 3 1)
(filter negative? (map abs (list -3 -1 2 4)))   ; => empty
```

**Worked example 6 — the order trap.**

**Problem.** Take `(list -3 -1 2 4)`. Do we get the same answer if we (a) filter negatives then take absolutes, versus (b) take absolutes then filter negatives?

**Code.** The two lines above.

**Trace of (a):** filter keeps `-3, -1`; `abs` maps them to `3, 1` → `(list 3 1)`.
**Trace of (b):** `abs` maps to `(list 3 1 2 4)` — negativity is gone — then `filter negative?` keeps nothing → `empty`.

**Output.** `(list 3 1)` vs `empty`. The order flipped the answer because `abs` *destroys the property* the filter tests. General rule: when the transform can change whether the predicate holds, decide which list you want to test — the originals or the transformed values — and chain accordingly.

## 9. Gotchas

The companion file documents these as comments (the wrong versions raise errors, so they don't live as runnable code):

```racket
;; (1) map/filter take the FUNCTION first, the list second:
;;       (map sqr (list 1 2 3))    correct
;;       (map (list 1 2 3) sqr)    error: a list is not a function
;;
;; (2) map calls (f elem) with ONE argument, so the lambda must have
;;     exactly one parameter:
;;       (map (lambda (x y) (+ x y)) (list 1 2))   error: arity mismatch
;;
;; (3) filter's argument must produce a Boolean:
;;       (filter sqr (list 1 2 3))   error: sqr returns a number
;;
;; (4) map and filter NEVER mutate the original list; they build new
;;     ones.  If you ignore the result, nothing happens.
;;
;; (5) if the shape is "transform every element" -> map;
;;     if the shape is "keep the ones that pass a test" -> filter.
;;     Using recursion for either is now dead weight.

;; check-error keeps the two most common mistakes testable in
;; DrRacket (they raise errors at runtime, so they live here):
(check-error (map (list 1 2 3) sqr))
(check-error (map (lambda (x y) (+ x y)) (list 1 2)))
```

The most common beginner bug is (1) — thinking of `map` as "a nicer loop" and writing the list first. It isn't a loop; it's a *function application*: the operation comes first because the operation is the argument.

## 10. Why this matters

Every real program spends most of its time transforming collections and selecting from them. `map` and `filter` are the two shapes that come up in basically every language — JavaScript's `Array.map`/`Array.filter`, Python's list comprehensions, SQL's `SELECT ... WHERE`. Learning them here, as *derivations* of a pattern you already own, means you're not memorizing library calls — you're recognizing the same two templates you already know how to write by hand, and letting the library carry the boilerplate. When you meet a language without `map`, you'll be able to write it yourself in thirty seconds, because you've done exactly that above.

## 11. Fun hook

Think of `map` as an assembly line with a stamping machine: every item that enters the belt gets one stamp applied and comes out the other end — same count, same order, different items. `filter` is the bouncer at the club door: checks every person against a test (`even?`, `positive?`, "is your name on the list?") and only some walk in — but nobody gets *changed* at the door. Chain them and you've built a tiny factory: *check them at the door, then stamp the survivors*. And the abstraction move — "the only thing that changes becomes a parameter" — is exactly how you'd generalize that factory: one conveyor-belt function, swappable stamp.

**Before moving on:** run `racket 01-map-filter.rkt` and confirm the final block prints what its comments promise, then open the companion file and read each section with the output in front of you.

Next: `02-foldr.md` — the third template shape: *combine all elements into one result*.
