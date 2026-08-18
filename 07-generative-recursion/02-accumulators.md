# 02 — Accumulators and Accumulative Recursion

> Unit 07 · concept file 2 of 3 · BSL · verify with `racket 02-accumulators.rkt`

## Learning goals

By the end of this file you can:

- Explain why plain structural recursion builds its answer "on the way back out" — and what that does to the call stack.
- Rewrite any structural list function in accumulator style: thread the "answer so far" as an extra parameter.
- Explain what a *tail call* is, and why tail-recursive functions run in constant stack space.
- Use the *wrapper pattern* to hide the initial accumulator from callers.
- Build output lists with an accumulator (`countdown`, `my-reverse`) — including the counter-intuitive "cons to the front" trick.
- Articulate the difference between "uses an accumulator" and "is tail recursive".

## Prerequisites

- Structural recursion on lists (Unit 04).
- `cons`/`first`/`rest`/`empty?` and `append`, `add1`, `sub1`.

---

## 1. The problem with plain `sum`: work on the way back out

Here's the innocent-looking `sum` you've known since Unit 04:

```racket
;; sum : List-of-numbers -> Number
;; total of all numbers in lst (plain, structural)
(define (sum lst)
  (cond
    [(empty? lst) 0]
    [else (+ (first lst) (sum (rest lst)))]))

(check-expect (sum empty) 0)
(check-expect (sum (list 4 5 6)) 15)
(check-expect (sum (list 1 2 3)) 6)
```

Now watch the substitution trace of `(sum (list 1 2 3))` very carefully:

```
;;   (+ 1 (sum (list 2 3)))
;;   (+ 1 (+ 2 (sum (list 3))))
;;   (+ 1 (+ 2 (+ 3 (sum empty))))
;;   (+ 1 (+ 2 (+ 3 0)))
;;   (+ 1 (+ 2 3))
;;   (+ 1 5)
;;   6
```

The answer is assembled on the **way back out**. Every `(+ 1 ...)` wrapper sits there *waiting* for the recursive call to finish. That waiting is real machinery: each call's frame must survive on the call stack while the calls below it run.

```
;;   call stack grows down — every frame waits for the one below
;;
;;   sum (1 2 3):  + 1 (…)         waiting for sum of (2 3)
;;   sum (2 3):    + 2 (…)         waiting for sum of (3)
;;   sum (3):      + 3 (…)         waiting for sum of ()
;;   sum ():       0               base case — no waiting
;;   --------------------------------------------------------
;;   then the additions unwind: 0 -> 3 -> 5 -> 6
```

For a list of length `n`, the stack grows to depth `n`. That's fine for small lists and a headache for big ones: depth is memory, and memory is finite.

---

## 2. The accumulator idea: carry the answer *into* the recursion

What if, instead of each call returning a partial sum that the caller finishes, we **thread the total through the recursion** as an extra parameter? Each call receives "everything computed so far", does its one step of work, and hands the updated total to the next call. When the list runs out, the total *is* the answer — no unwinding needed.

```racket
;; sum-acc : List-of-numbers Number -> Number
;; total of lst, adding onto acc ("total so far")
(define (sum-acc lst acc)
  (cond
    [(empty? lst) acc]
    [else (sum-acc (rest lst) (+ acc (first lst)))]))

(check-expect (sum-acc empty 0) 0)
(check-expect (sum-acc (list 1 2 3) 0) 6)
(check-expect (sum-acc (list 10 20) 100) 130)
```

`acc` is the **accumulator**: the answer-so-far. Compare the traces:

```
;; Trace of (sum-acc (list 1 2 3) 0):
;;
;;   (sum-acc (list 2 3) (+ 0 1))     ; add 1 to the running total
;;   (sum-acc (list 2 3) 1)
;;   (sum-acc (list 3) (+ 1 2))
;;   (sum-acc (list 3) 3)
;;   (sum-acc empty (+ 3 3))
;;   (sum-acc empty 6)
;;   6
```

No pending `(+ ... )` waiting for the recursive call. Each call *replaces* the previous one entirely:

```
;;   sum-acc (1 2 3) 0      ->   sum-acc (2 3) 1
;;   sum-acc (2 3) 1        ->   sum-acc (3) 3
;;   sum-acc (3) 3          ->   sum-acc empty 6
;;   sum-acc empty 6        ->   6
;;   each call REPLACES the previous one — stack depth stays 1
```

When the recursive call is the **last thing** the function does — nothing waits on it, its result is returned directly — that call is a **tail call**, and the recursion is **tail-recursive**. Tail-recursive functions run in *constant* stack space: a million-element list needs one frame, not a million.

---

## 3. The wrapper pattern: hide the initial accumulator

There's an obvious wart: callers now have to know about `acc`, and supply the right starting value. The fix is the wrapper — a public function with the *user's* signature that calls the accumulator engine with the correct initial value:

```racket
;; sum3 : List-of-numbers -> Number
;; total of lst (public wrapper; the accumulator stays private)
(define (sum3 lst) (sum-acc lst 0))

(check-expect (sum3 empty) 0)
(check-expect (sum3 (list 1 2 3)) 6)
(check-expect (sum3 (list 1 2 3 4 5)) 15)
```

The initial accumulator is always the answer for the *empty* input: `0` for sum, `1` for product, `empty` for reverse. Get that initial value wrong and every result is off — it's the single most common accumulator bug (see Gotchas).

---

## 4. Worked example — `my-length` in accumulator style

Identical shape to `sum-acc`: carry the count, increment it on the way in, return it at the end. No pending `(+ 1 ...)` frames.

```racket
;; my-length-acc : List-of-any Number -> Number
;; length of lst, counting on top of acc ("count so far")
(define (my-length-acc lst acc)
  (cond
    [(empty? lst) acc]
    [else (my-length-acc (rest lst) (add1 acc))]))

(check-expect (my-length-acc empty 0) 0)
(check-expect (my-length-acc (list "a" "b" "c") 0) 3)
(check-expect (my-length-acc (list 1 2) 10) 12)

;; my-length : List-of-any -> Number
;; length of lst (wrapper)
(define (my-length lst) (my-length-acc lst 0))

(check-expect (my-length empty) 0)
(check-expect (my-length (list "a" "b" "c" "d")) 4)
(check-expect (my-length (list 1 2 3 4 5 6)) 6)
```

Trace: `(my-length (list "a" "b" "c" "d"))` → `(my-length-acc (list "b" "c" "d") 1)` → `(my-length-acc (list "c" "d") 2)` → `(my-length-acc (list "d") 3)` → `(my-length-acc empty 4)` → `4`. Four calls, one stack frame.

---

## 5. Worked example — `countdown`: an accumulator that builds a list

Accumulators can carry *lists*, not just numbers — and then the accumulator often **is** the output structure. Problem: produce `(list n n-1 ... 1)` from `n`.

Here's the trap: `cons` adds to the **front** of a list. So if we visit `n`, then `n-1`, ... consing each one on, we'd get `(list 1 2 ... n)` — backwards! To make `n` come out *first*, `n` must be consed *last*. So the accumulator version visits `1, 2, ..., n` — counting up while building down. The recursion threads two pieces of state: `lo` (what to cons next) and `acc` (the list built so far).

```racket
;; countdown-acc : Nat Nat List-of-numbers -> List-of-numbers
;; cons lo, lo+1, ..., hi onto the FRONT of acc
(define (countdown-acc lo hi acc)
  (cond
    [(> lo hi) acc]
    [else (countdown-acc (add1 lo) hi (cons lo acc))]))

(check-expect (countdown-acc 1 0 empty) empty)
(check-expect (countdown-acc 1 3 empty) (list 3 2 1))
(check-expect (countdown-acc 2 2 (list 9)) (list 2 9))

;; countdown : Nat -> List-of-numbers
;; (list n n-1 ... 1), or empty when n = 0
(define (countdown n) (countdown-acc 1 n empty))

(check-expect (countdown 0) empty)
(check-expect (countdown 1) (list 1))
(check-expect (countdown 3) (list 3 2 1))
(check-expect (countdown 5) (list 5 4 3 2 1))
```

The trace makes the counter-intuitive direction visible:

```
;; Trace of (countdown 3) = (countdown-acc 1 3 empty):
;;
;;   (countdown-acc 2 3 (cons 1 empty))
;;   (countdown-acc 2 3 (list 1))
;;   (countdown-acc 3 3 (cons 2 (list 1)))
;;   (countdown-acc 3 3 (list 2 1))
;;   (countdown-acc 4 3 (cons 3 (list 2 1)))
;;   (countdown-acc 4 3 (list 3 2 1))
;;   (list 3 2 1)
```

The element `1` — which appears *last* in the output — is consed *first*. "Build backwards, then it comes out forwards" is the mental model.

---

## 6. Worked example — `my-reverse`: one pass, O(n)

The structural way to reverse a list appends at the *end* each time — `(append (slow-reverse (rest lst)) (list (first lst)))` — which costs `O(n)` per element, `O(n²)` total. The accumulator way: visit elements left to right, cons each onto `acc`. Since cons adds to the front, `acc` ends up holding the elements in reverse order. One pass.

```racket
;; reverse-acc : List-of-any List-of-any -> List-of-any
;; reverse of lst, prepended onto acc
(define (reverse-acc lst acc)
  (cond
    [(empty? lst) acc]
    [else (reverse-acc (rest lst) (cons (first lst) acc))]))

(check-expect (reverse-acc empty empty) empty)
(check-expect (reverse-acc (list 1 2 3) empty) (list 3 2 1))
(check-expect (reverse-acc (list "a" "b") (list "z")) (list "b" "a" "z"))

;; my-reverse : List-of-any -> List-of-any
;; reverse of lst (wrapper)
(define (my-reverse lst) (reverse-acc lst empty))

(check-expect (my-reverse empty) empty)
(check-expect (my-reverse (list 1 2 3 4)) (list 4 3 2 1))
(check-expect (my-reverse (list "hi" "there")) (list "there" "hi"))
```

```
;; Trace of (my-reverse (list 1 2 3)):
;;
;;   (reverse-acc (list 2 3) (list 1))
;;   (reverse-acc (list 3) (list 2 1))
;;   (reverse-acc empty (list 3 2 1))
;;   (list 3 2 1)
```

For contrast, the naive structural reverse — correct, quadratic, and the perfect example of why you should care:

```racket
;; --- the naive structural reverse, for contrast ---
;; slow-reverse : List-of-any -> List-of-any
;; reverse of lst the expensive way (append on the way back out)
(define (slow-reverse lst)
  (cond
    [(empty? lst) empty]
    [else (append (slow-reverse (rest lst)) (list (first lst)))]))

(check-expect (slow-reverse empty) empty)
(check-expect (slow-reverse (list 1 2 3)) (list 3 2 1))
(check-expect (slow-reverse (list 1 2 3 4 5)) (list 5 4 3 2 1))
```

| list length | `slow-reverse` | `my-reverse` |
|---|---|---|
| 10 | 55 cons/append steps | 10 cons steps |
| 100 | 5050 | 100 |
| 1000 | 500500 | 1000 |
| 100000 | ~5 × 10^9 | 100000 |

---

## 7. Worked example — tail-recursive factorial

Plain `factorial` has `n` pending multiplications on the stack. The accumulator version multiplies into `acc` on the way in and returns it at the end — same answer, flat stack:

```racket
;; factorial-acc : Nat Number -> Number
;; n! multiplied by acc ("product so far")
(define (factorial-acc n acc)
  (cond
    [(= n 0) acc]
    [else (factorial-acc (sub1 n) (* acc n))]))

(check-expect (factorial-acc 0 1) 1)
(check-expect (factorial-acc 5 1) 120)
(check-expect (factorial-acc 3 2) 12)

;; factorial : Nat -> Number
;; n! (wrapper; note the initial accumulator is 1, the
;; multiplicative identity — just as 0 was the additive one)
(define (factorial n) (factorial-acc n 1))

(check-expect (factorial 0) 1)
(check-expect (factorial 5) 120)
(check-expect (factorial 6) 720)
```

```
;; Trace of (factorial 5) = (factorial-acc 5 1):
;;
;;   (factorial-acc 4 (* 1 5))   ; 5
;;   (factorial-acc 3 (* 5 4))   ; 20
;;   (factorial-acc 2 (* 20 3))  ; 60
;;   (factorial-acc 1 (* 60 2))  ; 120
;;   (factorial-acc 0 (* 120 1)) ; 120
;;   120
```

Notice the initial accumulator pattern recurring: `0` for sum (additive identity), `1` for product/factorial (multiplicative identity), `empty` for reverse (identity element of append). The initial accumulator is *always* the answer for the smallest input.

---

## 8. Nuance — an accumulator need not be tail-recursive

Here's a function that threads a running total *and* builds an output list of running sums:

```racket
;; running-sums-acc : List-of-numbers Number -> List-of-numbers
;; running totals of lst, given current total acc
(define (running-sums-acc lst acc)
  (cond
    [(empty? lst) empty]
    [else (cons (+ acc (first lst))
                (running-sums-acc (rest lst) (+ acc (first lst))))]))

(check-expect (running-sums-acc empty 0) empty)
(check-expect (running-sums-acc (list 1 2 3) 0) (list 1 3 6))
(check-expect (running-sums-acc (list 5) 10) (list 15))

;; running-sums : List-of-numbers -> List-of-numbers
;; (list (sum of first 1) (sum of first 2) ... (sum of all))
(define (running-sums lst) (running-sums-acc lst 0))

(check-expect (running-sums empty) empty)
(check-expect (running-sums (list 1 2 3 4)) (list 1 3 6 10))
(check-expect (running-sums (list 10 20 30)) (list 10 30 60))
```

Trace:

```
;; Trace of (running-sums (list 1 2 3)):
;;
;;   (cons 1 (running-sums-acc (list 2 3) 1))
;;   (cons 1 (cons 3 (running-sums-acc (list 3) 3)))
;;   (cons 1 (cons 3 (cons 6 (running-sums-acc empty 6))))
;;   (cons 1 (cons 3 (cons 6 empty)))
;;   (list 1 3 6)
```

`running-sums-acc` carries state forward (`acc`), but the *output list* is still assembled on the way back out — the `cons` waits for the recursive call. So: it uses an accumulator, and it is **not** tail-recursive. The two ideas overlap but are not the same:

| | Threads state (accumulator) | Assembles answer on the way out |
|---|---|---|
| `sum` | no | yes (tail: no) |
| `sum-acc` | yes | no — tail recursive |
| `countdown-acc` | yes | no — tail recursive |
| `running-sums-acc` | yes | yes — NOT tail recursive |

An accumulator is about *carried state*; tail recursion is about *where the answer is assembled*. Being able to say which one a function uses, and why, is exactly the kind of nuance CS135 quizzes love.

---

## Gotchas

- **Wrong initial accumulator.** `sum3` starting with `1` instead of `0` makes every answer off by one. The initial value is the empty-input answer — derive it, don't guess it.
- **Forgetting the wrapper.** If callers must supply `acc`, the design leaks. The public signature is the wrapper's; the accumulator is an implementation detail.
- **cons order.** `(cons (first lst) acc)` reverses; `(cons n acc)` with a descending visit produces ascending output (see `countdown`). If the output comes out backwards, you're consing in the wrong visit order — don't patch it with a `reverse`, fix the visit order.
- **Tail-recursion ≠ faster in BSL, necessarily.** In the student languages the benefit is conceptual: flat stack, no pending work. The real payoff (constant memory, no stack overflow) shows up in real Racket and other languages — but the *shape* is what exams and interviews test.
- **`(or (empty? lst) ...)` short-circuits, `(+ ...)` doesn't.** When a base case needs a value, don't write an expression that evaluates it eagerly.
- **Don't "accumulate" when there's nothing to accumulate.** A Boolean "found so far" that never changes isn't an accumulator — it's a parameter that should be a local or a branch.

---

## Why this matters

Two reasons. First, memory: a tail-recursive function processes a million-element list in constant stack space; a non-tail one needs a million frames. Real languages (Racket, OCaml, Elixir, Scala) rely on this constantly — it's the difference between a program that runs and one that dies with a stack overflow on large data. Second, clarity: an accumulator makes the *invariant* of the computation explicit. `sum-acc`'s invariant — "`acc` is the sum of everything I've already seen" — is a one-line description of the whole function, and invariants are how you reason about non-trivial programs. You'll also meet accumulators again the moment you study imperative loops: `for` loops *are* accumulator recursion wearing a costume (`i` is the accumulator, the loop body is the recursive call).

## Fun hook

A `for` loop in Python, Java, or C is a tail-recursive accumulator function in a trench coat: `i` is the accumulator, the loop condition is the base case, and the loop body is the recursive call. When you write your first `for` loop after this course, you'll be able to point at it and say "that's `sum-acc` with different clothes." You already understand the machine; the languages are just dialects.

## Practice

→ `assignments.md`: P5 (rewrite `sum` and `length` in accumulator style), P6 (count-up — the reverse of countdown). Full solutions in `answers.md` + `solutions.rkt`.
