# 04-02: Structural Recursion on Lists (The Core)

> **Language level:** BSL+ (unlocks the `'(...)` abbreviation). Run with
> `racket 02-structural-recursion.rkt`; every expression prints, and the
> printed values are the CLI proof. This is the conceptual heart of the whole
> course: **the structure of the data dictates the structure of the code.**

## Learning goals

- Write the self-referential *data definition* for `List-of-numbers`.
- Derive the *template* mechanically from the data definition, without thinking about the problem yet.
- Fill the template to write `sum`, `my-length`, `all-positive?`, `double-all`, `product`, `sum-of-squares`, `count-evens`, and `contains?`.
- Hand-evaluate any of them by substitution, one step at a time.
- State and apply the base-case rule: **the base case's value must have the function's *output* type, not its input type.**
- Recognize the three template shapes: fold into a number, fold into a boolean, build a new list.

---

## 1. The data definition: a list of numbers, precisely

We've built lists by hand. Now we say exactly what a list of numbers *is*:

```racket
;; A List-of-numbers is one of:
;; - empty
;; - (cons Number List-of-numbers)
```

Read the second line out loud: "a `cons` of a number and a `List-of-numbers`." But wait: the thing being defined (`List-of-numbers`) appears *inside its own definition*. That is a **self-referential (recursive) data definition**: a list of numbers is either the empty list, or a number glued onto *another list of numbers*.

This is the first time the course lets data contain more data of its own kind. Check it against what you know:

- `empty` is a `List-of-numbers` (first clause).
- `(cons 3 empty)` is a number glued onto a `List-of-numbers` (second clause): ✓.
- `(cons 2 (cons 3 empty))` is a number glued onto `(cons 3 empty)`, which we just showed is a `List-of-numbers`: ✓.
- `(cons 1 (cons 2 (cons 3 empty)))` is the same argument one level deeper: ✓.

Every list you'll ever meet is built by a finite number of applications of these two clauses. That's the whole definition. The power is in what it lets us do: because *every* `List-of-numbers` is either `empty` or a `(cons Number List-of-numbers)`, a program that handles both cases handles **every possible list**. No special cases, no size limits, no "and then handle 4-element lists": the definition is the exhaustive case analysis.

### Why the definition looks like a type

In BSL we write data definitions as comments; they're for *us*, and for DrRacket's stepper. But the definition is doing real work: it's a contract between the problem and the code. When a signature says `List-of-numbers -> Number`, it means "this function must work for every value the definition names, and no others." The definition is a **finite description of an infinite set of values**, and recursion is the tool that lets code cope with that infinity.

---

## 2. The template: mechanically derived, zero thought required

Here's the move that makes recursion a *technique* instead of a mystery. Look at the data definition; it has two clauses. So a function on lists will have a `cond` with two branches:

- One branch for the first clause (`empty`), the **base case**.
- One branch for the second clause (`(cons Number List-of-numbers)`), the **recursive case**, where we have a `first` (the number) and a `rest` (the *other* `List-of-numbers`).

Since the rest is a list of numbers, and our function is a function on lists of numbers, the obvious thing to do with the rest is call the function on it. The skeleton:

```racket
(define (lon-template lst)
  (cond
    [(empty? lst) "base case goes here"]
    [else "combine (first lst) with (lon-template (rest lst))"]))
(lon-template empty)
(lon-template (list 1 2 3))
```

*Output:* `"base case goes here"`, then the template string. The template runs, but does nothing useful yet. It's a scaffold, and that's the point: **write the template before you think about the problem.** Students who fill a pre-written template get recursion far faster than students who stare at a blank page trying to "figure out" the recursive case. The template tells you *where* the answer goes; the problem only tells you *what* to write there.

Why does this work at all? Because the template mirrors the data definition exactly:

```text
Data definition:              Template:
  one of:                       (cond
  - empty                         [(empty? lst) ...]        ; base case
  - (cons Number List-of-numbers) [else (... (first lst)    ; the number
                                            (lon-template    ; recurse on
                                              (rest lst)))]) ; the rest
```

Two clauses → two cond branches. `Number` → `(first lst)`. The inner `List-of-numbers` → `(lon-template (rest lst))`. Every box in the data definition becomes a slot in the template. This mirroring is the "aha" of the course. Say it to yourself until it's boring: **the shape of the function is the shape of the data.**

### The termination argument (free, from the definition)

Why does the template always stop? Because `(rest lst)` is *structurally smaller* than `lst` (the chain is one box shorter), and the recursion only ever moves to smaller lists, bottoming out at `empty`, where the base case fires. You never have to "prove" termination for structural recursion: the data definition guarantees it. Contrast this with the wild-west recursions you'll see in generative recursion (unit 07), where termination is a real proof obligation.

---

## 3. The BSL+ unlock: three spellings, one list

File 01 promised the quote form. Here it is, verified side by side:

```racket
(cons 1 (cons 2 (cons 3 empty)))
(list 1 2 3)
'(1 2 3)
(equal? (cons 1 (cons 2 (cons 3 empty))) '(1 2 3))   ; #true
```

*Output:*

```text
(list 1 2 3)
(list 1 2 3)
(list 1 2 3)
#true
```

All three print identically, and `equal?` confirms they're the same value. From here on, examples use `'(...)` where convenient, but remember the first spelling is the *truth*, and the other two are wallpaper. Whenever a trace gets confusing, rewrite the sugar as nested cons and the structure reappears.

---

## 4. Worked example: `sum` (the canonical fold)

**Problem.** Add up all the numbers in a list. `(sum '(1 2 3))` should be `6`.

**Design recipe, all six steps.**

1. *Data definition:* `List-of-numbers` (above).
2. *Signature and purpose:* `sum : List-of-numbers -> Number`. "Produces the sum of all the numbers in lst."
3. *Examples:* `(sum empty)` → `0`; `(sum '(1 2 3))` → `6`; `(sum '(10 -2 4))` → `12`.
4. *Template:* the two-branch skeleton from section 2.
5. *Fill the template:*
   - **Base case** `(empty? lst)`: the sum of nothing is `0`.
   - **Recursive case**: the answer for the whole list is `(+ (first lst) (sum (rest lst)))`: the first number, plus the sum of the rest. The slot `(... (first lst) (lon-template (rest lst)))` becomes `(+ (first lst) (sum (rest lst)))`.
6. *Test* with the examples.

```racket
;; sum : List-of-numbers -> Number
;; produces the sum of all the numbers in lst
(check-expect (sum empty) 0)
(check-expect (sum '(1 2 3)) 6)
(check-expect (sum '(10 -2 4)) 12)
(define (sum lst)
  (cond
    [(empty? lst) 0]
    [else (+ (first lst) (sum (rest lst)))]))
(sum empty)                 ; 0
(sum '(1 2 3))              ; 6
(sum '(10 -2 4))            ; 12
```

*Output:* `0`, `6`, `12`.

**Full substitution trace: read this slowly, it is the explanation.** Every `=` line replaces a function call by its body with the argument substituted in, exactly the algebra rule you've used since unit 01. Watch where `sum`'s calls nest:

```text
(sum '(1 2 3))
= (+ 1 (sum '(2 3)))              ; cons case: (+ (first '(1 2 3)) (sum (rest '(1 2 3))))
= (+ 1 (+ 2 (sum '(3))))          ; second element arrives
= (+ 1 (+ 2 (+ 3 (sum '()))))     ; third element arrives
= (+ 1 (+ 2 (+ 3 0)))             ; base case: (sum '()) is 0, the chain stops
= (+ 1 (+ 2 3))
= (+ 1 5)
= 6
```

The expression grows into a tower of nested `+` calls, one per element, and then collapses from the inside out. **The base case is what stops the tower from growing**: without `0`, the tower would grow forever. Notice the last call executed is `(sum '())`, even though it was written first in the recursion. Recursion builds the tower; the base case fires the demolition.

---

## 5. Worked example: `my-length` (reimplementing the built-in)

**Problem.** Count the elements. Don't use the built-in `length`.

**Recipe.**

1. *Data:* `List-of-numbers`.
2. *Signature/purpose:* `my-length : List-of-numbers -> Number`. "Produces how many elements are in lst."
3. *Examples:* `(my-length empty)` → `0`; `(my-length '(7 8 9 10))` → `4`.
4. *Template:* same skeleton.
5. *Fill:* base case: the empty list has `0` elements. Recursive case: the whole list has one more element than the rest, so `(+ 1 (my-length (rest lst)))`. Note how different the *logic* is from `sum`, but the *shape* is identical.
6. *Test.*

```racket
;; my-length : List-of-numbers -> Number
;; produces how many elements are in lst
(check-expect (my-length empty) 0)
(check-expect (my-length '(7 8 9 10)) 4)
(define (my-length lst)
  (cond
    [(empty? lst) 0]
    [else (+ 1 (my-length (rest lst)))]))
(my-length empty)           ; 0
(my-length '(7 8 9 10))     ; 4
```

*Output:* `0`, `4`.

**Full substitution trace (by hand, as required):**

```text
(my-length '(7 8 9 10))
= (+ 1 (my-length '(8 9 10)))
= (+ 1 (+ 1 (my-length '(9 10))))
= (+ 1 (+ 1 (+ 1 (my-length '(10)))))
= (+ 1 (+ 1 (+ 1 (+ 1 (my-length '())))))
= (+ 1 (+ 1 (+ 1 (+ 1 0))))
= (+ 1 (+ 1 (+ 1 1)))
= (+ 1 (+ 1 2))
= (+ 1 3)
= 4
```

Compare with the `sum` trace: same tower shape, same collapse, but the nesting operator contributes a constant `1` per element instead of the element itself. That's the whole story of structural recursion on lists: **one step of work per element, decided by the template, combined by the problem.** When you can see both traces side by side, you've understood the mechanism; everything else in this file is practice.

### The three-shape table (memorize the row for your output type)

| Output type | Base case | Recursive case pattern | Example |
|---|---|---|---|
| `Number` | `0` or `1` (the identity) | `(+ ...)` / `(* ...)` over first and recursive result | `sum`, `product`, `my-length` |
| `Boolean` | `#true` or `#false` | `(and ...)` / `(or ...)` over first and recursive result | `all-positive?`, `contains?` |
| `List` | `empty` | `(cons ... (f (rest lst)))` | `double-all` |

---

## 6. Worked example: `all-positive?` (folding into a Boolean)

**Problem.** Is every number in the list positive? (The answer for the empty list is `#true`: "every element" of nothing is vacuously true; we'll defend that choice below.)

**Recipe.**

1. *Data:* `List-of-numbers`.
2. *Signature/purpose:* `all-positive? : List-of-numbers -> Boolean`. "Produces `#true` if every number in lst is > 0."
3. *Examples:* `(all-positive? empty)` → `#true`; `(all-positive? '(1 2 3))` → `#true`; `(all-positive? '(1 -2 3))` → `#false`.
4. *Template.*
5. *Fill:* base case `#true`. Recursive case: the whole list is all-positive exactly when the first element is positive **and** the rest is all-positive: `(and (positive? (first lst)) (all-positive? (rest lst)))`.
6. *Test.*

```racket
;; all-positive? : List-of-numbers -> Boolean
;; produces #true if every number in lst is > 0
(check-expect (all-positive? empty) #true)
(check-expect (all-positive? '(1 2 3)) #true)
(check-expect (all-positive? '(1 -2 3)) #false)
(define (all-positive? lst)
  (cond
    [(empty? lst) #true]
    [else (and (positive? (first lst)) (all-positive? (rest lst)))]))
(all-positive? empty)       ; #true
(all-positive? '(1 2 3))    ; #true
(all-positive? '(1 -2 3))   ; #false
```

*Output:* `#true`, `#true`, `#false`.

**Substitution trace of the failing case:**

```text
(all-positive? '(1 -2 3))
= (and (positive? 1) (all-positive? '(-2 3)))
= (and #true (and (positive? -2) (all-positive? '(3))))
= (and #true (and #false (all-positive? '(3))))
= (and #true #false)                  ; (and #false ...) short-circuits
= #false
```

Two pedagogical points hiding in this trace. First, **short-circuiting**: the moment `(positive? -2)` is `#false`, the answer is `#false` regardless of what's in the rest; `and` stops evaluating. (In BSL, evaluation is by substitution, so `and` is a special form that stops; a plain function could not.) Second, the **vacuous truth** of the base case: `(all-positive? empty)` is `#true`, and the trace shows why that choice keeps the recursion honest: the base case must be the "nothing went wrong" answer for the empty chain.

---

## 7. Worked example: `double-all` (building a new list, and the base-case type lesson)

**Problem.** Produce a new list where every element is doubled. `(double-all '(1 2 3))` → `'(2 4 6)`.

**Recipe.**

1. *Data:* `List-of-numbers` in, `List-of-numbers` out.
2. *Signature/purpose:* `double-all : List-of-numbers -> List-of-numbers`. "Produces a list where every element is twice the input's."
3. *Examples:* `(double-all empty)` → `empty`; `(double-all '(1 2 3))` → `'(2 4 6)`.
4. *Template.*
5. *Fill:* base case **`empty`**, *not* `0`. Recursive case: keep the same shape, double the first element, and cons it onto the doubled rest: `(cons (* 2 (first lst)) (double-all (rest lst)))`.
6. *Test.*

```racket
;; double-all : List-of-numbers -> List-of-numbers
;; produces a list where every element is twice the input's
;; BASE CASE IS empty, NOT 0: the output is a list!
(check-expect (double-all empty) empty)
(check-expect (double-all '(1 2 3)) '(2 4 6))
(define (double-all lst)
  (cond
    [(empty? lst) empty]
    [else (cons (* 2 (first lst)) (double-all (rest lst)))]))
(double-all empty)          ; '()
(double-all '(1 2 3))       ; (list 2 4 6)
```

*Output:* `'()`, `(list 2 4 6)`.

**Substitution trace:**

```text
(double-all '(1 2 3))
= (cons (* 2 1) (double-all '(2 3)))
= (cons 2 (cons (* 2 2) (double-all '(3))))
= (cons 2 (cons 4 (cons (* 2 3) (double-all '()))))
= (cons 2 (cons 4 (cons 6 empty)))
= '(2 4 6)
```

**The base-case type lesson: read this twice.** A student's first attempt at `double-all` is often (deliberately wrong; do not run this):

```text
(define (double-all-wrong lst)
  (cond
    [(empty? lst) 0]            ; WRONG: 0 is a Number, the output must be a list
    [else (cons (* 2 (first lst)) (double-all-wrong (rest lst)))]))
```

What happens? For a nonempty list it *almost* works; the recursive case conses fine, until the last call hits the base case and tries to cons onto `0`. `cons` requires a list as its second argument; `(cons 6 0)` is an error. The rule: **the base case's value must match the function's output type.** `sum` outputs a `Number`, so its base case is `0`. `double-all` outputs a `List`, so its base case is `empty`. Never decide the base case by looking at the *input*; decide it by looking at the *output*. The table in section 5 is your cheat sheet.

---

## 8. Worked example: `product` (same shape, different identity)

**Problem.** Multiply all the numbers in a list. `(product '(2 3 4))` → `24`.

**Recipe.** The interesting choice is the base case. The recursive case `(* (first lst) (product (rest lst)))` needs a base value that acts as the **identity** for multiplication, the value that changes nothing when multiplied. For `+` that's `0`; for `*` it's `1`. Why is `1` also *correct*, not just convenient? `(product '())` should be the product of no numbers, and if you multiply "no numbers" by the elements, you get exactly the elements: `(* 1 2 3 4) = 24`. Identity elements are why `sum`'s base is `0` and `product`'s is `1`: two functions with identical shape and different identities.

```racket
;; product : List-of-numbers -> Number
;; produces the product of all the numbers in lst
(check-expect (product empty) 1)
(check-expect (product '(2 3 4)) 24)
(define (product lst)
  (cond
    [(empty? lst) 1]
    [else (* (first lst) (product (rest lst)))]))
(product empty)             ; 1
(product '(2 3 4))          ; 24
```

*Output:* `1`, `24`.

**Substitution trace:**

```text
(product '(2 3 4))
= (* 2 (product '(3 4)))
= (* 2 (* 3 (product '(4))))
= (* 2 (* 3 (* 4 (product '()))))
= (* 2 (* 3 (* 4 1)))       ; the identity, not 0!
= (* 2 (* 3 4))
= (* 2 12)
= 24
```

Try rewriting the trace with base case `0` and watch it collapse to `0`: the classic identity bug.

---

## 9. Worked example: `sum-of-squares` (fancier combination, same template)

**Problem.** Sum the *squares* of the elements. `(sum-of-squares '(1 2 3))` → `1 + 4 + 9 = 14`.

**Recipe.** Template unchanged. The recursive case just combines with a more elaborate expression: `(+ (* (first lst) (first lst)) (sum-of-squares (rest lst)))`. No `sqr` needed: squaring is multiplication by itself, and it keeps the example self-contained.

```racket
;; sum-of-squares : List-of-numbers -> Number
;; produces the sum of the squares of all numbers in lst
(check-expect (sum-of-squares empty) 0)
(check-expect (sum-of-squares '(1 2 3)) 14)
(define (sum-of-squares lst)
  (cond
    [(empty? lst) 0]
    [else (+ (* (first lst) (first lst)) (sum-of-squares (rest lst)))]))
(sum-of-squares empty)      ; 0
(sum-of-squares '(1 2 3))   ; 14
```

*Output:* `0`, `14`.

**Substitution trace (first three steps):**

```text
(sum-of-squares '(1 2 3))
= (+ (* 1 1) (sum-of-squares '(2 3)))
= (+ 1 (+ (* 2 2) (sum-of-squares '(3))))
= (+ 1 (+ 4 (+ (* 3 3) (sum-of-squares '()))))
= (+ 1 (+ 4 (+ 9 0)))
= 14
```

The lesson: the template doesn't care *how* fancy the combination is. Whatever the problem needs computed from `(first lst)` and the recursive answer, it plugs into the same slot. This is why the template-first habit pays off: the hard thinking is all in the base value and the combining expression, never in the control flow.

---

## 10. Worked example: `count-evens` (a `cond` inside the recursive case)

**Problem.** Count how many elements are even. `(count-evens '(1 2 3 4 5 6))` → `3`.

**Recipe.** Output is a `Number`, so base case is `0`. The recursive case has a fork: if the first element is even, count it (add `1`) and recurse; otherwise skip it (add `0`, i.e., just recurse). Two ways to write the skip; the `cond`-inside-`cond` is the most explicit:

```racket
;; count-evens : List-of-numbers -> Number
;; produces how many elements of lst are even
(check-expect (count-evens empty) 0)
(check-expect (count-evens '(1 2 3 4 5 6)) 3)
(check-expect (count-evens '(1 3 5)) 0)
(define (count-evens lst)
  (cond
    [(empty? lst) 0]
    [else (cond
            [(even? (first lst)) (add1 (count-evens (rest lst)))]
            [else (count-evens (rest lst))])]))
(count-evens empty)         ; 0
(count-evens '(1 2 3 4 5 6)) ; 3
(count-evens '(1 3 5))      ; 0
```

*Output:* `0`, `3`, `0`.

**Substitution trace:**

```text
(count-evens '(1 2 3 4 5 6))
= (cond [(even? 1) ...] [else (count-evens '(2 3 4 5 6))])   ; 1 is odd: skip
= (cond [(even? 2) ...] [else ...])                            ; 2 is even: count it
= (add1 (count-evens '(3 4 5 6)))
= (add1 (cond [(even? 3) ...] [else (count-evens '(4 5 6))]))
= (add1 (add1 (count-evens '(4 5 6))))
= (add1 (add1 (add1 (count-evens '(5 6)))))        ; 4 is even, 5 is odd: skip
= (add1 (add1 (add1 (add1 (count-evens '(6))))))
= (add1 (add1 (add1 (add1 (add1 (count-evens '()))))))  ; 6 is even
= (add1 (add1 (add1 (add1 (add1 0)))))
= 3
```

Notice the inner `cond` runs *before* the recursion proceeds: each element is classified, then the walk continues. This "test the element, then decide how to combine" pattern is the second most common template shape after plain folding; `keep-positives` and `remove-all` in the assignments are the list-producing cousins of the same idea.

---

## 11. Worked example: `contains?` (searching with `or`)

**Problem.** Does a given number appear anywhere in the list? `(contains? '(4 8 15 16 23 42) 16)` → `#true`.

**Recipe.** Output is a `Boolean`, so base case is `#false`: an empty list contains nothing. Recursive case: `16` is in the list if it *is* the first element, **or** it's in the rest: `(or (= (first lst) n) (contains? (rest lst) n))`. This is the boolean mirror of `all-positive?`: there, `and` required *every* element to pass; here, `or` accepts *any* element passing.

```racket
;; contains? : List-of-numbers Number -> Boolean
;; produces #true if n appears somewhere in lst
(check-expect (contains? '(4 8 15 16 23 42) 16) #true)
(check-expect (contains? '(4 8 15 16 23 42) 7) #false)
(define (contains? lst n)
  (cond
    [(empty? lst) #false]
    [else (or (= (first lst) n) (contains? (rest lst) n))]))
(contains? '(4 8 15 16 23 42) 16)   ; #true
(contains? '(4 8 15 16 23 42) 7)    ; #false
```

*Output:* `#true`, `#false`.

**Substitution trace of the successful search:**

```text
(contains? '(4 8 15 16 23 42) 16)
= (or (= 4 16) (contains? '(8 15 16 23 42) 16))
= (or #false (or (= 8 16) (contains? '(15 16 23 42) 16)))
= (or #false (or #false (or (= 15 16) (contains? '(16 23 42) 16))))
= (or #false (or #false (or #false (or (= 16 16) (contains? '(23 42) 16)))))
= (or #false (or #false (or #false (or #true ...))))   ; short-circuits
= #true
```

Same tower, same collapse, but note the *speed*: the recursion stops digging the moment the `or` finds a `#true`. Compare the worst case (the failed search) where every element must be checked before the base case answers `#false`. This asymmetry ("found" can be fast, "not found" always costs a full scan) is true of every sequential search in every language.

---

## 12. The three template shapes, side by side

Run these and stare at the outputs:

```racket
(sum '(1 2 3))              ; 6
(all-positive? '(1 2 3))    ; #true
(double-all '(1 2 3))       ; (list 2 4 6)
```

*Output:* `6`, `#true`, `(list 2 4 6)`.

One input list, three output types, three different base cases (`0`, `#true`, `empty`), three different combining expressions (`+`, `and`, `cons`). Yet the control flow (check `empty?`, handle the base, combine `first` with the recursive result on `rest`) is *identical* in all three. That is the template's gift: **the hard part of list programming is choosing the base value and the combining expression; the recursion itself is always the same four lines.** In unit 06 you'll learn that these three shapes are literally the higher-order functions `foldr` and `map`: you're not switching to a new idea then; you're naming the pattern you already own.

---

## Gotchas

- **Base case must match the output type.** `double-all`'s base is `empty`, not `0`; `all-positive?`'s is `#true`, not anything numeric. Decide by looking at the signature, never at the input.
- **The identity is not always `0`.** `sum` uses `0`; `product` uses `1`. The base value is the identity of the combining operation: the value that changes nothing.
- **Forgetting the template.** Jumping straight to "the recursive case should be..." without writing the skeleton invites off-by-one conds and missing base cases. Template first, always.
- **Calling `first`/`rest` on the empty list inside the recursive case** happens when the base case is wrong (e.g., you test `(empty? (rest lst))` but recurse on `(rest lst)` without a guard). The template's `(empty? lst)` test is the guard; don't "optimize" it.
- **`and`/`or` short-circuit.** The moment `(and #false ...)` or `(or #true ...)` appears, the recursion stops. Good for speed, but traces that "skip" steps can look like bugs; they're features.
- **Quote form hides structure.** `'(1 2 3)` is shorter but hides the cons chain; when a trace confuses you, expand the sugar to nested cons.
- **`check-expect` is silent on the CLI.** A passing check prints nothing; the printed top-level expressions at the end of each section are your real verification.
- **Don't redefine built-ins.** BSL already has `length`, `append`, `member?`; our versions are `my-length`, `my-append`, `contains?`. BSL forbids shadowing its primitives, and the error message tells you when you've tried.

## Why this matters

This file is the center of gravity of the entire course. Everything before it (numbers, booleans, cond, structs) was vocabulary; everything after it (trees, higher-order functions, generative recursion) is this idea applied to stranger data: **write the data definition, derive the template, fill the slots.** When you meet binary trees in unit 05, the template will have two recursive calls instead of one, but you'll already know the drill. When you meet `map`/`filter`/`foldr` in unit 06, you'll recognize them as your own templates wearing names. If you truly master the template now, the rest of the course is downhill.

## Fun hook

There's an old joke: "To understand recursion, you must first understand recursion." It's funny because it's the *data definition* talking: a list of numbers is a number glued onto a list of numbers, and a function on lists is a function that calls itself on smaller lists. The template turns that infinite-seeming joke into a finite, four-line procedure, and the substitution trace is the proof that the joke terminates: every call peels one box off the chain until `empty` answers. You've just learned the one idea that a surprising fraction of working programmers never quite internalize, and you learned it with pictures, traces, and three different output types. Not bad for one file.

**Next:** `03-natural-numbers.md` (the same template applied to numbers themselves).
