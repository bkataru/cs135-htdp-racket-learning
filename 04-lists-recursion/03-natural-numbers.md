# 04 — 03: Natural Numbers as Recursive Data

> **Language level:** BSL. Run with `racket 03-natural-numbers.rkt` — every
> expression prints; the printed values are the CLI proof.

## Learning goals

- Write the recursive data definition for a natural number: `0` or `(add1 Nat)`.
- See the template that mirrors it: check `zero?`, base case at `0`, recurse on `(sub1 n)`.
- Implement `factorial`, `sum-to`, `pow2`, `countdown`, `count-up`, `star-string`, and `rocket-line`.
- Appreciate that a *number* is just as much "recursive data" as a list — the same template idea works on both.
- Hand-evaluate a Nat-recursive function by substitution.
- Notice the base-case type rule again, this time when the output is a list (`countdown`).
- Understand that recursion only needs the argument to *move toward the base case* — `sub1` is a habit, not a requirement (`digit-sum`).

File 02 showed recursion on lists. This file shows recursion on the *simplest* recursive data of all — a plain number. Numbers come before lists in nature, so this is the natural place to feel the template pattern with the least machinery in the way.

---

## 1. The data definition: a natural number

A natural number — `0, 1, 2, 3, ...` — can be described the same way we described lists:

```racket
;; A Nat is one of:
;; - 0
;; - (add1 Nat)
```

Read the second line: "one more than a Nat." `5` is `(add1 4)`, which is `(add1 (add1 3))`, and so on down to `(add1 (add1 (add1 (add1 (add1 0)))))`. Every natural number is a finite chain of `add1`s ending in `0` — exactly the way every list is a finite chain of `cons`es ending in `empty`.

The parallel is worth making loud:

```text
List-of-numbers:   empty   |   (cons Number List-of-numbers)
Nat:                   0   |   (add1 Nat)

  base case:  empty             0
  builder:    cons              add1
  test:       empty?            zero?
  take apart: first / rest      sub1
```

Same skeleton, different clothes. If you understood file 02, you already understand 90% of this file — the rest is just meeting the cast.

### Why teach this at all?

Two reasons. First, some students find recursion on lists abstract — a list is invisible machinery. A number is something you've counted with since you were five; if you can see recursion in `5`, you can see it anywhere. Second, the syllabus explicitly wants you comfortable with "recursion on a simpler recursive structure than lists." `factorial` is the classic first recursive function in every programming course ever taught, and this is where it belongs.

---

## 2. The building blocks: `add1`, `sub1`, `zero?`

BSL gives us exactly three tools for Nat recursion:

```racket
(add1 0)                     ; 1
(add1 (add1 0))              ; 2
(add1 (add1 (add1 0)))       ; 3
(sub1 5)                     ; 4
(zero? 0)                    ; #true
(zero? 3)                    ; #false
(add1 (sub1 5))              ; 5
(sub1 (add1 5))              ; 5
```

*Output:* `1`, `2`, `3`, `4`, `#true`, `#false`, `5`, `5`.

`add1` is the constructor (like `cons`), `sub1` takes one step back toward `0` (like `rest` — but note: `sub1` works on *any* number, so on a `Nat` it's the "rest"), and `zero?` is the base-case test (like `empty?`). The last two lines show they cancel: `(add1 (sub1 5))` and `(sub1 (add1 5))` are both `5`.

---

## 3. The template

Mirror the data definition, exactly as before:

```racket
(define (nat-template n)
  (cond
    [(zero? n) "base case: the answer for 0"]
    [else "combine n with (nat-template (sub1 n))"]))
(nat-template 0)
(nat-template 5)
```

*Output:* `"base case: the answer for 0"`, `"combine n with (nat-template (sub1 n))"`.

Data definition two clauses → cond two branches. `0` → `(zero? n)` branch. The inner `Nat` in `(add1 Nat)` → `(nat-template (sub1 n))`. Compare to the list template:

```text
list template:                nat template:
(cond                         (cond
  [(empty? lst) ...]            [(zero? n) ...]
  [else (... (first lst)        [else (... n
             (f (rest lst)))])             (f (sub1 n)))]))
```

Termination is the same free argument: `(sub1 n)` is structurally smaller than `n`, and repeated `sub1`s must eventually reach `0`. No infinite descent is possible on natural numbers.

---

## 4. Worked example — `factorial`: the classic

**Problem.** Compute `n!` = `n × (n−1) × ⋯ × 2 × 1`, with the convention `0! = 1`.

**Design recipe.**

1. *Data:* `Nat`.
2. *Signature/purpose:* `factorial : Nat -> Number`. "Produces n! = n * (n-1) * ... * 1, with 0! = 1."
3. *Examples:* `(factorial 0)` → `1`; `(factorial 5)` → `120`.
4. *Template:* the two-branch Nat skeleton.
5. *Fill:* base case: `0! = 1` (the identity for multiplication again — same reasoning as `product` in file 02). Recursive case: `n! = n × (n−1)!`, so `(* n (factorial (sub1 n)))`.
6. *Test.*

```racket
;; factorial : Nat -> Number
;; produces n! = n * (n-1) * ... * 1, with 0! = 1
(check-expect (factorial 0) 1)
(check-expect (factorial 5) 120)
(define (factorial n)
  (cond
    [(zero? n) 1]
    [else (* n (factorial (sub1 n)))]))
(factorial 0)                ; 1
(factorial 5)                ; 120
```

*Output:* `1`, `120`.

**Full substitution trace:**

```text
(factorial 5)
= (* 5 (factorial 4))
= (* 5 (* 4 (factorial 3)))
= (* 5 (* 4 (* 3 (factorial 2))))
= (* 5 (* 4 (* 3 (* 2 (factorial 1)))))
= (* 5 (* 4 (* 3 (* 2 (* 1 (factorial 0))))))
= (* 5 (* 4 (* 3 (* 2 (* 1 1)))))     ; base case fires
= (* 5 (* 4 (* 3 (* 2 1))))
= (* 5 (* 4 (* 3 2)))
= (* 5 (* 4 6))
= (* 5 24)
= 120
```

The trace *is* the definition `n! = n × (n−1)!` unfolding. The base case `1` is the floor that stops the descent — with base case `0` (a common slip), the whole product would collapse to `0`. You now know exactly why the identity matters: the base value is the last thing the tower collapses onto.

### Why 0! = 1 and not 0?

`3! = 6`, `2! = 2`, `1! = 1` — and to keep the pattern `n! = n × (n−1)!` true at `n = 1`, we need `1! = 1 × 0!`, so `0!` must be `1`. It's the same identity argument as `product`'s base case: the factorial function is `product` over the list `'(1 2 ... n)`, and an empty product is `1`.

---

## 5. Worked example — `sum-to`: the triangle numbers

**Problem.** Add the numbers from `1` to `n`. `(sum-to 4)` → `1 + 2 + 3 + 4 = 10`.

**Recipe.**

1. *Data:* `Nat`.
2. *Signature/purpose:* `sum-to : Nat -> Number`. "Produces 1 + 2 + ... + n (and 0 for 0)."
3. *Examples:* `(sum-to 0)` → `0`; `(sum-to 4)` → `10`.
4. *Template.*
5. *Fill:* base case `0` (sum of nothing). Recursive case: `(+ n (sum-to (sub1 n)))`.
6. *Test.*

```racket
;; sum-to : Nat -> Number
;; produces 1 + 2 + ... + n (and 0 for 0)
(check-expect (sum-to 0) 0)
(check-expect (sum-to 4) 10)
(define (sum-to n)
  (cond
    [(zero? n) 0]
    [else (+ n (sum-to (sub1 n)))]))
(sum-to 0)                   ; 0
(sum-to 4)                   ; 10
```

*Output:* `0`, `10`.

**Substitution trace:**

```text
(sum-to 4)
= (+ 4 (sum-to 3))
= (+ 4 (+ 3 (sum-to 2)))
= (+ 4 (+ 3 (+ 2 (sum-to 1))))
= (+ 4 (+ 3 (+ 2 (+ 1 (sum-to 0)))))
= (+ 4 (+ 3 (+ 2 (+ 1 0))))
= (+ 4 (+ 3 (+ 2 1)))
= (+ 4 (+ 3 3))
= (+ 4 6)
= 10
```

The triangle numbers (1, 3, 6, 10, 15, ...) get their name from arranging dots in triangles — and the recursive definition `sum-to n = n + sum-to (n−1)` is the computer's way of stacking the rows. This function will reappear in the assignments disguised as `running-sum`.

---

## 6. Worked example — `pow2`: doubling your way up

**Problem.** Compute `2^n` without `expt`. `(pow2 5)` → `32`.

**Recipe.** Base case `1` (anything to the 0th power). Recursive case: `(* 2 (pow2 (sub1 n)))`.

```racket
;; pow2 : Nat -> Number
;; produces 2 to the power n
(check-expect (pow2 0) 1)
(check-expect (pow2 5) 32)
(define (pow2 n)
  (cond
    [(zero? n) 1]
    [else (* 2 (pow2 (sub1 n)))]))
(pow2 0)                     ; 1
(pow2 5)                     ; 32
```

*Output:* `1`, `32`.

**Substitution trace (compressed):**

```text
(pow2 5)
= (* 2 (pow2 4))
= (* 2 (* 2 (pow2 3)))
= (* 2 (* 2 (* 2 (pow2 2))))
= (* 2 (* 2 (* 2 (* 2 (pow2 1)))))
= (* 2 (* 2 (* 2 (* 2 (* 2 (pow2 0))))))
= (* 2 (* 2 (* 2 (* 2 (* 2 1)))))
= 32
```

Five doublings, five nested `* 2`s. `pow2` is a nice contrast with `factorial`: same template, but the recursive case ignores `n`'s *value* and just uses it as a counter. It's the template doing the counting for you.

---

## 7. Worked example — `countdown`: output is a list, base case is `empty`

**Problem.** Produce the list `(n n−1 ... 1)`. `(countdown 3)` → `'(3 2 1)`.

**Recipe.** The output is a `List`, so — per file 02's rule — the base case is `empty`, not `0`:

```racket
;; ---------- 7. countdown: Nat -> List-of-numbers ----------
;; base case is empty, because the OUTPUT is a list
(check-expect (countdown 0) empty)
(check-expect (countdown 3) (cons 3 (cons 2 (cons 1 empty))))
(define (countdown n)
  (cond
    [(zero? n) empty]
    [else (cons n (countdown (sub1 n)))]))
(countdown 0)                ; '()
(countdown 3)                ; (cons 3 (cons 2 (cons 1 '())))
(countdown 5)                ; (cons 5 (cons 4 (cons 3 (cons 2 (cons 1 '())))))
```

*Output:* `'()`, `(cons 3 (cons 2 (cons 1 '())))`, the 5-element chain.

**Substitution trace:**

```text
(countdown 3)
= (cons 3 (countdown 2))
= (cons 3 (cons 2 (countdown 1)))
= (cons 3 (cons 2 (cons 1 (countdown 0))))
= (cons 3 (cons 2 (cons 1 empty)))
= '(3 2 1)
```

Read the recursive case as a sentence: "the countdown from `n` is `n` followed by the countdown from `n−1`." The list is built front-to-back because that's the only direction `cons` knows, and the countdown is naturally descending — the two fit together perfectly. This is why `countdown` is easy: the recursion order (down) matches the output order (down). The next example shows the flip side.

---

## 8. Worked example — `count-up`: ascending order needs `append`

**Problem.** Produce the list `(1 2 ... n)`. `(count-up 4)` → `'(1 2 3 4)`.

**Recipe.** The recursion still descends (`sub1`), but the output must ascend. You can't `cons` onto the *back* of a list — `cons` only adds to the front. So the recursive case appends the new element at the end: `(append (count-up (sub1 n)) (cons n empty))`.

```racket
;; ---------- 8. count-up: build the list in increasing order ----------
(check-expect (count-up 0) empty)
(check-expect (count-up 4) (cons 1 (cons 2 (cons 3 (cons 4 empty)))))
(define (count-up n)
  (cond
    [(zero? n) empty]
    [else (append (count-up (sub1 n)) (cons n empty))]))
(count-up 0)                 ; '()
(count-up 4)                 ; (cons 1 (cons 2 (cons 3 (cons 4 '()))))
```

*Output:* `'()`, `(cons 1 (cons 2 (cons 3 (cons 4 '()))))`.

**Substitution trace:**

```text
(count-up 4)
= (append (count-up 3) '(4))
= (append (append (count-up 2) '(3)) '(4))
= (append (append (append (count-up 1) '(2)) '(3)) '(4))
= (append (append (append (append (count-up 0) '(1)) '(2)) '(3)) '(4))
= (append (append (append (append empty '(1)) '(2)) '(3)) '(4))
= (append (append (append '(1) '(2)) '(3)) '(4))
= (append (append '(1 2) '(3)) '(4))
= (append '(1 2 3) '(4))
= '(1 2 3 4)
```

The tower of `append`s builds the list right-to-left: the smallest elements are computed first and sit at the front. This function is the mirror image of `countdown`, and the pair together is the *whole* lesson in why `reverse` exists and why `my-reverse` (assignments) is a real algorithm: lists can only grow at the front.

---

## 9. Worked example — `star-string`: recursion builds strings, too

**Problem.** Produce a string of `n` asterisks. `(star-string 4)` → `"****"`.

**Recipe.** Strings and lists are cousins: a string is a chain of characters, and `string-append` glues a character-string onto the front the way `cons` glues an element onto a list. Base case: the empty string `""` (the string version of `empty` — the identity for `string-append`). Recursive case: `(string-append "*" (star-string (sub1 n)))`.

```racket
;; star-string : Nat -> String
(check-expect (star-string 0) "")
(check-expect (star-string 4) "****")
(define (star-string n)
  (cond
    [(zero? n) ""]
    [else (string-append "*" (star-string (sub1 n)))]))
(star-string 0)              ; ""
(star-string 4)              ; "****"
(star-string 7)              ; "*******"
```

*Output:* `""`, `"****"`, `"*******"`.

**Substitution trace:**

```text
(star-string 4)
= (string-append "*" (star-string 3))
= (string-append "*" (string-append "*" (star-string 2)))
= (string-append "*" (string-append "*" (string-append "*" (star-string 1))))
= (string-append "*" (string-append "*" (string-append "*" (string-append "*" (star-string 0)))))
= (string-append "*" (string-append "*" (string-append "*" (string-append "*" ""))))
= "****"
```

`star-string` is the string-shaped clone of `countdown`: same template, `""` for `empty`, `string-append` for `cons`. Notice how much of what you learned on lists transfers to strings with zero new ideas.

---

## 10. Worked example — `rocket-line`: a countdown that talks

**Problem.** Build the string `"3... 2... 1... LIFTOFF!"` from a starting `Nat`.

**Recipe.** Same template; the recursive case converts `n` to a string, appends the ellipsis and a space, then recurses. The base case is the mission's climax: `"LIFTOFF!"`. Watch how the base-case string ends up at the *end* of the result — recursion stacks the pieces in order, then the collapse assembles them.

```racket
;; ---------- 10. rocket-line: a countdown string for liftoff ----------
(check-expect (rocket-line 3) "3... 2... 1... LIFTOFF!")
(define (rocket-line n)
  (cond
    [(zero? n) "LIFTOFF!"]
    [else (string-append (number->string n) "... " (rocket-line (sub1 n)))]))
(rocket-line 0)              ; "LIFTOFF!"
(rocket-line 3)              ; "3... 2... 1... LIFTOFF!"
```

*Output:* `"LIFTOFF!"`, `"3... 2... 1... LIFTOFF!"`.

**Substitution trace:**

```text
(rocket-line 3)
= (string-append "3" "... " (rocket-line 2))
= (string-append "3" "... " (string-append "2" "... " (rocket-line 1)))
= (string-append "3" "... " (string-append "2" "... " (string-append "1" "... " (rocket-line 0))))
= (string-append "3" "... " (string-append "2" "... " (string-append "1" "... " "LIFTOFF!")))
= "3... 2... 1... LIFTOFF!"
```

The base case doesn't have to be a "nothing" value — it can be the *payload* of the recursion, the thing that makes the final answer interesting. `rocket-line` is just `star-string` with a more dramatic `""`.

---

## 11. Worked example — `digit-sum`: recursion without `sub1`

**Problem.** Sum the digits of a number. `(digit-sum 1234)` → `1 + 2 + 3 + 4 = 10`.

**Recipe.** Here's the twist: we do *not* recurse on `(sub1 n)`. We recurse on `(quotient n 10)` — the number with its last digit chopped off. `(remainder n 10)` gives that last digit. Is this still structural recursion on `Nat`? No — `(quotient 1234 10)` is `123`, which is not "one less than" `1234`. This is a *peek* at generative recursion (unit 07). What keeps it honest is the one rule that matters: **the recursive argument moves toward the base case.** `1234 → 123 → 12 → 1 → 0` strictly decreases, so it must terminate.

```racket
;; ---------- 11. digit-sum: recursion does NOT need sub1 ----------
;; it only needs the argument to move toward the base case
(check-expect (digit-sum 0) 0)
(check-expect (digit-sum 1234) 10)
(define (digit-sum n)
  (cond
    [(zero? n) 0]
    [else (+ (remainder n 10) (digit-sum (quotient n 10)))]))
(digit-sum 0)                ; 0
(digit-sum 1234)             ; 10
(digit-sum 999)              ; 27
```

*Output:* `0`, `10`, `27`.

**Substitution trace:**

```text
(digit-sum 1234)
= (+ (remainder 1234 10) (digit-sum (quotient 1234 10)))
= (+ 4 (digit-sum 123))
= (+ 4 (+ 3 (digit-sum 12)))
= (+ 4 (+ 3 (+ 2 (digit-sum 1))))
= (+ 4 (+ 3 (+ 2 (+ 1 (digit-sum 0)))))
= (+ 4 (+ 3 (+ 2 (+ 1 0))))
= 10
```

Each call peels the last digit and shrinks the number tenfold. The lesson generalizes: structural recursion (on lists, on Nat via `sub1`) gets termination *for free* from the data definition, but the deeper principle is just **make progress toward the base case** — anything that does that, in any step size, is a legitimate recursion.

---

## Gotchas

- **Base case is `0`, not `1`** — unless the problem says otherwise. `factorial` and `pow2` need `1` (identity), but `sum-to`, `countdown`, `count-up`, `star-string`, `rocket-line`, and `digit-sum` all bottom out at `0`. As always: the base value is decided by the *output type* and the combining operation, never by the input range.
- **`(sub1 n)` is a habit, not a law.** `digit-sum` recurses on `(quotient n 10)`. Any strictly-decreasing step is fine — but with non-`sub1` steps you inherit the obligation to argue termination.
- **`sub1` on `0` gives `-1`.** BSL is happy to compute it; your recursion is not. If a base case is missing or the test is `(zero? n)` but you call `(sub1 n)` on `0`, you'll descend into negative numbers forever (until Racket's stack gives out). The template prevents this; improvising invites it.
- **Output-is-a-list → base case is `empty`.** `countdown 0` is `empty`, not `0` — the same base-case-type rule as `double-all` in file 02. `(cons 0 ...)` would build a wrong list with a `0` parked in front.
- **Ascending lists need `append`, which costs.** `count-up` uses `append` in every recursive case, so it's quadratic in the length. `countdown` is linear. When performance matters (and in the `running-sum` assignment), the fix is threading information through a helper — a preview of accumulators.
- **`number->string` is required to glue numbers into strings.** `(string-append "3" "...")` errors if you pass the number `3` directly.
- **`factorial` grows fast.** `(factorial 20)` is `2432902008176640000` — exact, because BSL's arithmetic is exact for integers, but your patience for traces should not be.

## Why this matters

Recursion on numbers is the smallest possible stage for the biggest idea in the course: a function's shape mirrors its data's shape. `factorial` is the function that appears in the very first lecture of almost every programming course on earth, and by now you can see why it's the perfect introduction — no data structures, no pointers, just `n` and `n−1` and the template. And the number-template shows up for real in systems programming: counting loops, range generation, power series, digit processing (`digit-sum` is one line away from "does this credit-card number pass the Luhn check?"). Every `for` loop you'll ever write in another language is a disguised structural recursion on a natural number.

## Fun hook

Apollo-era flight software had a famous display: `T-10, 9, 8...` — a countdown as data. Your `rocket-line` is the same thing with better punctuation. And here's the genuinely weird bit: the computer that ran those countdowns was, in a very real sense, doing what `(countdown 3)` does — starting from a number and peeling one off at a time until the base case says *go*. Recursion isn't a programming trick; it's how countdowns actually work. You've been running recursive algorithms in your head every time you've counted backward from ten.

**Next:** `assignments.md` — twelve-plus problems from "build a list" to `running-sum`, then check your work against `answers.md` and `solutions.rkt`.
