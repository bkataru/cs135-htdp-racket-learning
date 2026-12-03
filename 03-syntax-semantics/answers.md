# Unit 03: Syntax and Semantics: Answers

Every coding answer here is verified in `solutions.rkt`. Run it with
`racket solutions.rkt`. Trace answers are shown as full substitution chains;
work through each one on paper *before* reading this file.

---

## In-class

### 1. Prefix translation

| # | Infix | Prefix | Value |
|---|---|---|---|
| 1 | `2 + 3` | `(+ 2 3)` | `5` |
| 2 | `4 * 5 - 2` | `(- (* 4 5) 2)` | `18` |
| 3 | `(6 + 2) / 2` | `(/ (+ 6 2) 2)` | `4` |
| 4a | `2 + (3 * 4)` | `(+ 2 (* 3 4))` | `14` |
| 4b | `(2 + 3) * 4` | `(* (+ 2 3) 4)` | `20` |
| 5 | `(10 / 2) + 3` | `(+ (/ 10 2) 3)` | `8` |

The point of row 4: two *different* infix readings are two *different* BSL
expressions. There is no ambiguity to resolve: you wrote the grouping.

### 2. Hand-trace `(double 7)` and `(double -4)`

`double(x) = 2x`, body `(* 2 x)`:

```
   (double 7)
=  (* 2 7)        ; body of double, x ↦ 7
=  14

   (double -4)
=  (* 2 -4)
=  -8
```

Verified output: `14`, `-8`.

### 3. Hand-trace `(+ (* 2 3) (- 10 4))`

```
   (+ (* 2 3) (- 10 4))
=  (+ 6 (- 10 4))     ; the two innermost pairs reduce first
=  (+ 6 6)
=  12
```

Which reduces first? Both innermost pairs, `(* 2 3)` and `(- 10 4)`, are
at equal depth, so they reduce before the outer `+`. Reading inside-out
(File 01, section 12) is the rule; left-to-right is not.

### 4. Hand-trace `(g 5 3)` and `(g 3 5)`

`g(x, y) = x² − y²`, body `(- (* x x) (* y y))`:

```
   (g 5 3)
=  (- (* 5 5) (* 3 3))    ; both x's ↦ 5, both y's ↦ 3
=  (- 25 9)
=  16

   (g 3 5)
=  (- (* 3 3) (* 5 5))
=  (- 9 25)
=  -16
```

The signs differ because the roles swap: with `(g 5 3)` the square of the
*first* argument is subtracted from; with `(g 3 5)` it is the square of the
*second*. Substitution is simultaneous: the same parameter name, wherever
it appears in the body, gets the same argument.

### 5. Hand-trace `(sign 0)`

`sign` picks the first `#true` question:

```
   (sign 0)
=  (cond [(< 0 0) "negative"] [(= 0 0) "zero"] [else "positive"])
=  (cond [#false "negative"] [(= 0 0) "zero"] [else "positive"])
=  (cond [#false "negative"] [#true "zero"] [else "positive"])
=  "zero"
```

1. `(sign -2)` → `"negative"`: the first question `(< -2 0)` is `#true`
   immediately, so no other question is even checked.
2. If `[else ...]` came first, every input would take the else branch:
   `cond` picks the *first* `#true` question, and `else` is always `#true`.
   `else` must be last: its position is part of the contract.

### 6. Spot-the-error (round 1)

1. **`(f)`: wrong arity.** `f` is a one-parameter function; `(f)` is an
   application with zero arguments. The application form
   `(<expression> <expression> ...)` has as many arguments as the function
   demands. Fix: `(f 4)` → `16`.
2. **Missing closing paren.** `(define (h x) (+ x 1)` never closes the
   definition. Parens must balance. Fix: `(define (h x) (+ x 1))`, then
   `(h 5)` → `6`.
3. **Wrong equality.** `=` is numeric equality only; `(= "a" "a")` is a type
   error. Strings compare with `string=?`. Fix: `(string=? "a" "a")` →
   `#true`.
4. **`if` needs two branches.** `(if cond then)` is grammatically incomplete:
   the shape is `(if <condition> <if-true> <if-false>)`, no more, no less.
   Fix: `(if (> 5 3) "yes" "no")` → `"yes"`.
5. **Unbound variable.** `y` is not in any bucket; it was never defined.
   Every variable must be bound by a definition before use. Fix: add
   `(define y 10)` (or bind `x` to `y`'s value), then `y` → `10`.

### 7. `area-of-circle`

```racket
(define (area-of-circle r) (* 3.14159 r r))
(check-within (area-of-circle 2) 12.56636 0.01)
(check-within (area-of-circle 1) 3.14159 0.01)
```

`(area-of-circle 2)` → `12.56636`. Note `check-within` (not `check-expect`):
the product of inexact-ish computations can carry rounding error, so compare
with a tolerance.

### 8. `hypotenuse`

```racket
(define (hypotenuse a b) (sqrt (+ (sqr a) (sqr b))))
(check-expect (hypotenuse 3 4) 5)
(check-expect (hypotenuse 5 12) 13)
(check-expect (hypotenuse 0 0) 0)
```

`(hypotenuse 3 4)` → `5`, `(hypotenuse 5 12)` → `13`. These are exact
integers (perfect squares), so `check-expect` is fine here; `check-within`
is only needed when the result is inexact.

---

## Homework

### 9. Full traces of composition

`sum-squares(a, b) = a² + b²` via helper `square`:

```
   (sum-squares 3 4)
=  (+ (square 3) (square 4))     ; substitute sum-squares
=  (+ (* 3 3) (* 4 4))           ; substitute square, both calls
=  (+ 9 16)
=  25
```

The lesson: two substitutions in sequence, the outer function first, then
the helper calls. Neither step introduces a new rule; both are the same
"replace call by body with arguments in place" move.

`discount(price, pct) = price − price·pct`:

```
   (discount 100 0.1)
=  (- 100 (* 100 0.1))
=  (- 100 10)
=  90
```

### 10. Vocabulary classification

| Token | Bucket | Why |
|---|---|---|
| `42` | primitive | a number; evaluates to itself |
| `x` | variable | a name bound by `define` |
| `(+ x 1)` | application | `(` + expression + expression + `)` |
| `(define x 5)` | definition | binds a name; produces no value |
| `(sqrt 16)` | application | the trick one: it is an application **whose function position is a variable** (`sqrt`). The whole is an application, and `sqrt` by itself is a variable |
| `#true` | primitive | a boolean |
| `"hello"` | primitive | a string |
| `(first '(1 2 3))` | application | function `first` applied to a list literal |
| `'apple` | primitive | a symbol: the quote makes it a literal |
| `(cond ...)` | conditional expression | a special form; grammatically an expression, but not one of the three forms |

The trap was row 5: `(sqrt 16)` is *one* thing, an application, even
though `sqrt` inside it is a variable. Classification is about the whole
token as written, not its parts. (Row 10 is the second trap: `cond` is an
expression but it is not primitive, variable, or application; it is the
special-form escape hatch the grammar needs for lazy branches.)

### 11. Grammar from memory

```
<program>  ::= <definition> ... <expression> ...
<expression> ::= <primitive> | <variable> | (<expression> <expression> ...)
<primitive> ::= a number | #true | #false | a string | a symbol
```

1. **Yes, technically: BSL's actual top-level rule interleaves
   definitions and expressions (`def-or-expr ...`), so `(+ 1 2)` followed
   by `(define x 5)` runs fine.** However, referring to `x` *before*
   `(define x 5)` errors ("reference to an identifier before its definition"),
   and putting definitions before expressions is strict CS135 style.
2. **`(define x 5)` is not an expression** and produces no value. It only
   extends the set of names, which is why the grammar separates
   definitions from expressions instead of treating them uniformly.
3. **`if`/`cond` cannot be ordinary functions** because functions evaluate
   *all* arguments before the call, and conditionals must evaluate *only*
   the chosen branch. The proof: `(if #false (/ 1 0) 42)` → `42`. If `if`
   were a function, `(/ 1 0)` would evaluate first and crash. So they are
   special forms: the language itself knows how to evaluate them lazily.

### 12. Language levels

1. BSL → BSL+ → **ISL** → **ISL+** → ASL.
2. BSL+ unlocks **quote list literals**: `'(1 2 3)` is legal in BSL+ but a
   syntax error in BSL. (This whole solutions file depends on it. See the
   `'(...)` everywhere in problems 12 through 15.)
3. `lambda` unlocks at **ISL+**; `local` at **ISL**; `set!` at **ASL**.
4. CS135 starts in BSL because the level *is* the curriculum: (a) errors
   are precise because the language is small: every red message points at
   a real mistake, not a feature you haven't learned; (b) shortcuts like
   `map`/`lambda` are unavailable until the hand-written templates are
   boring, so the design recipe gets real practice; (c) the substitution
   model from File 01 stays valid at every level, so nothing has to be
   un-learned later.

### 13. Spot-the-error (round 2)

1. **`(define (f) 42)` is illegal**: BSL demands at least one parameter.
   Fix: ignore a parameter, `(define (always-42 x) 42)`, then
   `(always-42 0)` → `42`.
2. **`(total '(1 2 3))` does not error, and that is the bug.** It computes
   `(+ 1 2)` = `3` and silently ignores the third element. BSL cannot catch
   this because the code is type-correct: `first` and `rest` work on any
   non-empty list. Only the design-recipe discipline catches it: write
   `check-expect`s for the *intended* contract first:
   `(check-expect (total '(1 2 3)) 6)` fails, and you see the bug.
3. **`cond` with a single `[question answer]` pair is not a complete
   decision**: when the question is `#false` there is no answer to take.
   Fix: add `[else "small"]`: `(cond [(> 5 3) "big"] [else "small"])` →
   `"big"`.
4. **`number->string` was backwards.** `(string-append "a" "b")` is already
   a string; converting it *to* a number is nonsense. The fix is to not
   convert at all: `(string-append "a" "b")` → `"ab"`. (The mirror-image
   pattern, `(number->string n)` inside `string-append`, is the correct
   one when you *do* have a number.)
5. **`'(1 2 3)` is BSL+ only.** In a BSL file it is a syntax error; the fix
   is to switch the language level (or write `(list 1 2 3)`).
6. **`(if #true 1)` has one branch.** Shape is `(if c t f)`; fix:
   `(if #true 1 2)` → `1`.

### 14. `day-type`

```racket
(define (day-type n)
  (cond
    [(or (= n 6) (= n 7)) 'weekend]
    [else 'weekday]))
(check-expect (day-type 7) 'weekend)
(check-expect (day-type 6) 'weekend)
(check-expect (day-type 3) 'weekday)
(check-expect (day-type 1) 'weekday)
```

Output: `'weekend`, `'weekend`, `'weekday`. Two design notes: the output is
a **symbol** (`'weekend`), not a string. Symbols are for program-internal
labels; and the condition groups 6 *or* 7 with `or`, keeping the question
list short and readable. If the `[else ...]` line were first, every day
would be `'weekday`. Order matters (see problem 5).

### 15. Lists with BSL+ literals

1. The cons chain behind `'(1 2 3)`:

```racket
(cons 1 (cons 2 (cons 3 empty)))
```

`'(1 2 3)` is pure sugar for exactly this; the reader expands it before the
program runs.

2. Evaluations:

```
   (first '(7 8 9))              → 7
   (rest '(7 8 9))               → (list 8 9)
   (first (rest (rest '(1 2 3)))) → 3
```

`rest` returns a *list*; `first` returns an *element*. The third line
navigates two `rest`s down, then takes the first element: innermost first:
`(rest '(1 2 3))` → `(list 2 3)`, `(rest (list 2 3))` → `(list 3)`,
`(first (list 3))` → `3`.

3. `total-3`:

```racket
(define (total-3 lst)
  (+ (first lst)
     (first (rest lst))
     (first (rest (rest lst)))))
```

`(total-3 '(5 8 3))` → `16`, `(total-3 '(1 2 3))` → `6`. The pattern
`(rest (rest ...))` is mechanical. You will replace it with recursion in
the lists unit.

### 16. The lazy branch

1. `if` is a special form: it evaluates the condition, then evaluates
   **only** the branch it chose. `(if #false (/ 1 0) 42)` picks the false
   branch, so `(/ 1 0)` is never evaluated and the program returns `42`. If
   `if` were an ordinary function, eager argument evaluation would compute
   `(/ 1 0)` *before* calling `if`: division by zero, crash.
2. My trap-branch demos (yours will differ. Anything with an error in the
   un-chosen branch works):

```racket
(if #false (/ 1 0) "safe")         ; => "safe", my trap-branch demo
(if #true (sqr 10) (first 42))     ; => 100, the broken branch never runs
```

The second one is nastier: `(first 42)` is a type error, and it still never
runs. Only the chosen branch's cost is paid.

### 17. Trace a multi-line body

`fancy(x) = x³ + (x − 1)`, body `(+ (* (sqr x) x) (- x 1))`:

```
   (fancy 3)
=  (+ (* (sqr 3) 3) (- 3 1))
=  (+ (* 9 3) 2)
=  (+ 27 2)
=  29

   (fancy 0)
=  (+ (* (sqr 0) 0) (- 0 1))
=  (+ (* 0 0) -1)
=  (+ 0 -1)
=  -1
```

2. The whole body is **one** expression: the single outer `(+ ...)` pair
   wraps both lines. The paren tree is

```
         (+ ... )
        /        \
   (* ... x)   (- x 1)
   /  |  \
(sqr x) x
```

   One root application (`+`), two operand subtrees. The line breaks are
   pure formatting. The grammar doesn't see newlines.

3. At `x = 0`: `(sqr 0) = 0`, so the first term is `(* 0 0) = 0`; the
   second term is `(- 0 1) = -1`. `0 + (-1) = -1`. The terms do not cancel.
   They are different powers, and at 0 one vanishes while the other is
   `-1`. The printed value `-1` confirms the trace.

---

## After-action review

If you got every problem, you now own: prefix notation, the substitution
model, the three expression forms, the special-form status of conditionals,
the level ladder, and `'()` literals. The next unit (whatever follows in the
course sequence) will build on exactly these, especially the substitution
traces, which are the same tool you will use to reason about recursion.
