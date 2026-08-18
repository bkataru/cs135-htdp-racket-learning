# 03 — Generic functions: my-map, my-filter, my-foldr, and abstract trees

**Language:** ISL+ — needs `lambda`, `map`, `filter`, `foldr` (we reimplement all three here), plus structs for the tree half. Run `racket 03-generic-functions.rkt`.

**Learning goals.** After this file you can:

- derive `my-map`, `my-filter`, and `my-foldr` mechanically from the structural list template;
- read and write signatures with **type variables**: `(X -> Y)`, `(X -> Boolean)`, `(X Y -> Y)`;
- state what a **parametric data definition** is (`List-of-X`, `BT-of-X`) and why one generic function serves every instantiation;
- define `abstract-tree` — the tree analogue of the list folds — and reimplement `tree-sum`, `tree-height`, `tree-count-nodes`, `tree-product`, `tree-all-positive?`, and even `tree-map` in terms of it;
- prove your reimplementations agree with the built-ins.

---

## 1. The template is the source of truth

Unit 05 taught: every list function comes from the same structural template, because the template mirrors the data definition.

```racket
;;   (define (lst-fn lst)
;;     (cond
;;       [(empty? lst) ...BASE...]
;;       [else (...COMBINE... (first lst) (lst-fn (rest lst)))]))
```

Now we flip our perspective: the template is not something each function re-derives — it is a *program skeleton* that three standard functions fill in for us. `my-map`, `my-filter`, and `my-foldr` are those three fillings, written once, with the changing parts as parameters. In files 01–02 you used the built-ins; now you build them.

## 2. Worked example 1 — my-map, from the template

**Problem.** Reimplement `map` from the template. Don't use the built-in.

**Design-recipe steps.** Data: `List-of-X`. The recursive case must produce `(cons ??? (my-map f (rest lst)))`. What goes in the hole? The template says "combine `(first lst)` with the recursion" — and in a *map*, the combination is: apply `f` to the first element and `cons` the result.

**Code.**

```racket
;; my-map : (X -> Y) List-of-X -> List-of-Y
;; produces a new list by applying f to every element of lst
;; (a reimplementation of the built-in map)
(define (my-map f lst)
  (cond
    [(empty? lst) empty]
    [else (cons (f (first lst)) (my-map f (rest lst)))]))

(check-expect (my-map sqr (list 1 2 3)) (list 1 4 9))
(check-expect (my-map (lambda (x) (* 2 x)) (list 1 2 3)) (list 2 4 6))
(check-expect (my-map string-upcase (list "hi" "yo")) (list "HI" "YO"))
(check-expect (my-map number->string (list 1 2 3)) (list "1" "2" "3"))
```

**Substitution trace:**

```racket
;;   (my-map sqr (list 1 2 3))
;; = (cons (sqr 1) (my-map sqr (list 2 3)))
;; = (cons 1 (cons (sqr 2) (my-map sqr (list 3))))
;; = (cons 1 (cons 4 (cons (sqr 3) (my-map sqr empty))))
;; = (cons 1 (cons 4 (cons 9 empty)))
;; = (list 1 4 9)
```

**Output.** `(list 1 4 9)` — and the four `check-expect`s show the *same* `my-map` handling numbers, numbers via lambda, strings, and a number→string conversion. That is the payoff of the signature.

## 3. Type variables: reading `(X -> Y)`

The signature `my-map : (X -> Y) List-of-X -> List-of-Y` uses **type variables**. Read it precisely:

- `X` and `Y` are *placeholders for types*. `X -> Y` means "a function that maps any type `X` to any type `Y`".
- `List-of-X` is the *same* `X` as in `X -> Y`: the list's elements must be exactly the type the function consumes.
- Because `X` and `Y` can be instantiated with anything, **one** `my-map` covers every concrete case: `Number -> Number`, `String -> String`, `Number -> String`, `Point -> Number`…

| Signature | Instantiation | Concrete meaning |
|---|---|---|
| `(X -> Y) List-of-X -> List-of-Y` | X=Number, Y=Number | square every number |
| | X=String, Y=String | uppercase every string |
| | X=Number, Y=String | `number->string` every number |
| | X=Point, Y=Number | extract every x-coordinate |

When two variables appear (`X` and `Y`) they *may* be the same type but don't have to be. When one variable appears twice (`X` in `List-of-X` and in `X -> Y`) it **must** be the same type both places. That consistency requirement is what makes the signature checkable by you, by Aaron, and eventually by a type checker.

## 4. Worked example 2 — my-filter, from the template

**Problem.** Reimplement `filter`.

**Design-recipe steps.** Same template, different decision in the recursive case: *if* the first element passes the test, keep it (cons it); otherwise skip it (just recurse).

**Code.**

```racket
;; my-filter : (X -> Boolean) List-of-X -> List-of-X
;; produces the sublist of lst whose elements pass the keep? test
;; (a reimplementation of the built-in filter)
(define (my-filter keep? lst)
  (cond
    [(empty? lst) empty]
    [else (if (keep? (first lst))
              (cons (first lst) (my-filter keep? (rest lst)))
              (my-filter keep? (rest lst)))]))

(check-expect (my-filter positive? (list -1 2 -3 4)) (list 2 4))
(check-expect (my-filter even? (list 1 2 3 4 5 6)) (list 2 4 6))
```

**Substitution trace:**

```racket
;;   (my-filter positive? (list -1 2 -3))
;; = (my-filter positive? (list 2 -3))      ; -1 fails: drop it
;; = (cons 2 (my-filter positive? (list -3))) ; 2 passes: keep it
;; = (cons 2 (my-filter positive? empty))   ; -3 fails: drop it
;; = (cons 2 empty)
;; = (list 2)
```

**Output.** `(list 2 4)` and `(list 2 4 6)`. Note the signature: `(X -> Boolean)` — a **predicate** — and the output type is `List-of-X`, *the same* X as the input. `filter` can never change the type of the elements; it can only remove some.

## 5. Worked example 3 — my-foldr, from the template

**Problem.** Reimplement `foldr`.

**Design-recipe steps.** Now the base case is *not* `empty` — the result is a single value `Y`, and `base` is its starting point. The recursive case hands the first element and the recursion's result to the combiner.

**Code.**

```racket
;; my-foldr : (X Y -> Y) Y List-of-X -> Y
;; (my-foldr f base empty) = base
;; (my-foldr f base (cons x xs)) = (f x (my-foldr f base xs))
;; (a reimplementation of the built-in foldr)
(define (my-foldr f base lst)
  (cond
    [(empty? lst) base]
    [else (f (first lst) (my-foldr f base (rest lst)))]))

(check-expect (my-foldr + 0 (list 1 2 3 4)) 10)
(check-expect (my-foldr * 1 (list 2 3 4)) 24)
(check-expect (my-foldr cons empty (list 1 2 3)) (list 1 2 3))
(check-expect (my-foldr string-append "" (list "a" "b" "c")) "abc")
```

**Substitution trace:**

```racket
;;   (my-foldr + 0 (list 1 2 3))
;; = (+ 1 (my-foldr + 0 (list 2 3)))
;; = (+ 1 (+ 2 (my-foldr + 0 (list 3))))
;; = (+ 1 (+ 2 (+ 3 (my-foldr + 0 empty))))
;; = (+ 1 (+ 2 (+ 3 0)))
;; = (+ 1 (+ 2 3))
;; = (+ 1 5)
;; = 6
```

**Output.** `10`, `24`, `(list 1 2 3)`, `"abc"`. The signature `(X Y -> Y) Y List-of-X -> Y` says it all: the combiner takes an element (`X`) and an accumulator (`Y`) and returns a new accumulator (`Y`); the base is the first accumulator; the final result is a `Y`.

## 6. Worked example 4 — our versions agree with the built-ins

**Problem.** Convince yourself (and your future self) that the reimplementations are correct.

**Recipe steps.** Test them against the built-ins on the same input, and compare with `equal?`:

**Code.**

```racket
(define lst1 (list 3 1 4 1 5 9 2 6))

(check-expect (equal? (my-map sqr lst1) (map sqr lst1)) #true)
(check-expect (equal? (my-filter even? lst1) (filter even? lst1)) #true)
(check-expect (equal? (my-foldr + 0 lst1) (foldr + 0 lst1)) #true)
(check-expect (equal? (my-foldr cons empty lst1) (foldr cons empty lst1)) #true)
(check-expect (equal? (my-filter (lambda (n) (> n 4)) lst1)
                      (filter (lambda (n) (> n 4)) lst1)) #true)
```

**Output.** `#true` five times. If `my-map` disagreed with `map` on any input, either your reimplementation or your mental model of `map` is wrong — these checks are the fastest way to find out which.

## 7. Parametric data definitions

A data definition can have type variables too. This is the *parametric* data definition:

```racket
;; A List-of-X is one of:
;;   - empty
;;   - (cons X List-of-X)
;;
;; X is a TYPE VARIABLE: it stands for ANY type.  Fill it in to get
;; concrete types:
;;   List-of-Number          (list 1 2 3)
;;   List-of-String          (list "a" "b")
;;   List-of-Point           (list (make-point 3 4) ...)
;;   List-of-List-of-Number  (list (list 1 2) (list 3))
;;
;; The signature (X -> Y) in my-map says: "any function that maps one
;; type X to one type Y".  The SAME my-map works for every instantiation
;; — that is what makes it a GENERIC function.
(define-struct point (x y))
(define pts2 (list (make-point 3 4) (make-point -1 7)))

(my-map point-x pts2)                ; => (list 3 -1)
(my-map (lambda (p) (sqrt (+ (sqr (point-x p)) (sqr (point-y p))))) pts2)
;; => (list 5 #i7.0710678118654755)  (distances from the origin; ISL+ prints
;;                                    inexact numbers with a #i prefix)
```

Why does this matter? In unit 05 you proved properties like "the template mirrors the data definition." The template for `List-of-Number` and `List-of-String` was *the same template* — you were just filling it in with different element types. A parametric data definition says that explicitly: there was never a separate "number list template" and "string list template", there is one `List-of-X` template, and the functions that respect it (`my-map`, `my-filter`, `my-foldr`) are generic — they work for *every* instantiation of `X`. That is parametric polymorphism, Racket style. (The syllabus names this "parametric data definitions / generic functions"; the type-theory vocabulary — *polymorphism*, *universal quantification* — you can meet in a later PL course.)

## 8. The same move on trees: abstract-tree

The best test of whether you understand the list abstraction is whether you can repeat it on a *different* data structure. Trees have two recursive branches instead of one — the template changes, the move doesn't.

```racket
;; A BT-of-X (binary tree of X's) is one of:
;;   - empty
;;   - (make-node X BT-of-X BT-of-X)
(define-struct node (val left right))

;;        5
;;       / \
;;      3   8
(define t1 (make-node 5 (make-node 3 empty empty) (make-node 8 empty empty)))

;; The structural template for ANY BT-of-X function:
;;
;;   (define (tree-fn t)
;;     (cond
;;       [(empty? t) ...BASE...]
;;       [else (...COMBINE... (node-val t)
;;                            (tree-fn (node-left t))
;;                            (tree-fn (node-right t)))]))
;;
;; Same abstraction move as lists: hold the recursion fixed, take
;; the BASE and the COMBINE as parameters.
```

**Worked example 5 — define abstract-tree.**

**Problem.** Write `abstract-tree`: a generic tree-processing function that takes the base (leaf case) and a combine-node function, then folds the tree.

**Design-recipe steps.** Data: `BT-of-X`. Base case: `base` (a value — note the leaf carries no data, so the leaf case needs no input; some variants take a *function* for the leaf case, ours takes the value directly). Recursive case: `combine` receives the node's value and the two folded subtrees.

**Code.**

```racket
;; abstract-tree : Y (X Y Y -> Y) BT-of-X -> Y
;; folds the tree:
;;   (abstract-tree base combine empty) = base
;;   (abstract-tree base combine (make-node v l r))
;;     = (combine v
;;                (abstract-tree base combine l)
;;                (abstract-tree base combine r))
(define (abstract-tree base combine t)
  (cond
    [(empty? t) base]
    [else (combine (node-val t)
                   (abstract-tree base combine (node-left t))
                   (abstract-tree base combine (node-right t)))]))

;; substitution trace on t1:
;;   (abstract-tree 0 (lambda (v l r) (+ v l r)) t1)
;; = (combine 5
;;            (abstract-tree 0 combine (make-node 3 empty empty))   ; = (+ 3 0 0) = 3
;;            (abstract-tree 0 combine (make-node 8 empty empty)))  ; = (+ 8 0 0) = 8
;; = (+ 5 3 8)
;; = 16
```

**Output.** `16` — the trace shows the two leaves folding to `3` and `8`, then `combine` gluing them with `5`.

## 9. Worked example 6 — every tree function becomes a one-liner

**Problem.** Reimplement unit 05's `tree-sum`, `tree-height`, `tree-count-nodes`, plus `tree-product` and `tree-all-positive?`, all via `abstract-tree`.

**Design-recipe steps.** For each: pick `base` (the identity for the empty tree) and the `combine` lambda. Sum needs `0` and `(+ v l r)`; height needs `0` and `(+ 1 (max l r))`; count needs `0` and `(+ 1 l r)`; product needs `1` and `(* v l r)`; the boolean needs `#true` and `(and (positive? v) l r)`.

**Code.**

```racket
;; every tree function from unit 05 becomes a one-liner:
(define (tree-sum-v2 t) (abstract-tree 0 (lambda (v l r) (+ v l r)) t))
(define (tree-height-v2 t) (abstract-tree 0 (lambda (v l r) (+ 1 (max l r))) t))
(define (tree-count-nodes t) (abstract-tree 0 (lambda (v l r) (+ 1 l r)) t))
(define (tree-product t) (abstract-tree 1 (lambda (v l r) (* v l r)) t))
(define (tree-all-positive? t)
  (abstract-tree #true (lambda (v l r) (and (positive? v) l r)) t))

(check-expect (tree-sum-v2 t1) 16)
(check-expect (tree-height-v2 t1) 2)
(check-expect (tree-count-nodes t1) 3)
(check-expect (tree-product t1) 120)
(check-expect (tree-all-positive? t1) #true)
```

**Output.** `16`, `2`, `3`, `120`, `#true`. Five unit-05 functions, each previously a 6-line `cond` recursion, now five one-liners sharing one skeleton.

## 10. Worked example 7 — abstract-tree also builds trees: tree-map

**Problem.** Abstract over trees even for *transformations*: define `tree-map : (X -> Y) BT-of-X -> BT-of-Y`, the tree analogue of `map`.

**Design-recipe steps.** The result must be a *tree*, so `base` is `empty` and the combine case must *rebuild* a node: `(make-node (f v) l r)` — note `l` and `r` are already-transformed subtrees, because the recursion handed them over after transformation. `abstract-tree` is not just for squashing; it composes.

**Code.**

```racket
;; tree-map : (X -> Y) BT-of-X -> BT-of-Y
;; produces a new tree with f applied to every node value
(define (tree-map f t)
  (abstract-tree empty
                 (lambda (v l r) (make-node (f v) l r))
                 t))

;;        10
;;       /  \
;;      4    7
;;     / \    \
;;    1   6    9
(define t2
  (make-node 10
             (make-node 4 (make-node 1 empty empty) (make-node 6 empty empty))
             (make-node 7 empty (make-node 9 empty empty))))

(check-expect (tree-sum-v2 t2) 37)
(check-expect (tree-height-v2 t2) 3)
(check-expect (tree-count-nodes t2) 6)
(check-expect (tree-product t2) 15120)
(check-expect (tree-all-positive? t2) #true)
(check-expect (tree-map sqr t2)
              (make-node 100
                         (make-node 16 (make-node 1 empty empty) (make-node 36 empty empty))
                         (make-node 49 empty (make-node 81 empty empty))))
(check-expect (tree-sum-v2 (tree-map sqr t2)) 283)
```

**Output.** `37`, `3`, `6`, `15120`, `#true` on `t2`; `(tree-map sqr t2)` prints the squared tree (`100` at the root, `16/1/36` and `49/81` below); and `(tree-sum-v2 (tree-map sqr t2))` = `283` — a *composed* computation, two generic functions piped together.

## 11. The abstraction table (whole unit in one view)

| Template | Data | Function | Signature |
|---|---|---|---|
| transform every element | `List-of-X` | `my-map` | `(X -> Y) List-of-X -> List-of-Y` |
| keep the ones that pass | `List-of-X` | `my-filter` | `(X -> Boolean) List-of-X -> List-of-X` |
| combine all into one | `List-of-X` | `my-foldr` | `(X Y -> Y) Y List-of-X -> Y` |
| combine all into one | `BT-of-X` | `abstract-tree` | `Y (X Y Y -> Y) BT-of-X -> Y` |

`abstract-tree` is to `BT-of-X` what `my-foldr` is to `List-of-X` — and `tree-map` shows it also subsumes `my-map`'s job on trees. One idea, four instantiations.

## 12. Gotchas

```racket
;; (1) a type variable must be CONSISTENT within one signature:
;;     in my-map, the X of "List-of-X" and the X of "(X -> Y)" are
;;     the SAME type.  Feed my-map a (Number -> String) function and
;;     it works on List-of-Number and produces List-of-String —
;;     never a mix.
;;
;; (2) in my-foldr, the base's type, the combiner's SECOND argument
;;     type, and the final result type are all the SAME type Y.
;;
;; (3) abstract-tree's combine must accept whatever the recursion
;;     hands it: values folded from empty are base, so combine must
;;     be defined at base too.  Number base + a combine that adds
;;     lists?  Type clash at runtime.
;;
;; (4) the recursion never disappears — my-map, my-filter, my-foldr
;;     and abstract-tree still recurse internally.  The abstraction
;;     means YOU stop writing that recursion, not that recursion is
;;     gone.  The template is still the source of truth for when to
;;     use which HOF.
```

The deeper version of (4): abstraction buys *reuse*, not *magic*. If you ever get stuck on "which HOF should I use?", go back to the template — the shape of the data's recursion *is* the answer.

## 13. Why this matters

You now own the complete abstraction toolkit of the block: `map`, `filter`, `foldr` on lists and `abstract-tree` on trees — and you can *rebuild* all of them from first principles. That last part is the difference between "knows the library" and "understands the pattern": when you meet a new data structure (a directory tree, a syntax tree, a decision tree), you won't hope someone wrote a library for it; you'll write the `abstract-tree` for it yourself. And type variables (`X`, `Y`) are the first step into type theory proper — every modern language's generics (Java `<T>`, C++ templates, Rust generics) is this same idea, wearing different clothes.

## 14. Fun hook

The design recipe is the car mechanic's manual, and `abstract-tree` is the one tool in the box that fits every bolt on the suspension. `tree-sum` and `tree-height` look like different problems — one adds, one measures — but the tool doesn't care: you just swap the bit (the `combine` lambda) and the depth stop (the `base`). The mechanic who understands *why* the ratchet works can rebuild the whole suspension; the one who memorized "turn left to loosen" is lost on the second car. You've just become the first mechanic.

**Before moving on:** run `racket 03-generic-functions.rkt` and match the output to the `; expect` comments in the final block. Then do `assignments.md` — every problem is solvable with exactly the material of these three files.
