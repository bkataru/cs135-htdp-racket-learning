# Unit 03, File 02: Syntax & Semantics: The BSL Grammar and the Language Levels

**Companion file:** `02-grammar.rkt`. Every snippet below is copied from
that verified file. Run it yourself: `racket 02-grammar.rkt`.
**Language level:** Beginning Student with List Abbreviations (BSL+).
**Time:** ~45 min of the ~1.5h block.

---

## Learning goals

After this file you can:

1. Write down the entire BSL grammar from memory: a program is definitions
   followed by expressions; an expression is a primitive, a variable, or a
   function application.
2. Classify any token you type (`42`, `x`, `(+ x 1)`, `(define x 5)`) into
   exactly one grammatical bucket.
3. Explain what each language level unlocks (BSL → BSL+ → ISL → ISL+ → ASL)
   and why CS135 climbs that ladder instead of starting in full Racket.
4. Explain why teaching languages are *deliberately crippled*, and why that
   is a kindness, not a limitation.
5. Use the BSL+ non-empty quote list abbreviation (`'(1 2 3)`) confidently.

---

## 1. The BSL grammar in one line

A grammar is a precise description of which strings are valid programs. The
entire grammar of BSL fits in four lines (from the verified file's header
comment):

```racket
;; <program>  ::= <definition> ... <expression> ...
;;
;; <expression> ::= <primitive>
;;                | <variable>
;;                | (<expression> <expression> ...)
;;
;; <primitive> ::= a number | #true | #false | a string | a symbol
;;
;; Everything you type falls into one of these buckets. No exceptions.
```

Read the `::=` as "is made of" and `|` as "or". So:

- A **program** is conventionally written as definitions followed by
  expressions (`<definition> ... <expression> ...`). Formally, BSL's
  grammar allows definitions and expressions to interleave
  (`def-or-expr ...`), though referencing a name *before* its `define`
  fails as undefined; putting all definitions first is clean CS 135 style.
- An **expression** is exactly one of three things: a primitive, a variable,
  or a function application.
- A **primitive** is a value with no name: a number, a boolean, a string, or
  a symbol.

That's it. The whole language. Everything else you will ever write (structs,
conditionals, recursion) is sugar or composition over these three expression
forms. When something confuses you, ask: *which bucket is this in?*

### The parse tree of a program

Every program has a tree shape. Here is the tree for a tiny program:

```
program
├── (define (double x) (* 2 x))     ← a definition
└── (double 21)                     ← an expression
        ├── double                  ← a variable (the function name)
        └── 21                      ← a primitive (a number)
```

And the expression `(+ (* 2 3) 4)` is a tree where the operands are
themselves expressions:

```
        (+ ... 4)
         /     \
      (* 2 3)  4
      /  |  \
     2   3   (primitives)
```

"Reading inside out" from File 01 is just walking this tree bottom-up. The
grammar *is* the tree; the parentheses are the tree's drawing.

---

## 2. Expression form 1: primitives

A primitive is a value that evaluates to itself. It is the base case of
evaluation: substitution stops here. The verified file demos one of each:

```racket
42                     ; a number
3.14                   ; a decimal (exact rational 157/50 in BSL)
1/2                    ; an exact rational
-7                     ; a negative number
#true                  ; a boolean
"racket"               ; a string
'apple                 ; a symbol: note the quote mark
'banana                ; another symbol
'carrot
```

Output:

```
42
3.14
0.5
-7
#true
"racket"
'apple
'banana
'carrot
```

| Kind | Examples | Looks like | Used for |
|---|---|---|---|
| Number | `42`, `3.14`, `1/2` | plain digits | arithmetic |
| Boolean | `#true`, `#false` | hash-prefixed | decisions |
| String | `"racket"` | double quotes | text you display |
| Symbol | `'apple` | quote-prefixed word | tags / enum-like labels |

The difference between `"apple"` (string) and `'apple` (symbol) is a classic
first-semester confusion: a string is *text you show a person*; a symbol is a
*label the program compares*. `'apple` is not a variable reference. The
quote makes it a literal.

---

## 3. Expression form 2: variables

A variable is a name whose value was established by a definition. Evaluating
a variable means looking up its value. That lookup is one substitution step.

```racket
(define x 10)
x                      ; variable: evaluates to 10
(* x 2)
(+ x 5)
(define y 20)
y
(* x y)
(quotient y x)         ; variables compose inside applications
```

Output:

```
10
20
15
20
200
2
```

Trace one line to see the substitution in action:

```
   (* x y)
=  (* 10 20)      ; x ↦ 10, y ↦ 20  (the lookup)
=  200
```

Variables only mean something *because* a definition bound them. Typing an
unbound name is an error. BSL says the name is "used before its
definition", which is the grammar's way of saying the name is not in any
bucket yet.

---

## 4. Expression form 3: function application

The third form is the one with parentheses: `(<expression> <expression> ...)`.
The first sub-expression must evaluate to a *function*; the rest are the
arguments.

```racket
(sqrt 16)
(string-append "ab" "cd")
(symbol=? 'apple 'apple)
(+ x 1)                ; + is a primitive function; x is a variable
(max 3 1 4)
(string-length "syntax")
(number->string 42)    ; convert, don't concatenate
(odd? 5)
```

Output:

```
4
"abcd"
#true
11
4
6
"42"
#true
```

Notice what the grammar says about the first position: it is an *expression*,
not a "function keyword". `+` is a variable bound to a function; `sqrt` is a
variable bound to a function. There is no special "operator syntax" anywhere.
The very first example in File 01 now has a precise explanation: `(+ 1 2)` is
the application form with `+` in the function position.

---

## 5. Definitions: a program is definitions followed by expressions

Two kinds of definition, same outer shape:

```racket
(define greeting "hello")               ; value definition
greeting
(define (shout s) (string-append s "!")) ; function definition
(shout greeting)
;; BSL gotcha: (define (f) ...) with ZERO parameters is not legal in
;; BSL: the teaching level demands at least one parameter. A
;; "constant function" therefore ignores its argument:
(define (always-42 x) 42)                ; constant function
(always-42 0)                            ; => 42
```

Output:

```
"hello"
"hello!"
42
```

- `(define name value)` binds a name to a value.
- `(define (name param ...) body)` binds a name to a *function*; the body
  is an expression that may use the parameters.
- Definitions produce **no value** themselves; they only extend the set of
  names. That is why the grammar separates them from expressions.

The zero-parameter gotcha is worth repeating: in many languages `() => 42`
is fine, but BSL requires `(define (always-42 x) 42)`. The parameter is
ignored. This is one of the small, deliberate strictnesses of the teaching
language.

### Worked example A: classify these tokens

**Problem.** Put each of these into its grammatical bucket: `42`, `x`,
`(+ x 1)`, `(define x 5)`, `(sqrt 16)`, `#true`.

**Solution.**

| Token | Bucket | Why |
|---|---|---|
| `42` | primitive | a number, evaluates to itself |
| `x` | variable | a name bound by a definition |
| `(+ x 1)` | application | `(` + expression + expression + `)` |
| `(define x 5)` | definition | binds a name, not an expression at all |
| `(sqrt 16)` | application | function `sqrt` applied to `16` |
| `#true` | primitive | a boolean |

**Check in the file:** every row appears in `02-grammar.rkt` and evaluates
exactly as classified.

---

## 6. Conditionals are expressions too

The grammar says an expression is a primitive, a variable, or an application.
So where do `if` and `cond` fit? Answer: they are special forms, baked into
the language rather than defined as functions. And **they produce
values**, so they can appear anywhere an expression can, including inside an
application's argument list.

```racket
(if #true 1 2)
(define (clamp-to-zero x) (if (< x 0) 0 x))
(clamp-to-zero -5)
(clamp-to-zero 3)
(clamp-to-zero 0)
(define (day-type n)
  (cond
    [(or (= n 6) (= n 7)) 'weekend]
    [else 'weekday]))
(day-type 6)
(day-type 3)
```

Output:

```
1
0
3
0
'weekend
'weekday
```

`(if #true 1 2)` is an expression whose value is `1`. It occupies the same
grammatical slot as `42` or `x`. That single fact is why you can write
functions whose *bodies* are conditionals: the body is "one expression", and
a conditional is an expression.

### Worked example B: why can't `if` be a function?

**Problem.** Explain why `if` must be a special form rather than an ordinary
function.

**Design-recipe sketch.** Functions evaluate all their arguments before the
call. Suppose `if` were a function `my-if(cond, then, else)`; then evaluating
`(my-if #false (/ 1 0) 42)` would evaluate `(/ 1 0)` *before* the call, and
crash. The verified file demos that the real `if` does not:

```racket
(if #false (/ 1 0) 42)      ; => 42, no "division by zero" error
```

**Output:**

```
42
```

**Conclusion.** `if` cannot be a function, because functions are eager
(all arguments evaluated) and `if` needs lazy branches (only the chosen one
evaluated). Special forms are how the language buys laziness where it needs
it. This is the same argument that puts `define` and `cond` in the special
category.

---

## 7. Expressions compose: every operand may itself be an expression

Because every sub-slot of an application is itself an expression, you can
nest to arbitrary depth. Composition is the engine of all interesting
programs:

```racket
(+ (sqr 3) (sqr 4))
(define (area-of-circle r) (* 3.14159 r r))
(area-of-circle 2)
(string-append (number->string (area-of-circle 2)) " cm^2")
```

Output:

```
25
12.56636
"314159/25000 cm^2"
```

### Worked example C: the exactness surprise

**Problem.** Why does `(string-append (number->string (area-of-circle 2)) " cm^2")`
print `"314159/25000 cm^2"` instead of `"12.56636 cm^2"`?

**Design-recipe sketch.** `number->string` converts a number to its string
form. But *which* number? In BSL, a decimal literal is read as an **exact
rational**: `3.14159` *is* `314159/100000`. So `(area-of-circle 2)` is the
exact `314159/25000`, printed as `12.56636` by the display printer, but
converted by `number->string` to its rational form. The verified file pins
this down:

```racket
(exact? 3.14)              ; => #true (a rational, not a float)
(exact? 2.0)               ; => #true, even "2.0" is exact
(exact? (sqrt 2))          ; => #false, computed roots are inexact
(number->string 12.56636)  ; the rational form: "314159/25000"
```

**Output:**

```
#true
#true
#false
"314159/25000"
```

**Conclusion.** Exactness is the default in BSL; only computed operations
like `sqrt` produce inexact values. This is why `check-within` exists (floats
carry rounding error) and why `number->string` can surprise you: it reports
the *exact* value, which is not always the pretty decimal you typed.

---

## 8. BSL+ unlock: quote makes list literals

The header of this file uses the **BSL+** reader
(`htdp-beginner-abbr-reader.ss`). The `+` buys exactly one thing: the quote
abbreviation. In plain BSL you must build a list with `(list 1 2 3)`; in BSL+
you may write `'(1 2 3)` and the reader expands it for you.

```racket
'(1 2 3)
'(a b c)
'((1 2) (3 4))         ; lists of lists: nested data, no nesting cost
(empty? '())
(first '(7 8 9))
(rest '(7 8 9))
(first '((1 2) (3 4)))
(cons 1 '(2 3))
(equal? '(1 2) (list 1 2))   ; quote is pure sugar for list
(length '(1 2 3 4))
(list-ref '(10 20 30) 1)
(member? 2 '(1 2 3))
```

Output:

```
(list 1 2 3)
(list 'a 'b 'c)
(list (list 1 2) (list 3 4))
#true
7
(list 8 9)
(list 1 2)
(list 1 2 3)
#true
4
20
#true
```

### Worked example D: quote is sugar

**Problem.** Show that `'(1 2 3)` and `(list 1 2 3)` are the same data.

**Trace.** The reader rewrites `'(1 2 3)` to `(list 1 2 3)` before the
program even runs:

```
   (equal? '(1 2) (list 1 2))
=  (equal? (list 1 2) (list 1 2))     ; reader expansion
=  #true
```

**Output:**

```
#true
```

The output `(list 1 2 3)` (rather than `'(1 2 3)`) is the display printer
showing you the expanded form. The abbreviation is gone by the time values
print. Notice `'(a b c)` prints as `(list 'a 'b 'c)`: the quote marks stay on
the symbols (they are part of the symbol literals) but the outer list
abbreviation is expanded.

---

## 9. The language-level ladder: BSL → BSL+ → ISL → ISL+ → ASL

DrRacket's "Choose Language" menu offers a ladder of teaching languages.
Each rung adds exactly a few constructs and forbids everything from higher
rungs. From the verified file's comment tour:

```racket
;; BSL  : numbers, booleans, strings, symbols, define, if/cond,
;;        structs, cons: the whole course until lists get easy
;; BSL+ : adds quote abbreviations '(1 2 3)      <- you are here
;; ISL  : adds local, map, filter, foldr, and first-class functions
;;        in more places
;; ISL+ : adds lambda (anonymous functions)
;; ASL  : adds mutation (set!), almost never reached in CS135
```

| Level | Full name | Unlocks | Syllabus block that lives here |
|---|---|---|---|
| BSL | Beginning Student | primitives, `define`, `if`/`cond`, structs, `cons`, `check-expect` | Simple Data, Structured Data, Lists |
| BSL+ | … with List Abbreviations | quote literals `'(1 2 3)` | Lists (once literals beat `cons` chains) |
| ISL | Intermediate Student | `local`, `map`, `filter`, `foldr` | Abstraction, higher-order functions |
| ISL+ | … with `lambda` | anonymous functions | Abstraction Through Local Definitions |
| ASL | Advanced Student | mutation `set!`, more of full Racket | rarely reached |

The ladder maps exactly onto the course's syllabus order: you cannot write
`'(1 2 3)` until lists exist, cannot write `map` until you've written the
recursive templates by hand, cannot write `lambda` until functions are
first-class in your head. **The language level is the curriculum enforced as
syntax.**

### Worked example E: which level do you need?

**Problem.** You want to write `'(1 2 3)`. What is the minimum level?

**Solution.** BSL+. Plain BSL rejects the quote abbreviation with a syntax
error; BSL+ accepts it, as the whole of section 8 demonstrates. Similarly,
`lambda` demands ISL+, `local` demands ISL, and `set!` demands ASL. You can
always tell from the error message *which rung you are standing on*.

---

## 10. Why teaching languages are deliberately crippled

This is the question to be able to answer out loud: **why not just start
Aaron in full Racket?** The answer is that the cage *is* the teaching.

1. **Errors point at your actual mistake.** In full Racket, `(first 42)`
   might muddle through or produce a stack of confusing machinery. In BSL,
   the error names the exact type mismatch, because the language has fewer
   features, the error has fewer places to hide. Every red message is a
   precise diagnosis.
2. **No un-learnable shortcuts.** If `lambda` existed in week 1, a student
   would copy-paste it without understanding, and the design recipe's
   training wheels would be gone. BSL *refuses* the shortcut, so the
   recursive templates must be written by hand until they are boring. *Then*
   the level unlocks the abstraction that replaces them.
3. **The levels scaffold the mental model.** Evaluation-as-substitution
   (File 01) stays true at every level; each level only adds new *values* and
   new *ways to compose*. A student who masters BSL substitution has a
   correct model of ISL+, because the model never changes. The language
   merely grows.
4. **Strictness is a feature, not a bug.** BSL is stricter about type errors
   than full Racket (the study guide notes this explicitly: a missing base
   case gives a clear "not a valid input" error rather than silent nonsense).
   Strict early = fluent later.

The verified file's closing comment says it plainly:

```racket
;; Trying (lambda (x) x) or (local ...) in THIS file is a syntax
;; error, deliberately. The teaching levels reject what you have not
;; learned yet, so an error points at your actual mistake instead of
;; a feature you do not know. That is the point of crippled teaching
;; languages: the cage is the teaching.
```

---

## 11. A tiny program using everything so far

A grammar is only useful if programs *are* its sentences. Here is a complete
BSL+ program: a definition of data, a function, two calls, and six checks.

```racket
(define prices '(5 8 3))
(define (total-3 lst)
  (+ (first lst)
     (first (rest lst))
     (first (rest (rest lst)))))
(total-3 prices)
(total-3 '(1 2 3))
```

Output:

```
16
6
```

### Worked example F: tracing the tiny program

**Problem.** Evaluate `(total-3 '(5 8 3))` by substitution.

**Trace.**

```
   (total-3 '(5 8 3))
=  (total-3 (list 5 8 3))                    ; quote expands
=  (+ (first (list 5 8 3))
      (first (rest (list 5 8 3)))
      (first (rest (rest (list 5 8 3)))))    ; body, lst replaced
=  (+ 5 (first (list 8 3)) (first (rest (list 8 3))))
=  (+ 5 8 (first (list 3)))
=  (+ 5 8 3)
=  16
```

**Output:**

```
16
```

Every step is either the quote expansion, a body substitution, or a
primitive reduction, the *same* three rules from File 01. Nothing new was
needed to understand this program; that is the payoff of a small grammar.

And the checks, also verified:

```racket
(check-expect (day-type 7) 'weekend)
(check-expect (day-type 1) 'weekday)
(check-expect (first '(1 2 3)) 1)
(check-expect (rest '(1 2 3)) (list 2 3))
(check-expect (total-3 '(5 8 3)) 16)
(check-expect (equal? '(1 2) (list 1 2)) #true)
```

---

## Gotchas

1. **`(define (f) ...)` is illegal in BSL/BSL+.** The grammar demands at
   least one parameter. Use a value definition or an ignored parameter
   instead.
2. **`'(1 2 3)` is a BSL+ feature.** In plain BSL it is a syntax error. If
   you get that error, check which level DrRacket is set to.
3. **Quote is not "make a list of symbols".** `'(1 2 3)` gives numbers and
   `'(a b c)` gives symbols. Quote makes a literal of whatever follows.
   `'((1 2) (3 4))` is a literal nested list.
4. **`number->string` reveals exactness.** A decimal you typed may convert
   to a rational form like `"314159/25000"`. That is not a bug, it is the
   exact value.
5. **Definitions produce no value.** `(define x 5)` is not an expression and
   has no value; only the *names it creates* do. Keep definitions before
   expressions as CS135 style (and never reference a variable above its `define`).
6. **`+`, `sqrt`, `first` are all the same grammatical thing**: variables
   bound to functions, used in the application form. There is no "operator"
   bucket.
7. **The first element of an application must be a function.** `(5 3)` is a
   syntax error: `5` is a primitive, not callable. The grammar enforces
   this at evaluation time.

---

## Why this matters

The grammar gives you a *filing system* for every error message you will
ever see. "Unexpected `)`" → you violated the application form. "Used before
definition" → you referenced a variable that was never bound. "Expected a
function" → you put a primitive in the function position. When Aaron meets
`lambda` in the abstraction unit, the one-sentence explanation will be: "it
is an expression whose value is a function. The application form finally
lets the first slot be a *computed* value." The grammar you learn today makes
that sentence obvious instead of mysterious. And the level ladder explains
the *why* of the entire curriculum: every week you climb one rung, and each
rung is exactly the set of features you are now ready to misuse responsibly.

---

## Fun hook

The teaching-language ladder is the only place in programming where
"features" are treated like dessert you haven't earned. Most tools hand you
everything at once; BSL hands you a small, perfect machine and says *master
this, then I'll give you the next part*. It is the difference between
learning to drive in a go-kart on a closed track and being handed the keys to
a Formula 1 car on a highway. The go-kart cannot go fast, but it can teach
you *everything about steering*, and when the kart finally becomes a
racecar, you discover you already know how to drive it. CS135's entire
philosophy is: build the go-kart until it bores you, then unlock the engine.

---

*Back: `01-evaluation.md` (evaluation as substitution). Next: `assignments.md`,
hand-traces, spot-the-error, vocabulary, and small programs, with full
solutions in `answers.md`.*
