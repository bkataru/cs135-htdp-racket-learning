# 07 — Generative Recursion: Assignments

Work these after reading the three concept files. **In-class** problems are meant to be done together with your tutor, talking through each design decision. **Homework** problems are on your own, with the design recipe written out for each. Solutions (with full termination arguments and traces) are in `answers.md` and runnable in `solutions.rkt`.

Rules of the game for this unit: every generative function you write must come with a **termination argument in prose** — measure, strict decrease, base case. Write it in a comment above the function, or it doesn't count.

---

## In-class

### P1. Classify: structural or generative?

For **each** of the six functions below, answer three questions:

1. Structural or generative recursion? One sentence of justification (what does the recursive call's argument look like?).
2. If generative: what is the termination measure, and why does it strictly decrease?
3. Is the cost linear, logarithmic, or exponential in the input size?

The functions (all copied from this unit's verified files — run them yourself if you want to see them work):

```racket
;; sum : List-of-numbers -> Number
;; total of all the numbers in lst
(define (sum lst)
  (cond
    [(empty? lst) 0]
    [else (+ (first lst) (sum (rest lst)))]))

(check-expect (sum empty) 0)
(check-expect (sum (list 1 2 3 4)) 10)
(check-expect (sum (list 10 20 30)) 60)

(sum (list 1 2 3 4))
```

```racket
;; contains? : List-of-any Any -> Boolean
;; is x anywhere in lst?
(define (contains? lst x)
  (cond
    [(empty? lst) #false]
    [(equal? (first lst) x) #true]
    [else (contains? (rest lst) x)]))

(check-expect (contains? empty 7) #false)
(check-expect (contains? (list 1 2 3) 2) #true)
(check-expect (contains? (list 1 2 3) 9) #false)
(check-expect (contains? (list "a" "b") "b") #true)

(contains? (list 1 2 3) 2)
(contains? (list 1 2 3) 9)
```

```racket
;; power-of-two? : Nat -> Boolean
;; is n a power of 2? (n >= 0; 1 = 2^0 counts as a power)
(define (power-of-two? n)
  (cond
    [(= n 0) #false]
    [(= n 1) #true]
    [(odd? n) #false]
    [else (power-of-two? (quotient n 2))]))

(check-expect (power-of-two? 0) #false)
(check-expect (power-of-two? 1) #true)
(check-expect (power-of-two? 2) #true)
(check-expect (power-of-two? 16) #true)
(check-expect (power-of-two? 18) #false)
(check-expect (power-of-two? 64) #true)
(check-expect (power-of-two? 100) #false)
(check-expect (power-of-two? 1024) #true)
(check-expect (power-of-two? 6) #false)

(power-of-two? 16)
(power-of-two? 18)
```

```racket
;; gcd-mine : Nat Nat -> Nat
;; greatest common divisor of a and b (b >= 0, not both 0)
(define (gcd-mine a b)
  (cond
    [(= b 0) a]
    [else (gcd-mine b (remainder a b))]))

(check-expect (gcd-mine 12 8) 4)
(check-expect (gcd-mine 1071 462) 21)
(check-expect (gcd-mine 48 18) 6)
(check-expect (gcd-mine 17 5) 1)
(check-expect (gcd-mine 60 60) 60)
(check-expect (gcd-mine 100 0) 100)
(check-expect (gcd-mine 24 18) 6)

(gcd-mine 12 8)
(gcd-mine 1071 462)
(gcd-mine 17 5)
```

```racket
;; bsearch : List-of-numbers Number -> Boolean
;; is target in lst? (requires: lst sorted ascending)
(define (bsearch lst target)
  (cond
    [(empty? lst) #false]
    [else
     (local [(define mid-pos (quotient (length lst) 2))
             (define mid (list-ref lst mid-pos))]
       (cond
         [(= mid target) #true]
         [(< target mid) (bsearch (take-n lst mid-pos) target)]
         [else (bsearch (drop-n lst (add1 mid-pos)) target)]))]))

(check-expect (bsearch empty 5) #false)
(check-expect (bsearch (list 1 3 5 7 9) 5) #true)
(check-expect (bsearch (list 1 3 5 7 9) 7) #true)
(check-expect (bsearch (list 1 3 5 7 9) 1) #true)
(check-expect (bsearch (list 1 3 5 7 9) 9) #true)
(check-expect (bsearch (list 1 3 5 7 9) 4) #false)
(check-expect (bsearch (list 1 3 5 7 9) 0) #false)
(check-expect (bsearch (list 1 3 5 7 9) 10) #false)
(check-expect (bsearch (list 5) 5) #true)
(check-expect (bsearch (list 5) 3) #false)

(bsearch (list 1 3 5 7 9) 5)
(bsearch (list 1 3 5 7 9) 4)
(bsearch (list 1 3 5 7 9) 0)
```

```racket
;; sqrt-approx : Number -> Number
;; square root of n, accurate to within 0.001 (requires n > 0)
(define (sqrt-approx n)
  (local [(define (improve guess) (/ (+ guess (/ n guess)) 2))
          (define (good-enough? guess) (< (abs (- (sqr guess) n)) 0.001))
          (define (try guess)
            (if (good-enough? guess) guess (try (improve guess))))]
    (try 1)))

(check-within (sqrt-approx 25) 5 0.01)
(check-within (sqrt-approx 4) 2 0.01)
(check-within (sqrt-approx 2) 1.41421356 0.01)
(check-within (sqrt-approx 100) 10 0.01)
(check-within (sqrt-approx 0.25) 0.5 0.01)
(check-within (sqrt-approx 2.25) 1.5 0.01)

(sqrt-approx 25)
(sqrt-approx 2)
```

Hint: the last one is a trick question in a different way — it terminates, but *not* because any measure shrinks.

### P2. Power of three

Write `power-of-three?` from scratch, following the design recipe. Do **not** look at `power-of-two?` while you write it; compare afterwards.

```
;; power-of-three? : Nat -> Boolean
;; is n a power of 3? (n >= 0; 1 = 3^0 counts)
```

Examples: `(power-of-three? 1)` → `#true`; `(power-of-three? 81)` → `#true`; `(power-of-three? 12)` → `#false`; `(power-of-three? 27)` → `#true`; `(power-of-three? 30)` → `#false`.

Then write the termination argument in prose, and trace `(power-of-three? 81)` by substitution.

### P3. Euclid's gcd

Write `gcd-mine` implementing the Euclidean algorithm, and test it on `(24, 18)`, `(1071, 462)`, `(17, 5)`, `(100, 0)`.

```
;; gcd-mine : Nat Nat -> Nat
;; greatest common divisor of a and b (b >= 0, not both 0)
```

- Trace `(gcd-mine 24 18)` by substitution, showing the generated pair at every step.
- Write the termination argument in **exactly one sentence**, naming the measure and why it shrinks. (One sentence forces you to find the cleanest statement — this is the skill CS135 exams test.)

### P4. Collatz steps

The Collatz sequence: start at `n`; while `n > 1`, replace `n` by `n/2` if it is even, `3n+1` if it is odd. Write `collatz-steps`, which counts how many steps `n` takes to reach 1.

```
;; collatz-steps : Nat -> Number
;; number of steps for n to reach 1 (n >= 1)
```

Examples: `(collatz-steps 1)` → `0`; `(collatz-steps 2)` → `1`; `(collatz-steps 3)` → `7` (3 → 10 → 5 → 16 → 8 → 4 → 2 → 1); `(collatz-steps 27)` → `111`.

Then the uncomfortable question: **write the termination argument.** If you can't, say exactly why you can't — in prose, as precisely as you can. (This is a real, famous, unsolved problem. Think about what a measure would have to be, and what happens to `3n+1`.)

### P5. Accumulator rewrites

Rewrite both of these in accumulator style (with a wrapper), and trace `(sum-acc (list 1 2 3) 0)`:

- `sum : List-of-numbers -> Number` becomes an engine `sum-acc : List-of-numbers Number -> Number` plus a wrapper `sum3 : List-of-numbers -> Number`.
- `my-length : List-of-any -> Number` becomes `my-length-acc : List-of-any Number -> Number` plus a wrapper `my-length : List-of-any -> Number`.

Your `my-length` must satisfy `(my-length (list "a" "b" "c" "d"))` → `4`. For each one, say in one sentence **why** the accumulator version's call stack stays flat (what is the definition of a tail call?).

### P6. Count-up

Write `count-up`, the *inverse* of `countdown` from file 02:

```
;; count-up : Nat -> List-of-numbers
;; (list 1 2 ... n), or empty when n = 0
```

Examples: `(count-up 3)` → `(list 1 2 3)`; `(count-up 5)` → `(list 1 2 3 4 5)`.

Use an accumulator that builds the list. Before you code: `cons` adds to the front — so which element must be consed *first* to end up with `1` first in the output? Trace `(count-up 3)` and compare your trace with the `countdown` trace from the notes.

---

## Homework

### P7. Generalize: `is-power-of?`

Write the general version:

```
;; is-power-of? : Nat Nat -> Boolean
;; is n a power of b? (n >= 0, b >= 2)
```

Examples: `(is-power-of? 1 5)` → `#true`; `(is-power-of? 81 3)` → `#true`; `(is-power-of? 64 4)` → `#true`; `(is-power-of? 128 4)` → `#false`; `(is-power-of? 12 3)` → `#false`; `(is-power-of? 0 2)` → `#false`.

Your `power-of-three?` from P2 should now be a one-line wrapper: `(define (power-of-three? n) (is-power-of? n 3))` — verify it still passes P2's tests. Termination argument in prose, of course.

### P8. Binary search from scratch

Write `bsearch` yourself (no peeking at file 03) — you may write `take-n`/`drop-n` helpers or use a different approach. Include `check-expect`s for: empty list, target at each end, target in the middle, target missing between elements, target missing below/above the whole list, single-element list.

```
;; bsearch : List-of-numbers Number -> Boolean
;; is target in sorted lst? (requires: lst sorted ascending)
```

Then write the **termination argument in full prose** (measure, strict decrease, base case), and a short comment on what would happen if the halves accidentally *included* the middle element.

### P9. All subsets

Write `all-subsets` (you may reuse `add-x-to-each` from file 03 or write your own helper).

```
;; all-subsets : List-of-any -> List-of-lists
;; every subset of lst (order of the answers does not matter)
```

- Verify `(length (all-subsets lst))` = `2^n` for lists of size 0 through 6.
- Termination argument in prose.
- **Design question (prose):** the number of answers doubles with every element. Where exactly does that doubling happen in your code — which line is responsible?

### P10. Fast exponentiation

Write `power-fast` and confirm it agrees with `expt` on `(2, 10)`, `(3, 5)`, `(2, 20)`, `(7, 2)`, `(10, 5)`.

```
;; power-fast : Number Nat -> Number
;; b to the n-th power via repeated squaring
```

- Trace `(power-fast 2 10)` by substitution.
- Termination argument in prose.
- **Explain in one sentence** why an odd step is always followed by an even step, and why that means the call count is `O(log n)` rather than `O(n)`.

### P11. The termination essay (prose)

Write a short essay (5–8 sentences) answering all three parts:

1. For `power-of-two?`, `gcd-mine`, and `bsearch-range`, name the measure and state why each recursion strictly decreases it.
2. For `sqrt-approx`, explain why **no** measure on the input works, and what kind of argument it gets instead (convergence). What quantity shrinks there, if not the input?
3. For `collatz-steps`, explain why no one can write a termination argument at all — and what the Collatz conjecture claims. Why is "it stops for every number I tried" not a termination argument?

### P12. Challenge: merge sort

Merge sort is the classic divide-and-conquer generative recursion: split the list in half, sort each half recursively, merge the two sorted halves. Write both helpers and the sort:

```
;; merge : List-of-numbers List-of-numbers -> List-of-numbers
;; merge two sorted lists into one sorted list
```

```
;; merge-sort : List-of-numbers -> List-of-numbers
;; sort lst ascending
```

Examples: `(merge (list 1 3 5) (list 2 4 6))` → `(list 1 2 3 4 5 6)`; `(merge-sort (list 3 1 4 1 5 9 2 6))` → `(list 1 1 2 3 4 5 6 9)`; `(merge-sort (list 9 8 7 6 5 4 3 2 1 0))` → `(list 0 1 2 3 4 5 6 7 8 9)`.

Deliverables: both functions, tests, a substitution trace of `(merge (list 1 3) (list 2))`, a termination argument for `merge-sort` (why is each half strictly shorter?), and a one-sentence claim about how many calls `merge-sort` makes on a list of length `n` (think about halving).
