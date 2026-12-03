# Unit 03: Syntax and Semantics: Assignments

**Rules of the game.** Predict everything *by hand on paper first*, then
check in DrRacket / with `racket file.rkt`. The hand prediction is the
learning; the machine check is the feedback. Problems marked 🔥 are the
challenge tier. Solutions live in `answers.md` (and `solutions.rkt` for the
coding ones). No peeking until you have committed to an answer.

---

## In-class (do together, predict → type → compare)

### 1. Prefix translation (warm-up)

Write each infix expression as a BSL expression, then evaluate by hand:

1. `2 + 3`
2. `4 * 5 - 2`
3. `(6 + 2) / 2`
4. `2 + 3 * 4`: write it **both** ways: `2 + (3*4)` and `(2+3) * 4`.
5. `10 / 2 + 3`

Signature: none needed, bare expressions. Expected style: `(+ 2 3)`.

### 2. Hand-trace a one-parameter function

Given

```racket
(define (double x) (* 2 x))
```

trace `(double 7)` by substitution, one `=` line per step, all the way to a
number. Then trace `(double -4)`. Write your two traces on paper before
checking in DrRacket.

### 3. Hand-trace a nested expression

Trace `(+ (* 2 3) (- 10 4))` step by step. Which sub-expression reduces
first, and why? (Hint: File 01, section 12, inside out.)

### 4. Hand-trace a two-parameter function

Given

```racket
(define (g x y) (- (* x x) (* y y)))
```

1. Trace `(g 5 3)`.
2. Trace `(g 3 5)`.
3. Explain in one sentence why the two answers differ in sign.

### 5. Hand-trace a `cond`

Given

```racket
(define (sign n)
  (cond
    [(< n 0) "negative"]
    [(= n 0) "zero"]
    [else "positive"]))
```

1. Trace `(sign 0)` completely (show the `#false`/`#true` reductions).
2. What does `(sign -2)` produce? Just answer, no trace needed.
3. What would change if the `[else ...]` line came first? Explain in one
   sentence.

### 6. Spot-the-error (round 1)

Each snippet has exactly one problem. Find it, say what grammatical bucket
the broken piece falls into, and write the fixed line.

1. `(define (f x) (* x x))` then `(f)`, intended to compute `(f 4)`.
2. `(define (h x) (+ x 1)`: one parenthesis is missing.
3. `(= "a" "a")`, intended to check whether two strings are equal.
4. `(if (> 5 3) "yes")`, intended to print `"yes"` when `5 > 3`.
5. `(define x 10)` then `y`, intended to evaluate to `10`.

### 7. Small program: circle area

Write `area-of-circle : Number -> Number` (input: radius; output: `π r²`
using `3.14159`). Include 2 `check-within` tests with tolerance `0.01`.
Example I/O: `(area-of-circle 2)` should be about `12.56636`.

### 8. Small program: hypotenuse

Write `hypotenuse : Number Number -> Number` for a right triangle with legs
`a` and `b`. Include 3 `check-expect`s. Example I/O: `(hypotenuse 3 4)` → `5`.

---

## Homework (do solo; bring traces to the next session)

### 9. 🔥 Full trace of function composition

Given

```racket
(define (square x) (* x x))
(define (sum-squares a b) (+ (square a) (square b)))
```

Write the complete substitution trace of `(sum-squares 3 4)`: every line,
including the intermediate `(square ...)` calls. Then do the same for
`(discount 100 0.1)` where

```racket
(define (discount price pct)
  (- price (* price pct)))
```

### 10. Vocabulary classification

Classify each token as **primitive**, **variable**, **application**, or
**definition**. (One of the six is a trick: it is two things at once,
depending on how you read it.)

1. `42`
2. `x`
3. `(+ x 1)`
4. `(define x 5)`
5. `(sqrt 16)`
6. `#true`
7. `"hello"`
8. `(first '(1 2 3))`
9. `'apple`
10. `(cond [#true 1] [else 2])`

### 11. Grammar from memory

Write the full BSL grammar (program → definitions + expressions; expression
→ primitive | variable | application) from memory, then answer:

1. Can a program contain an expression before a definition? Test it in
   BSL, then compare with referring to a defined variable *above* its `define`.
2. Is `(define x 5)` an expression? What value does it produce?
3. Where do `if` and `cond` fit in the grammar, and why can't they be
   ordinary functions? (Use the `(/ 1 0)` argument.)

### 12. Language levels

1. Fill in the blank: BSL → BSL+ → ___ → ___ → ASL.
2. What exactly does BSL+ unlock? Give one example expression that works in
   BSL+ but is a syntax error in BSL.
3. Which level unlocks `lambda`? Which unlocks `local`? Which unlocks `set!`?
4. Explain in 2 to 3 sentences why CS135 does *not* start in full Racket.

### 13. Spot-the-error (round 2)

Each has one problem. Fix it and justify with the grammar.

1. `(define (f) 42)` then `(f)`, intended constant function.
2. `(define (total lst) (+ (first lst) (first (rest lst))))` called as
   `(total '(1 2))`. Hmm, wait: does this actually have a bug? Test it, and
   explain what `(total '(1 2 3))` computes (bug: it *silently ignores* the
   third element; explain why BSL cannot catch this).
3. `(cond [(> 5 3) "big"])`: missing the else/other branch.
4. `(number->string (string-append "a" "b"))`: type mismatch; fix by
   converting the *string* to a number? No, rethink: what did you intend?
5. `'(1 2 3)` typed into a file whose language level is BSL (not BSL+).
6. `(if #true 1)`: count the branches.

### 14. Small program: day of the week

Write `day-type : Number -> Symbol`. Input a day number (1 = Monday …
7 = Sunday); output `'weekend` for 6 and 7, `'weekday` otherwise. Include 4
`check-expect`s. Example I/O: `(day-type 7)` → `'weekend`,
`(day-type 3)` → `'weekday`. (This one is in `02-grammar.rkt`. Write it
yourself from the spec first, then compare.)

### 15. Lists with BSL+ literals

1. Write the `cons` chain that builds the same data as `'(1 2 3)`.
2. Evaluate by hand: `(first '(7 8 9))`, `(rest '(7 8 9))`,
   `(first (rest (rest '(1 2 3))))`.
3. Write `total-3 : List-of-numbers -> Number` (sum of exactly three
   elements) and test it on `'(5 8 3)` and `'(1 2 3)`.

### 16. 🔥 The lazy branch

1. Explain, in your own words, why `(if #false (/ 1 0) 42)` produces `42`
   instead of crashing. What would happen if `if` were an ordinary function?
2. Write your own "trap-branch" expression: a conditional whose un-chosen
   branch contains something that would be an error, and whose chosen branch
   is a value. Verify it runs.

### 17. 🔥 Trace a multi-line body

Given

```racket
(define (fancy x)
  (+ (* (sqr x) x)     ; x^3
     (- x 1)))         ; + (x - 1)
```

1. Trace `(fancy 3)` completely.
2. The body has two lines but is *one* expression. Which pair of
   parentheses makes it one expression? Draw the paren tree.
3. Trace `(fancy 0)`. Which term is zero, and why does the other term not
   cancel it?

---

**Checklist before moving on.** You can do all of the following without
looking anything up: translate infix → prefix; trace a 2-parameter function
by substitution; classify any token into its grammar bucket; name what each
language level unlocks; explain why `if` is a special form; use `'()`
literals. If any of these still feels shaky, redo the matching section of
Files 01 and 02 before the next session.
