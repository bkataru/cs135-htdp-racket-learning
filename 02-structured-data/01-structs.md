# 01 — Structs: `define-struct` and Friends

**File:** `01-structs.rkt` (run it: `racket 01-structs.rkt`) · **Time:** ~1.5 h

## Learning Goals

By the end of this lesson you can:

- Explain what a struct is: a **bundle of named fields** treated as one value.
- Write `(define-struct NAME (f1 f2 ...))` and predict the **four** functions it generates.
- Use the constructor (`make-NAME`), selectors (`NAME-f1`, …), and predicate (`NAME?`) correctly.
- Write **data definition comments** that document what a struct represents.
- Write functions that consume a struct by pulling out its fields with selectors.
- Write functions that **produce** a struct by calling the constructor.
- Build **structs holding structs** (a segment made of two points) and reach through the nesting.
- Explain why structs are **immutable values** and what that means for your code.

## The Big Picture: Why Structs?

So far every value you've met is a single thing: a number, a string, a boolean, a
symbol. But real programs deal with *objects* — a book has a title AND an author
AND a page count. A location has an x AND a y. An employee has a name AND a
salary AND a department.

You could juggle three separate values:

```racket
;; The WRONG way -- three loose values, nothing ties them together:
;;   (define book-title-1 "Dune")
;;   (define book-author-1 "Frank Herbert")
;;   (define book-pages-1 412)
```

…but then a function that wants "a book" has no way to say so, and nothing stops
you from accidentally mixing `book-author-1` with `book-pages-2`. The fix: make
**one value** that holds all the pieces. That's exactly what a struct is.

> **Analogy.** A struct is a labelled drawer organizer: the struct type is the
> organizer, each field is a drawer with a label, and a *specific struct value*
> is the organizer filled with contents. You never reach in blindly — you read
> the drawer by its label.

## 1. `define-struct`: One Line, Four Functions

The entire trick of this unit fits on one line:

```racket
(define-struct point (x y))
;; A Point is a (make-point Number Number)
;; interp. an (x, y) location in 2D space
;; Fields: point-x, point-y

(make-point 3 4)            ; constructor
(point-x (make-point 3 4))  ; selector
(point-y (make-point 3 4))  ; selector
(point? (make-point 3 4))   ; predicate
(point? 5)                  ; predicate on the wrong kind of value
(point? "origin")
```

This prints, in order: `(make-point 3 4)`, `3`, `4`, `#true`, `#false`, `#false`.

`define-struct` is *purely mechanical*: it reads the name and the field list and
writes four function definitions for you. Memorize the pattern — there is no
logic to it:

```racket
;; define-struct NAME (f1 f2 ...) auto-creates:
;;   make-NAME   -- constructor  (builds a struct value)
;;   NAME-f1 ... -- selectors    (pull a field back out)
;;   NAME?       -- predicate    (ask "is this a NAME?")
```

| `define-struct` | constructor | selectors | predicate |
|---|---|---|---|
| `point (x y)` | `make-point` | `point-x point-y` | `point?` |
| `rect (width height)` | `make-rect` | `rect-width rect-height` | `rect?` |
| `book (t a p)` | `make-book` | `book-title book-author book-pages` | `book?` |
| `segment (s e)` | `make-segment` | `segment-start segment-end` | `segment?` |
| `circle (radius)` | `make-circle` | `circle-radius` | `circle?` |
| `employee (n s d)` | `make-employee` | `employee-name employee-salary employee-department` | `employee?` |

Each of the four generated names is just the struct name with a prefix
(`make-`), a suffix (`-field`), or a question mark (`?`). If you can read
`define-struct`, you can predict all four names for *any* struct.

### What each generated function does

- **Constructor** `(make-point 3 4)` — *builds* a new struct value from the
  field values, in field order. The result prints as `(make-point 3 4)`, which
  is nice: the printed form is exactly the expression you'd type to build it.
- **Selectors** `(point-x p)` — *take apart*: given a point, give back the x
  field. One selector per field, named `point-x`, `point-y`, etc.
- **Predicate** `(point? v)` — *ask a question*: is `v` a point? Returns
  `#true` or `#false`. On any other kind of value — numbers, strings, other
  structs — it returns `#false`, it never errors.

### The data definition comment (read this carefully)

The line

```racket
;; A Point is a (make-point Number Number)
```

is a **data definition**: it says "every value of this type is produced by
`make-point` applied to two numbers." The second line

```racket
;; interp. an (x, y) location in 2D space
```

is the **interpretation**: what the fields *mean* in the real world. Writing
these comments is not busywork — the interpretation is how you (and the grader)
decide whether a function's behavior is right. A `(make-point 3 4)` is
meaningless until someone says "3 is x, 4 is y." The comment is that someone.

## 2. Naming Struct Values

A struct value is a value like any other, so `define` names it:

```racket
(define origin (make-point 0 0))
(define p1 (make-point 3 4))
(define p2 (make-point 5 2))

(point-x p1)
(point-y p2)
(point? origin)
(equal? p1 (make-point 3 4))   ; same fields => equal structs
```

**Output:** `3`, `2`, `#true`, `#true`.

The last line is worth pausing on: `(equal? p1 (make-point 3 4))` is `#true`
because struct equality is **structural** — two points with the same fields are
the same point. You don't compare `p1 == p2` by identity; you compare fields.

## 3. Functions on Structs: The Design Recipe in Miniature

This is where the design recipe starts paying off. When a function consumes a
struct, steps 1–3 of the recipe basically *write themselves*:

1. **Data definition:** already written in the comment.
2. **Signature:** the input type is the struct name; you decide the output.
3. **Purpose:** one sentence saying what the function computes.
4. **Examples:** a couple of calls with expected answers (as `check-expect`s).
5. **Template:** "extract the fields with selectors, then combine them."
6. **Body:** fill in the combination.

### Worked Example 1: distance from the origin

**Problem.** Write a function that takes a `Point` and returns its distance
from `(0, 0)`.

**Recipe steps.**
1. *Data:* `;; A Point is a (make-point Number Number)` — already have it.
2. *Signature:* `distance-from-origin : Point -> Number`.
3. *Purpose:* distance from `p` to the origin, via Pythagoras.
4. *Examples:* `(make-point 3 4)` → `5` (the 3-4-5 triangle); `(make-point 0 0)` → `0`.
5. *Template:* we can get `(point-x p)` and `(point-y p)`; the body will combine them.
6. *Body:* `(sqrt (+ (sqr (point-x p)) (sqr (point-y p))))`.

**Code** (from `01-structs.rkt`):

```racket
;; distance-from-origin : Point -> Number
;; Distance from p to (0, 0), via Pythagoras.
(define (distance-from-origin p)
  (sqrt (+ (sqr (point-x p)) (sqr (point-y p)))))

(distance-from-origin p1)   ; the classic 3-4-5 triangle: 5
(distance-from-origin origin)
```

**Substitution trace** for `(distance-from-origin p1)` — watch the selectors
fire first, then the arithmetic:

| Step | Expression |
|---|---|
| 1 | `(distance-from-origin (make-point 3 4))` |
| 2 | `(sqrt (+ (sqr (point-x (make-point 3 4))) (sqr (point-y (make-point 3 4)))))` |
| 3 | `(sqrt (+ (sqr 3) (sqr 4)))` |
| 4 | `(sqrt (+ 9 16))` |
| 5 | `(sqrt 25)` |
| 6 | `5` |

**Output:** `5` then `0`.

Notice the shape of the body: it *cannot* touch `p` directly — every piece of
data must come through a selector. If a field is never selected, either the
struct has a useless field or the function is ignoring something it shouldn't.

### Worked Example 2: midpoint (a function that *returns* a struct)

**Problem.** Given two points, return the point halfway between them.

**Recipe steps.** Signature `midpoint : Point Point -> Point`. The output is a
point, so the body **must end in a constructor call** — that's the rule for
functions that produce structs. Template: selectors on the inputs; body: average
the x's and average the y's, feed both to `make-point`.

**Code** (from `01-structs.rkt`):

```racket
;; midpoint : Point Point -> Point
;; The point exactly halfway between a and b.
(define (midpoint a b)
  (make-point (/ (+ (point-x a) (point-x b)) 2)
              (/ (+ (point-y a) (point-y b)) 2)))

(midpoint p1 p2)
```

**Substitution trace** for `(midpoint p1 p2)` where `p1 = (make-point 3 4)`
and `p2 = (make-point 5 2)`:

| Step | Expression |
|---|---|
| 1 | `(midpoint (make-point 3 4) (make-point 5 2))` |
| 2 | `(make-point (/ (+ 3 5) 2) (/ (+ 4 2) 2))` |
| 3 | `(make-point (/ 8 2) (/ 6 2))` |
| 4 | `(make-point 4 3)` |

**Output:** `(make-point 4 3)`.

The substitution makes it vivid: the constructor *collects* the results, the
selectors *scatter* the inputs. Structure flows in, structure flows out.

### Worked Example 3: translate (immutability in action)

**Problem.** Move a point by `dx` along x and `dy` along y.

**Code** (from `01-structs.rkt`):

```racket
;; translate : Point Number Number -> Point
;; p moved by dx along x and dy along y. Returns a NEW point.
(define (translate p dx dy)
  (make-point (+ (point-x p) dx)
              (+ (point-y p) dy)))

(translate p1 1 1)
```

**Output:** `(make-point 4 5)`.

There is no way to *change* `p1` — structs are immutable. `translate` reads
`p1`'s fields and builds a brand-new point. The original `p1` still sits at
`(3, 4)`. This "read the old, build the new" pattern is the *entire* trick of
working with immutable data, and you'll use it for the rest of the course.

## 4. A Second Struct: `rect`

Same machinery, new name. The moment you see `define-struct`, you know the four
generated functions without reading further:

```racket
(define-struct rect (width height))
;; A Rect is a (make-rect Number Number)
;; interp. an axis-aligned rectangle, width by height

(define r1 (make-rect 2 5))
(rect-width r1)
(rect-height r1)
(rect? r1)
(rect? p1)                  ; a point is not a rect
```

**Output:** `2`, `5`, `#true`, `#false`.

Note `(rect? p1)` → `#false`: struct predicates never mix types. A point is not
a rect, and the predicate knows it. (Also note this is where *your* `x`/`y`
names would collide if fields were variables — `rect-width` is a function, not a
field holding a number.)

### Worked Example 4: area and perimeter

**Problem.** Write `rect-area` and `rect-perimeter`. Both consume a `Rect` and
produce a `Number`.

**Recipe steps.** Same template shape as before: select the fields, combine
them. Area = width × height. Perimeter = 2 × (width + height).

**Code** (from `01-structs.rkt`):

```racket
(define (rect-area r)
  (* (rect-width r) (rect-height r)))
(rect-area r1)
(check-expect (rect-area r1) 10)

(define (rect-perimeter r)
  (* 2 (+ (rect-width r) (rect-height r))))
(rect-perimeter r1)
(check-expect (rect-perimeter r1) 14)
```

**Substitution trace** for `(rect-area r1)` with `r1 = (make-rect 2 5)`:

| Step | Expression |
|---|---|
| 1 | `(rect-area (make-rect 2 5))` |
| 2 | `(* (rect-width (make-rect 2 5)) (rect-height (make-rect 2 5)))` |
| 3 | `(* 2 5)` |
| 4 | `10` |

**Output:** `10` then `14`.

`scale-rect` (also in the file) is the same pattern producing a new struct:
`(scale-rect r1 2)` → `(make-rect 4 10)`.

## 5. Structs with String Fields: `book`

Structs aren't just for numbers — fields can be any type, including strings.
The book struct is a classic:

```racket
(define-struct book (title author pages))
;; A Book is a (make-book String String Natural)
;; interp. title, author, and page count of a book

(define b1 (make-book "Dune" "Frank Herbert" 412))
(book-title b1)
(book-author b1)
(book-pages b1)
(book? b1)
(book? 42)
```

**Output:** `"Dune"`, `"Frank Herbert"`, `412`, `#true`, `#false`.

### Worked Example 5: building a summary string

**Problem.** Produce `"Dune by Frank Herbert (412 pages)"` from a `Book`.

**Recipe steps.** Signature `book-summary : Book -> String`. The output is a
string, so the body must end in a string-producing function — here
`string-append`, with `number->string` to convert the page count (string
functions can't eat numbers).

**Code** (from `01-structs.rkt`):

```racket
(define (book-summary b)
  (string-append (book-title b) " by " (book-author b)
                 " (" (number->string (book-pages b)) " pages)"))
(book-summary b1)
```

**Substitution trace:**

| Step | Expression |
|---|---|
| 1 | `(book-summary (make-book "Dune" "Frank Herbert" 412))` |
| 2 | `(string-append "Dune" " by " "Frank Herbert" " (" (number->string 412) " pages)")` |
| 3 | `(string-append "Dune" " by " "Frank Herbert" " (" "412" " pages)")` |
| 4 | `"Dune by Frank Herbert (412 pages)"` |

**Output:** `"Dune by Frank Herbert (412 pages)"`.

The lesson: a struct's fields can have *different* types, and each field is
handled with the tools of its own type. `long-book?` (also in the file) shows a
function returning a boolean from a struct: `(long-book? b1)` → `#true`, while
a 184-page book → `#false`.

## 6. Structs Holding Structs: A Segment of Two Points

Now the real payoff. A field's type can be **another struct**:

```racket
(define-struct segment (start end))
;; A Segment is a (make-segment Point Point)
;; interp. a straight line from start to end

(define s1 (make-segment origin p1))
;; Picture the nesting -- a box inside a box:
;;   s1:  +------------------------------+
;;        | start:  +---------+           |
;;        |         | x: 0    |           |
;;        |         | y: 0    |           |
;;        |         +---------+           |
;;        | end:    +---------+           |
;;        |         | x: 3    |           |
;;        |         | y: 4    |           |
;;        |         +---------+           |
;;        +------------------------------+
(segment-start s1)
(segment-end s1)
(point-x (segment-start s1))   ; reach through the nesting
(point-y (segment-end s1))
(segment? s1)
```

**Output:** `(make-point 0 0)`, `(make-point 3 4)`, `0`, `4`, `#true`.

`(segment-start s1)` opens the outer box and hands you the inner point. To get
at the *numbers*, you open twice: `(point-x (segment-start s1))`. Selectors
compose exactly like functions compose — because that's what they are.

### Worked Example 6: length of a segment

**Problem.** A segment's length is the distance between its endpoints.

**Recipe steps.** Signature `segment-length : Segment -> Number`. Template: to
get the coordinates you must reach through *two* selectors on each side —
`(point-x (segment-start s))` and `(point-x (segment-end s))`, same for y.
Body: Pythagoras on those four quantities.

**Code** (from `01-structs.rkt`):

```racket
(define (segment-length s)
  (sqrt (+ (sqr (- (point-x (segment-end s)) (point-x (segment-start s))))
           (sqr (- (point-y (segment-end s)) (point-y (segment-start s)))))))
(segment-length s1)
```

**Substitution trace** for `(segment-length s1)` with
`s1 = (make-segment (make-point 0 0) (make-point 3 4))`:

| Step | Expression |
|---|---|
| 1 | `(segment-length (make-segment (make-point 0 0) (make-point 3 4)))` |
| 2 | `(sqrt (+ (sqr (- 3 0)) (sqr (- 4 0))))` |
| 3 | `(sqrt (+ (sqr 3) (sqr 4)))` |
| 4 | `(sqrt (+ 9 16))` |
| 5 | `5` |

**Output:** `5`.

Two more functions in the file lean on this one:

- `segment-midpoint` **reuses** `midpoint`: `(segment-midpoint s1)` →
  `(make-point 1.5 2)`. A segment's midpoint *is* the midpoint of its
  endpoints — no new geometry needed, just composition.
- `segment-longer?` compares two segments: `(segment-longer? s1 …)` → `#true`.

Composition is the point of this section: small functions on `Point` (written
minutes ago) become building blocks for functions on `Segment`. That layering —
simple data → compound data → functions on compound data — is how every
non-trivial program is built.

## 7. One-Field Structs: `circle`

A struct can have a single field — useful when the *name* of the thing matters
even though it carries one piece of data:

```racket
(define-struct circle (radius))
;; A Circle is a (make-circle Number)
;; interp. a circle whose radius is the field

(define c1 (make-circle 2))
(circle-radius c1)
(circle? c1)

(define (circle-area c)
  (* pi (sqr (circle-radius c))))
(circle-area c1)
(check-within (circle-area c1) 12.566 0.01)

(define (circle-circumference c)
  (* 2 pi (circle-radius c)))
(circle-circumference c1)
(check-within (circle-circumference c1) 12.566 0.01)
```

**Output:** `2`, `#true`, `#i12.566370614359172`, `#i12.566370614359172`.

Why not just pass the bare radius `2` around? Because `circle-area`'s signature
can then say `Circle -> Number`, and nothing can silently mix a radius with,
say, a width. The struct is a *contract* on the shape of the argument. (Also,
next lesson, a circle becomes one case among several in a mixed type — and then
the struct is what lets you tell the cases apart.)

## 8. Structs Are Immutable: `raise-salary`

Revisit the immutability idea with an employee:

```racket
(define-struct employee (name salary department))
;; An Employee is a (make-employee String Number String)
;; interp. name, yearly salary in dollars, department name

(define e1 (make-employee "Rao" 75000 "Engineering"))
(employee-name e1)
(employee-salary e1)
(employee-department e1)
(employee? e1)
(employee? "Rao")
```

**Output:** `"Rao"`, `75000`, `"Engineering"`, `#true`, `#false`.

### Worked Example 6 (sic): raise-salary

**Problem.** Produce the employee you'd get by raising `e`'s salary by
`percent` (10 means +10%). **Do not modify `e1`** — you can't, and that's the
point.

**Recipe steps.** Signature `raise-salary : Employee Number -> Employee`.
Output is an `Employee`, so the body ends in `make-employee`. Two fields are
copied unchanged (name, department); the salary field is recomputed.

**Code** (from `01-structs.rkt`):

```racket
;; raise-salary : Employee Number -> Employee
;; e with its salary raised by percent (e.g. 10 means +10%).
;; The original e1 is untouched -- we return a NEW employee.
(define (raise-salary e percent)
  (make-employee (employee-name e)
                 (* (employee-salary e) (+ 1 (/ percent 100)))
                 (employee-department e)))
(raise-salary e1 10)
(employee-salary e1)                 ; still 75000
```

**Substitution trace** (skipping the copied fields):

| Step | Expression |
|---|---|
| 1 | `(raise-salary (make-employee "Rao" 75000 "Engineering") 10)` |
| 2 | `(make-employee "Rao" (* 75000 (+ 1 (/ 10 100))) "Engineering")` |
| 3 | `(make-employee "Rao" (* 75000 (+ 1 1/10)) "Engineering")` |
| 4 | `(make-employee "Rao" (* 75000 11/10) "Engineering")` |
| 5 | `(make-employee "Rao" 82500 "Engineering")` |

**Output:** `(make-employee "Rao" 82500 "Engineering")` then `75000`.

The last printed line is the proof: `e1` was never touched. Racket computed
exactly (`75000 × 11/10 = 82500` — no rounding), built a fresh employee, and
left the original alone. This "copy-and-replace-fields" idiom is *the* pattern
for every "updated" value in functional programming.

## Gotchas — Read Before You Code

1. **Selectors are functions, not variables.** You can't write `x` after
   defining `point`; you must write `(point-x p)`. Field names only exist
   inside the `define-struct` line — everything else goes through functions.
2. **Selectors are type-specific.** `(point-x r1)` on a rect is an error.
   Each struct's selectors work only on that struct's values.
3. **Predicates never error, selectors do.** `(point? 42)` is fine (`#false`);
   `(point-x 42)` blows up. Predicates are for *asking*; selectors are for
   *taking apart* — and you may only take apart what you've confirmed fits.
4. **Field order matters.** `(make-point 3 4)` is not `(make-point 4 3)`.
   Structs are positional — the constructor's arguments land in the declared
   field order, always.
5. **Structs are immutable.** There is no `set-point-x!` in BSL. To "change"
   a struct, build a new one with the constructor. Write that reflex early and
   lists (next unit) will feel easy.
6. **Struct equality is structural.** `(equal? (make-point 3 4) (make-point 3 4))`
   is `#true`. Compare values with `equal?`, not by identity.
7. **You can't redefine a struct.** `define-struct point` twice in one file is
   an error. In DrRacket, re-running after editing a `define-struct` line
   sometimes needs a full restart ("Run" with a clean definition area) — when
   in doubt, restart the program.
8. **Don't confuse a struct with a list.** `(make-point 3 4)` is *not*
   `(list 3 4)`. Different constructors, different selectors (`point-x` vs
   `first`/`rest`), different predicates. You'll meet lists in Unit 04; for now,
   treat every `make-...` as its own world.
9. **Missing parentheses are the #1 typo.** `(point-x p1)` is a function call;
   `point-x p1` is a syntax error (or, worse, two values in a row where an
   expression belongs). Let DrRacket's paren highlighting guide you.
10. **Typo'd generated names.** `(make-Point 3 4)` or `(point-X p)` → "function
    not defined." The names are exact: `make-point`, `point-x`, `point?`.

## Why This Matters

Structs are the first step from "computing with numbers" to "computing with
*things*." Every later unit builds on them: lists of structs (Unit 04), trees
of structs (Unit 05), and structs as the data definitions behind every program
you'll design. The habit of writing the data definition *before* the functions
is the single most transferable skill in this course — professional engineers
call it "modeling the domain," and it's the same activity.

Also: mixed data (next lesson) is *impossible* without structs, because the
predicates (`circle?`, `square?`, …) are what let a function tell its cases
apart. Learn the four generated functions cold — everything else this unit is
just applying them.

## Fun Hook

Why does BSL print `(make-point 3 4)` back at you? Because in Racket, data
*is* code: the printed representation of a struct is an expression you could
type to recreate it. So a program can literally print its own data and another
program could read it back in. This "code is data, data is code" trick is
half of why Lisp languages are still alive after 60 years — and you just met
it in your third week.

## Summary

| Idea | Takeaway |
|---|---|
| `define-struct NAME (f1 f2 ...)` | generates constructor + selectors + predicate |
| constructor | `(make-NAME v1 v2 ...)` builds a value (fields in order) |
| selectors | `(NAME-f1 v)` pulls one field out |
| predicate | `(NAME? v)` asks "is this a NAME?" — never errors |
| data definition comment | `;; A Point is a (make-point Number Number)` + `interp.` meaning |
| consuming a struct | extract fields with selectors, combine them |
| producing a struct | end the body in a constructor call |
| structs holding structs | compose selectors: `(point-x (segment-start s))` |
| immutability | never modify; always build a new struct |

**Next:** `02-mixed-data.md` — when a value can be *one of several* types, the
data definition itself tells you how to write the function.
