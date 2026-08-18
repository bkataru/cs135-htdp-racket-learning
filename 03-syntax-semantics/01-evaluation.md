# Unit 03, File 01 — Syntax & Semantics: Evaluation as Substitution

**Companion file:** `01-evaluation.rkt` — every snippet below is copied from
that verified file. Run it yourself: `racket 01-evaluation.rkt`.
**Language level:** Beginning Student (BSL).
**Time:** ~45 min of the ~1.5h block.

---

## Learning goals

After this file you can:

1. Explain why BSL writes `(+ 2 3)` instead of `2 + 3`, and translate any
   infix arithmetic expression into prefix notation.
2. State the single rule *everything* obeys: `(operator operand ...)`.
3. Explain that evaluation is **substitution** — a function call becomes the
   function body with parameters replaced by arguments — and trace any small
   expression to a value by hand, one step per line.
4. Explain why BSL has no operator-precedence rules.
5. Read and write deeply nested expressions without losing your place, using
   DrRacket's parenthesis matching as the tool it is.

---

## 1. The one rule: everything is `(operator operand operand ...)`

BSL has exactly one syntax rule. There is no second rule for "operators", no
third for "functions", no fourth for "keywords". Everything you type is:

```
(thing thing thing ...)
```

The first thing inside the parentheses says **what to do**; everything after
it is the **input**. From the verified file:

```racket
(+ 1 2)                ; 1 + 2
(* 3 4)                ; 3 * 4
(- 10 3)               ; 10 - 3
(/ 10 2)               ; 10 / 2
(sqrt 16)              ; square root is a function like any other
(sqrt 2)               ; inexact result — fine
```

CLI output (this is the proof that the file ran):

```
3
12
7
5
4
#i1.4142135623730951
```

There is no `2 + 3` — it is always `(+ 2 3)`. No exceptions, ever, for any
operator, function, or keyword in the entire language. `sqrt` is not special
syntax; it is a function with the same shape as `+`. If you can read one
application, you can read every application.

### The infix → prefix translation table

| Infix (what you already know) | Prefix (BSL) | Reads as |
|---|---|---|
| `2 + 3` | `(+ 2 3)` | "add 2 and 3" |
| `10 - 3` | `(- 10 3)` | "subtract 3 from 10" |
| `3 * 4` | `(* 3 4)` | "multiply 3 and 4" |
| `10 / 2` | `(/ 10 2)` | "divide 10 by 2" |
| `-5` | `(- 5)` | "negate 5" — one operand |

Notice the last row: `-` with a single argument means *negate*. The operator
*is* the meaning; the argument count is part of the contract.

---

## 2. One operator, any number of operands

In infix, `+` takes exactly two operands. In BSL, a function takes as many as
you hand it:

```racket
(+ 1 2 3 4 5)          ; five operands at once
(* 2 2 2)              ; three operands
(- 10)                 ; one operand: negate
(/ 1 3)                ; exact fraction 1/3, NOT 0.333...
(+ 1/2 1/3)            ; exact rational arithmetic stays exact
```

Output:

```
15
8
-10
1/3
5/6
```

Two things worth pausing on:

- `(/ 1 3)` is the exact rational `1/3`, not `0.3333333...`. BSL does exact
  rational arithmetic natively — `1/2` and `1/3` are first-class numbers, not
  two integers performing a division.
- `(+ 1/2 1/3)` is `5/6`, computed exactly. This will surprise you once or
  twice coming from a float-only language, and it is a feature: no rounding
  errors in your arithmetic until you ask for inexact results.

---

## 3. No operator precedence — the parentheses ARE the precedence

Ask yourself: what does `2 + 3 * 4` mean? If you grew up with PEMDAS you said
`2 + 12 = 14` without thinking — but the *language* didn't tell you; a
separate convention outside the language did. Every infix language carries a
rulebook of precedence and associativity that you must memorize.

BSL refuses to play that game. There is no precedence because there is no
ambiguity: you write the grouping you mean, explicitly.

```racket
(+ 2 (* 3 4))          ; 2 + (3 * 4)
(* (+ 2 3) 4)          ; (2 + 3) * 4
(- (* 5 5) (* 4 4))    ; 25 - 16
(/ (+ 6 2) 2)          ; (6 + 2) / 2
(expt 2 10)            ; 2^10 — same shape as everything else
```

Output:

```
14
20
9
4
1024
```

These two expressions look superficially similar but mean different things:

```
(+ 2 (* 3 4))          (* (+ 2 3) 4)
     └──┬──┘                └──┬──┘
       12                      5
   └──────┬──────┘        └──────┬──────┘
          14                     20
```

The shape of the parentheses *is* the meaning. This eliminates an entire
category of bug — the `2 + 3 * 4` ambiguity literally cannot be expressed.

---

## 4. Every value is an expression

An expression is anything that *evaluates to a value*. A bare value evaluates
to itself:

```racket
42                     ; a number
3.14                   ; an inexact number
#true                  ; a boolean (shorthand: #t)
#false                 ; (shorthand: #f)
"hello"                ; a string
```

Output:

```
42
3.14
#true
#false
"hello"
```

This is the base case of the whole language. Every other expression — every
function call, every conditional — *reduces to* one of these.

---

## 5. `define` names a value

`define` is not an expression; it is a **definition** — it creates a name
that later expressions can use. Definitions have no value of their own; they
change what names exist.

```racket
(define pi-approx 3.14159)   ; "let pi-approx stand for 3.14159"
pi-approx                    ; now pi-approx IS an expression
(* 2 pi-approx)              ; and it composes like any other expression
(define course "CS135")
course
```

Output:

```
3.14159
6.28318
"CS135"
```

Note: `pi` itself is already defined by BSL, so you cannot re-define it — a
small taste of how the teaching language guards you. Your own names live
beside the built-ins.

---

## 6. `define` names a function

A function definition has the same outer shape with a twist — the name is
followed by the parameter list:

```racket
(define (double x) (* 2 x))
(double 5)
(double 21)
(double -3)
```

Read `(define (double x) (* 2 x))` out loud as: **"to compute `(double x)`,
compute `(* 2 x)`."** That sentence is the entire semantics of function
definition.

Output:

```
10
42
-6
```

Functions of several parameters, and functions calling other functions, have
the same shape:

```racket
(define (avg3 a b c) (/ (+ a b c) 3))
(avg3 1 2 3)
(avg3 10 20 30)

(define (greet name) (string-append "Hello, " name))
(greet "Aaron")
```

Output:

```
2
20
"Hello, Aaron"
```

---

## 7. Evaluation is substitution

This is the single most important idea in the entire unit — and arguably in
the whole course. **A BSL program does not "execute" in some magical runtime
sense. Every expression reduces by substitution, step by step, exactly like
algebra.**

To evaluate a function call:

1. Replace the call by the function's body.
2. Replace every parameter in that body by the argument you passed.
3. Repeat until only primitives remain.

### Worked example A: `(f 3)`

**Problem.** What does `(f 3)` produce, where `f` squares its input and adds
one?

**Design-recipe sketch.** Purpose: `f : Number -> Number`, `f(x) = x² + 1`.
Examples to verify against: `(f 3) = 10`, `(f 0) = 1`, `(f 2) = 5`.

**Code (verified).**

```racket
(define (f x) (+ (* x x) 1))
(f 3)
```

**Substitution trace (write this by hand before running!).**

```
   (f 3)
=  (+ (* 3 3) 1)      ; f's body, with x replaced by 3
=  (+ 9 1)            ; innermost first: 3 * 3
=  10
```

**Output:**

```
10
```

The `=` signs mean "evaluates to" — same symbol as algebra, same meaning.
Each line is one substitution or one primitive computation.

### Worked example B: two parameters

**Problem.** `g(x, y) = x² − y²`. Evaluate `(g 5 3)` and `(g 3 5)`.

**Code (verified).**

```racket
(define (g x y) (- (* x x) (* y y)))
(g 5 3)
;; trace:
;;   (g 5 3)
;; = (- (* 5 5) (* 3 3))
;; = (- 25 9)
;; = 16
(g 3 5)
;;   (g 3 5) = (- (* 3 3) (* 5 5)) = (- 9 25) = -16
```

**Output:**

```
16
-16
```

Note the discipline: the *same* `x` appears twice in the body, and *both*
occurrences become `5`. Substitution is simultaneous and complete — there is
no "first x, then x again" sequencing.

---

## 8. Substitution applies to every call, at any depth

Nothing about substitution changes when the arguments are themselves function
calls. You substitute the outer call, then keep substituting from the inside
out.

### Worked example C: composition of two functions

**Problem.** `sum-squares(a, b) = a² + b²`, built on a helper `square`.
Evaluate `(sum-squares 3 4)`.

**Code (verified).**

```racket
(define (square x) (* x x))
(define (sum-squares a b) (+ (square a) (square b)))
(sum-squares 3 4)
```

**Trace:**

```
   (sum-squares 3 4)
=  (+ (square 3) (square 4))     ; substitute sum-squares
=  (+ (* 3 3) (* 4 4))           ; substitute square, both calls
=  (+ 9 16)
=  25
```

**Output:**

```
25
```

There is no "function call stack" mystery here — yet. It is just
substitution, applied twice. When you meet recursion in later units,
*this* is the model you will reuse: recursion is not a new evaluation
mechanism, it is the same substitution rule applied repeatedly.

### Worked example D: the 3-4-5 triangle

**Problem.** `hypot(a, b) = √(a² + b²)`. Evaluate on a 3-4 right triangle.

**Code (verified).**

```racket
(define (hypot a b) (sqrt (+ (sqr a) (sqr b))))
(hypot 3 4)            ; a 3-4-5 right triangle
(hypot 5 12)
```

**Trace of `(hypot 3 4)`:**

```
   (hypot 3 4)
=  (sqrt (+ (sqr 3) (sqr 4)))
=  (sqrt (+ 9 16))
=  (sqrt 25)
=  5
```

**Output:**

```
5
13
```

### Worked example E: arithmetic inside the call

**Problem.** A store takes `pct` off `price`. `discount(100, 0.1)` should be
90. Evaluate.

**Code (verified).**

```racket
(define (discount price pct)
  (- price (* price pct)))
(discount 100 0.1)
```

**Trace:**

```
   (discount 100 0.1)
=  (- 100 (* 100 0.1))
=  (- 100 10)
=  90
```

**Output:**

```
90
```

---

## 9. `if`: exactly one condition, exactly two branches

Conditionals are expressions: they produce values. The shape is fixed —

```
(if <condition> <if-true> <if-false>)
```

— exactly one condition, exactly two branches, no more, no less.

```racket
(if (> 5 3) "yes" "no")
(define (abs-val x)
  (if (< x 0)
      (- x)
      x))
(abs-val -5)
(abs-val 5)
(abs-val 0)
```

Output:

```
"yes"
5
5
0
```

### Worked example F: tracing `if`

**Problem.** Evaluate `(abs-val -5)`.

**Trace:**

```
   (if (< -5 0) (- -5) -5)
=  (if #true (- -5) -5)     ; the condition reduces first
=  (- -5)                   ; only the true branch remains
=  5
```

**Output:**

```
5
```

### `if` is a special form: only one branch runs

Here is the subtle part. In an ordinary function call, *every argument is
evaluated before the call happens*. `if` is different — it is a **special
form** that evaluates the condition, then evaluates *only the branch it
chose*:

```racket
(if #false (/ 1 0) 42)      ; => 42, no "division by zero" error
```

Output:

```
42
```

If `if` were a normal function, the expression `(/ 1 0)` would be evaluated
before `if` ever ran, and the program would crash. It does not crash. The
un-chosen branch is *not* evaluated — it may even be nonsense, and the
program still works. This "laziness" of branches is why conditionals cannot
be ordinary functions, and it will matter again when you meet recursion:
the base case branch never runs the recursive branch's code.

---

## 10. `cond`: many branches, first `#true` question wins

Two branches is not enough for "negative / zero / positive". `cond` chains
any number of question-answer pairs:

```racket
(define (sign n)
  (cond
    [(< n 0) "negative"]
    [(= n 0) "zero"]
    [else "positive"]))
(sign -5)
(sign 0)
(sign 5)
```

Output:

```
"negative"
"zero"
"positive"
```

The square brackets are conventional (not required — but everyone uses them,
and DrRacket auto-inserts them). The questions are checked **top to bottom**;
the first question that is `#true` wins, and its answer is the whole value of
the `cond`. `else` is the always-true catch-all, and it belongs in the last
position.

### Worked example G: tracing `cond`

**Problem.** Evaluate `(sign 0)`.

**Trace:**

```
   (cond [(< 0 0) "negative"] [(= 0 0) "zero"] [else "positive"])
=  (cond [#false "negative"] [(= 0 0) "zero"] [else "positive"])
=  (cond [#false "negative"] [#true "zero"] [else "positive"])
=  "zero"
```

**Output:**

```
"zero"
```

Each line reduces one question. Note how the earlier `#false` questions are
skipped — their answers never run, exactly like the un-chosen branch of
`if`.

`cond` with an `else` catch-all handles ranges cleanly:

```racket
(define (grade score)
  (cond
    [(>= score 90) "A"]
    [(>= score 80) "B"]
    [(>= score 70) "C"]
    [else "F"]))
(grade 95)
(grade 82)
(grade 50)
```

Output:

```
"A"
"B"
"F"
```

Why is the order of the questions important here? Because `cond` picks the
*first* `#true`. If `[(>= score 80) "B"]` came before
`[(>= score 90) "A"]`, a 95 would be graded "B". The order is part of the
meaning — a fact you will exploit deliberately in later design recipes.

---

## 11. `check-expect`: let DrRacket verify your substitution

Once you have traced by hand, write the answer down as a `check-expect` so
DrRacket checks your work every time you press Run:

```racket
(check-expect (double 5) 10)
(check-expect (abs-val -7) 7)
(check-expect (sign 0) "zero")
(check-expect (g 5 3) 16)
(check-expect (sum-squares 3 4) 25)
(check-expect (hypot 3 4) 5)
```

Inexact results (floats from `sqrt` and friends) can carry rounding error, so
compare them with a tolerance using `check-within`:

```racket
(define (circle-area r) (* 3.14159 r r))
(check-within (circle-area 2) 12.56636 0.001)
(circle-area 2)        ; printed value for CLI proof
```

Output:

```
12.56636
```

Two notes on verification. First: `check-expect` reports pass/fail **only in
DrRacket's green/red feedback**; running `racket file.rkt` from the command
line exits 0 either way. That is why every file in this course ends with
top-level expressions that *print* their values — the printed values are the
real proof. Second: write the `check-expect`s *before* the body when you can;
the design recipe will make this a habit.

---

## 12. Parentheses discipline: read from the inside out

Deeply nested expressions are the one place beginners lose their footing.
The fix is a habit, not talent: **read from the innermost pair outward,
never left-to-right.** DrRacket helps: when the cursor touches any
parenthesis, the editor highlights its matching partner and shows the pair in
the status bar. Teach yourself to trust that indicator instead of counting
parens by eye — counting is error-prone; the editor never miscounts.

### Worked example H: one big nested expression

**Problem.** Evaluate `(+ (* 2 (+ 3 4)) (/ (- 10 2) 4))`.

**Code (verified).**

```racket
(+ (* 2 (+ 3 4)) (/ (- 10 2) 4))
```

**Trace (inside out):**

```
   (+ (* 2 (+ 3 4)) (/ (- 10 2) 4))
=  (+ (* 2 7) (/ 8 4))      ; two innermost pairs reduce first
=  (+ 14 2)
=  16
```

**Output:**

```
16
```

The same discipline applies inside function bodies. Each line of a
multi-line body is still one expression:

```racket
(define (fancy x)
  (+ (* (sqr x) x)     ; x^3
     (- x 1)))         ; + (x - 1)
(fancy 3)
```

**Trace:**

```
   (fancy 3)
=  (+ (* (sqr 3) 3) (- 3 1))
=  (+ (* 9 3) 2)
=  (+ 27 2)
=  29
```

**Output:**

```
29
```

Practical tips for parentheses:

- Type the opening paren *and* its closing paren together, then fill in —
  DrRacket auto-closes for you; let it.
- Keep one pair of parentheses per line in multi-line code, aligned by the
  operand (as in the `fancy` body above).
- When DrRacket's paren-match highlight jumps somewhere unexpected, you have
  an imbalance **before** the cursor — fix it there, don't keep typing.
- Never "fix" a red syntax error by adding random parens. Read the message;
  BSL's errors name the exact location.

---

## Gotchas

1. **`=` is not "equals" for everything.** `(= 3 3)` is `#true`, but `=`
   compares *numbers only*. Strings need `string=?`; general values need
   `equal?`. `(= "a" "a")` is a type error, not `#false`.
2. **`(define (f) ...)` with zero parameters is not legal BSL.** The teaching
   language requires at least one parameter. A "constant function" takes an
   argument it ignores. This trips people who translate from other languages.
3. **A function call still needs its parentheses.** If `double` is a
   function, then `double` is a *value* (the function itself); `(double 5)`
   is the *call*. Forgetting the parens is the "variable vs. application"
   confusion from the grammar.
4. **`-` with one operand negates.** `(- 5)` is `-5`, not `0`. The meaning
   of an operator depends on its arity.
5. **The un-chosen branch of `if` never runs.** This is a feature (see the
   `(/ 1 0)` demo) but it surprises people who expect eager evaluation
   everywhere.
6. **`cond` order matters.** First `#true` wins; `else` must be last. A
   mis-ordered `cond` is a silent logic bug, not an error.
7. **Exactness is the default.** `(/ 1 3)` is `1/3`, and decimal literals are
   read as exact rationals in BSL — see the grammar file for the demo.

---

## Why this matters

Every later unit — lists, trees, abstraction, generative recursion — runs on
this substitution model. When you trace a recursive function and watch it
"call itself", you are doing *exactly* the substitution you practiced here;
there is no separate recursion mechanism to learn. Students who can trace by
hand never fear recursion; students who skipped tracing guess. The hour you
spend writing `=` lines now pays for itself in every subsequent hour of the
course.

---

## Fun hook

The phrase "operator precedence" comes from arithmetic's grammar: *P*lease
*E*xcuse *M*y *D*ear *A*unt *S*ally — a mnemonic for a rulebook that every
infix language silently embeds. BSL's attitude is the programmer's joke made
real: **"I'm not saying there's no order of operations. I'm saying there are
no operations without order."** You never need to ask "what binds tighter,
`*` or `+`?" — the parentheses *are* the binding, drawn on the page. It is
the difference between reading a contract written in legalese and a contract
written as a tree. The tree is slower to read at first and never ambiguous,
which is the correct trade for a language designed to teach thinking, not to
save keystrokes.

---

*Next: `02-grammar.md` — the formal BSL grammar, and the language-level ladder
BSL → BSL+ → ISL → ISL+ → ASL.*
