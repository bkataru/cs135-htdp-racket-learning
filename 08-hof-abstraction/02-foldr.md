# 02 — foldr: the general "combine a list into one result" pattern

**Language:** ISL+ — needs `foldr` (and `foldl` for one comparison). Run `racket 02-foldr.rkt`; the printed values at the end are the proof.

**Learning goals.** After this file you can:

- recognize the third template shape — *combine all elements into one result* — in `sum`, `product`, and string concatenation;
- write any such computation with `(foldr combine base lst)`, choosing `combine` and `base` deliberately;
- explain — and trace — why foldr computes *right to left*: `(foldr f base (list a b c)) = (f a (f b (f c base)))`;
- use a two-argument `lambda` as the combiner for counting folds, boolean folds, and list-building folds;
- state the identity requirement: `base` must be the identity of `combine`;
- explain how `foldl` differs from `foldr` (and why it's invisible for `+` and `*`).

---

## 1. Three recursions, one skeleton

Unit 05's toolbox is full of functions that squash a list down to a single value. Here are three of them:

```racket
;; my-sum : List-of-Number -> Number
;; produces the sum of the elements
(define (my-sum lst)
  (cond
    [(empty? lst) 0]
    [else (+ (first lst) (my-sum (rest lst)))]))

(check-expect (my-sum (list 1 2 3 4)) 10)
```

```racket
;; my-product : List-of-Number -> Number
;; produces the product of the elements
(define (my-product lst)
  (cond
    [(empty? lst) 1]
    [else (* (first lst) (my-product (rest lst)))]))

(check-expect (my-product (list 2 3 4)) 24)

;; my-strings-concat : List-of-String -> String
;; produces all strings glued together, in order
(define (my-strings-concat lst)
  (cond
    [(empty? lst) ""]
    [else (string-append (first lst) (my-strings-concat (rest lst)))]))

(check-expect (my-strings-concat (list "a" "b" "c")) "abc")
```

Read the three recursive cases as one sentence each: *combine the first element with the result of combining the rest*. The skeleton:

```racket
;; The skeleton is the same in all three:
;;   (cond
;;     [(empty? lst) BASE]
;;     [else (COMBINE (first lst) (recursive call on (rest lst)))])
;;
;; Only two things change per function:
;;   BASE    : 0   vs  1   vs  ""
;;   COMBINE : +   vs  *   vs  string-append
;; foldr packages exactly this: (foldr combine base lst).
```

Two things change — the **base value** and the **combine operation**. File 01's move applies again: parameterize both. That's `foldr` in one line: `(foldr combine base lst)`.

## 2. Worked example 1 — sum, product, rebuild, all via foldr

**Problem.** Recompute `my-sum`, `my-product`, and `my-strings-concat` with `foldr`; also rebuild a list with `cons`.

**Design-recipe steps.** Data: `List-of-X`. `foldr`'s contract: `(X Y -> Y) Y List-of-X -> Y` — combiner, base, list. Fill in: `+` with base `0`, `*` with base `1`, `string-append` with base `""`, `cons` with base `empty`.

**Code.**

```racket
(foldr + 0 (list 1 2 3 4))                    ; => 10
(foldr * 1 (list 2 3 4))                      ; => 24
(foldr string-append "" (list "a" "b" "c"))   ; => "abc"
(foldr cons empty (list 1 2 3))               ; => (list 1 2 3)  rebuilds the list!

;; the three functions from Section 1, as one-liners:
(define (sum-v2 lst) (foldr + 0 lst))
(define (product-v2 lst) (foldr * 1 lst))
(check-expect (sum-v2 (list 1 2 3 4)) 10)
(check-expect (product-v2 (list 2 3 4)) 24)
```

**Output.** `10`, `24`, `"abc"`, `(list 1 2 3)`. The last one deserves a beat: `(foldr cons empty lst)` returns a *copy of the input list*. That's not a bug — it's the identity of the list world, and it's the key to Section 5.

## 3. Right-to-left semantics

The name has the answer: **fold-**r** = fold from the *right***. The precise definition:

```racket
;; Definition:
;;   (foldr f base empty) = base
;;   (foldr f base (cons x xs)) = (f x (foldr f base xs))
;;
;; So (foldr f base (list a b c)), i.e. (foldr f base (cons a (cons b (cons c empty)))),
;; unrolls to:
;;
;;          f
;;         / \
;;        a   f
;;           / \
;;          b   f
;;             / \
;;            c  base
;;
;;   (foldr f base (list a b c)) = (f a (f b (f c base)))
;;
;; The FIRST element sits on the OUTSIDE; the result is assembled
;; bottom-up, starting from the empty end.  The combine function is
;; called as (f element result-from-the-right).
```

Read the tree top-down: `a` is combined with "the result of folding `b c`", `b` with "the result of folding `c`", `c` with `base`. The *rightmost* element meets `base` first; the *leftmost* element is combined last, on the outside.

**Worked example 2 — a non-commutative operation exposes the direction.**

**Problem.** What is `(foldr - 0 (list 1 2 3))`? For `+` and `*` the direction is invisible (they commute); `-` is not commutative, so the trace shows the association explicitly.

**Code.** One line; **trace**:

```racket
(foldr - 0 (list 1 2 3))
;; = (- 1 (- 2 (- 3 0)))
;; = (- 1 (- 2 3))
;; = (- 1 -1)
;; = 2
```

**Output.** `2`. Note it is *not* `1 - 2 - 3 = -4` and not `0 - 1 - 2 - 3`; the parens group to the right: `1 − (2 − (3 − 0))`.

**Worked example 3 — the combiner's argument order.**

**Problem.** Fold the strings `"a" "b" "c"` with the combiner `(lambda (x acc) (string-append acc x))` — which *prepends* the accumulator. Which string comes out?

**Code.**

```racket
(foldr (lambda (x acc) (string-append acc x)) "" (list "a" "b" "c"))
;; = (f "a" (f "b" (f "c" "")))
;; = (f "a" (f "b" "c"))
;; = (f "a" "cb")
;; = "cba"
```

**Output.** `"cba"` — the reversed string. Two lessons in one: the combiner receives **(element, accumulated result)** in that order (`x` first, `acc` second), and the accumulated result is the *right side* of the fold. Reversing the two arguments of `string-append` reversed the whole string.

## 4. foldr with lambda: counting and boolean folds

Not every fold uses a named operation like `+`. The general form is a two-argument `lambda`, conventionally `(lambda (x acc) ...)` — current element and accumulated result.

**Worked example 4 — counting with a fold.**

**Problem.** `count-evens` as a fold: walk the list, adding 1 to the accumulator exactly when the element is even.

**Code.**

```racket
;; count-evens-v3 : List-of-Number -> Number
;; produces how many elements are even, using foldr
(define (count-evens-v3 lst)
  (foldr (lambda (x acc) (if (even? x) (+ 1 acc) acc)) 0 lst))

(check-expect (count-evens-v3 (list 1 2 3 4 5 6)) 3)
```

**Trace** of the combiner's behavior: on `6` it's `(+ 1 0)` → `1`; on `5` it's `acc` → `1`; on `4` it's `(+ 1 1)` → `2`; … final answer `3`. **Output.** `3`.

**Worked example 5 — a boolean fold: "all even?".**

**Problem.** `all-even?` must be `#true` exactly when *every* element is even. The accumulator starts `#true` and each element must keep it `#true` — that's `and`.

**Code.**

```racket
;; all-even? : List-of-Number -> Boolean
;; produces #true if every element is even
(define (all-even? lst)
  (foldr (lambda (x acc) (and (even? x) acc)) #true lst))

(check-expect (all-even? (list 2 4 6)) #true)
(check-expect (all-even? (list 2 3 4)) #false)
```

**Output.** `#true` / `#false`. The `and` short-circuits: the first odd element poisons the accumulator forever after.

**Worked example 6 — length and max, two more folds.**

**Problem.** `my-length` and `my-max` with foldr. Length: every element contributes `(+ 1 acc)` — the element's *value* is irrelevant. Max: the combiner is just `max`, and the base is the first element (so the input must be non-empty — a precondition worth stating in the signature).

**Code.**

```racket
;; my-length2 : List-of-X -> Number
;; produces how many elements are in lst (one foldr call, no recursion)
(define (my-length2 lst)
  (foldr (lambda (x acc) (+ 1 acc)) 0 lst))

(check-expect (my-length2 (list 5 6 7)) 3)

;; my-max2 : List-of-Number -> Number
;; produces the largest element (assumes lst is non-empty)
(define (my-max2 lst)
  (foldr max (first lst) lst))

(check-expect (my-max2 (list 3 1 4 1 5)) 5)
```

**Output.** `3` and `5`. Look at `my-max2`: the combiner is the *named* function `max` — no `lambda` needed when the operation already exists.

## 5. Folds that build lists: reverse and flatten

`foldr`'s result type `Y` doesn't have to be a number. When `Y` is "a list", folds build lists.

**Worked example 7 — the reverse trap.**

**Problem.** Reverse a list with one `foldr`. The "obvious" combiner, `cons`, gives back the *original* list — figure out why, then find the combiner that reverses.

**Code and analysis.**

```racket
;; (foldr cons empty lst) rebuilds the ORIGINAL list:
(foldr cons empty (list 1 2 3))               ; => (list 1 2 3)  still forward!
;; Why?  (cons 1 (cons 2 (cons 3 empty))) is exactly how the input
;; was built.  To reverse, the accumulated result must go FIRST,
;; i.e. PREPENDED to the current element's front... but cons builds
;; with the element first.  The fix: append the single element at
;; the END of the accumulated result.

;; my-reverse2 : List-of-X -> List-of-X
;; produces lst with its elements in the opposite order
(define (my-reverse2 lst)
  (foldr (lambda (x acc) (append acc (list x))) empty lst))

(check-expect (my-reverse2 (list 1 2 3)) (list 3 2 1))
```

**Trace:** foldr processes `3` first: `(append empty (list 3))` → `(3)`. Then `2`: `(append (list 3) (list 2))` → `(3 2)`. Then `1`: `(append (list 3 2) (list 1))` → `(3 2 1)`. **Output.** `(list 3 2 1)`. The trap: `cons` puts the *element* on the front, but foldr hands you elements from the *back* first — so the front element arrives last and would be prepended last, staying in front. (Trade-off note: `append` copies, so this reverse is O(n²); fine for teaching, worth knowing later.)

**Worked example 8 — flatten a list of lists.**

**Problem.** `flatten-nested` turns `(list (list 1 2) (list 3) empty (list 4 5))` into `(list 1 2 3 4 5)`.

**Code.** The combiner is literally `append`; the base is `empty`:

```racket
;; flatten-nested : List-of-List-of-X -> List-of-X
;; concatenates all the inner lists, in order
(define (flatten-nested lst)
  (foldr append empty lst))

(check-expect (flatten-nested (list (list 1 2) (list 3) empty (list 4 5)))
              (list 1 2 3 4 5))
```

**Output.** `(list 1 2 3 4 5)`. Note that `empty` inside the input is simply absorbed — `(append x empty) = x`.

## 6. The summary table

| Shape | Hand-written | One line |
|---|---|---|
| sum a list | `my-sum` | `(foldr + 0 lst)` |
| product a list | `my-product` | `(foldr * 1 lst)` |
| concatenate strings | `my-strings-concat` | `(foldr string-append "" lst)` |
| count elements | `my-length` | `(foldr (lambda (x acc) (+ 1 acc)) 0 lst)` |
| every element even? | `all-even?` recursion | `(foldr (lambda (x acc) (and (even? x) acc)) #true lst)` |
| copy a list | — | `(foldr cons empty lst)` |
| reverse a list | `my-reverse` | `(foldr (lambda (x acc) (append acc (list x))) empty lst)` |
| flatten nested lists | `llon-flatten` (unit 05) | `(foldr append empty lst)` |

One function, eight uses. The three template shapes of unit 05 — transform (`map`), keep (`filter`), combine (`foldr`) — are now all packaged.

## 7. Gotchas

```racket
;; (1) combiner argument ORDER: (lambda (x acc) ...) — element FIRST,
;;     accumulated result SECOND.  Flip them and non-commutative
;;     operations change their answer (Section 3's "cba" example).
;;
;; (2) BASE must be the identity of COMBINE: + needs 0, * needs 1,
;;     string-append needs "", cons needs empty.
;;     (foldr + 1 (list 1 2 3)) = 7, not 6 — a silent off-by-base.
;;
;; (3) the combiner takes TWO arguments; a unary lambda is an error.
;;
;; (4) foldr folds RIGHT-TO-LEFT; foldl folds LEFT-TO-RIGHT.  Both
;;     call the combiner as (f element accumulated-result), so:
;;       (foldr f base (list a b c)) = (f a (f b (f c base)))
;;       (foldl f base (list a b c)) = (f c (f b (f a base)))
;;     For commutative operations (+ and *) the two agree, which is
;;     why the direction is easy to forget about.  With cons they
;;     differ visibly — foldl + cons even REVERSES the list:
(foldr - 0 (list 1 2 3))                       ; => 2   (folds right)
(foldl - 0 (list 1 2 3))                       ; => 2   (folds left; same answer here by luck)
(foldl cons empty (list 1 2 3))                ; => (list 3 2 1)  reversed!
```

Gotcha (2) is the classic silent bug: the base is the *identity* of the operation, not "zero-ish". `+` wants `0` (`x + 0 = x`), `*` wants `1` (`x * 1 = x`), `string-append` wants `""`, `cons` wants `empty`. Get it wrong and the answer is off by exactly the base — with no error message.

## 8. Why this matters

`foldr` is the *reduce* you'll meet in every functional language (and as `reduce`/`inject` in Python/Ruby, `reduce` in JavaScript, `fold` in Rust/Swift). More importantly: recognizing "this is a fold" lets you think about a whole class of functions at once. When you see "squash a list into one value," you no longer write a `cond`; you ask two questions — *what operation? what identity?* — and the answer is the program.

## 9. Fun hook

`foldr` is the warehouse worker on the packing line. The empty list is an empty box (`base`); each element is an item, and `combine` is the packer's one move. Working *right to left*, the packer picks up item `c`, wraps the empty box, then item `b` gets wrapped around that, then item `a` around the whole thing. The box you get at the end has `a` on the outside — which is why the first element is the last thing wrapped, and why `foldr` "reaches into" the list from the back. `foldl` is the same packer, but the line runs the other way: the *front* item gets wrapped first, so in the final bundle it's deepest inside. For `+` it doesn't matter how you wrap — the total weight is the same. For `cons`, the wrapping order is the list itself.

**Before moving on:** run `racket 02-foldr.rkt` and read the output against the final block's `; expect` comments — including the foldl reversal at the end.

Next: `03-generic-functions.md` — where we reimplement `map`, `filter`, and `foldr` from the templates, meet type variables (`X -> Y`), and run the whole move on trees with `abstract-tree`.
