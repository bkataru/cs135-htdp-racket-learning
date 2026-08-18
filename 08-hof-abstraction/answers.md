# Unit 08 — Answers: Higher-Order Functions & Abstraction

Full solutions for every problem in `assignments.md`. Each solution is followed by an explanation; the hard problems (HW2, HW6, HW8) include traces. All code below is verified — it is copied from `solutions.rkt`, which you can run with `racket solutions.rkt` (EXIT 0; the printed values match the `; expect` comments).

**Why trace by hand?** The substitution traces are the fastest way to *know* — not guess — what a fold does. When a fold misbehaves, you don't debug by staring; you unroll it one step at a time, exactly as below.

---

## IN-CLASS

### IC1 — count-positives

```racket
(define (count-positives lst)
  (length (filter positive? lst)))

(check-expect (count-positives (list -1 2 -3 4)) 2)
(check-expect (count-positives empty) 0)
```

**Why it works.** "Count the elements that pass a test" decomposes into two existing pieces: `filter` produces the sublist of survivors, `length` measures it. The type of `(filter positive? lst)` is `List-of-Number` — exactly `length`'s input. The composition `(length (filter ...))` is a *pipeline*: read it left to right as "length of the filtered list." Edge case: `(filter positive? empty)` = `empty`, and `(length empty)` = `0` — the `empty` case falls out with no special-casing.

### IC2 — sum-of-squares

```racket
(define (sum-of-squares lst)
  (foldr + 0 (map sqr lst)))

(check-expect (sum-of-squares (list 1 2 3)) 14)
(check-expect (sum-of-squares empty) 0)
```

**Why it works.** Two shapes compose: first *transform* every element (`map sqr`), then *combine* the results (`foldr + 0`). The order of the pipeline matches the words: "sum of the squares" = fold `+` over the mapped squares. Trace: `(map sqr (list 1 2 3))` → `(list 1 4 9)`; `(foldr + 0 (list 1 4 9))` = `(+ 1 (+ 4 (+ 9 0)))` = `14`.

### IC3 — total-string-length

```racket
(define (total-string-length lst)
  (foldr + 0 (map string-length lst)))

(check-expect (total-string-length (list "a" "bb" "ccc")) 6)
(check-expect (total-string-length empty) 0)
```

**Why it works.** Same shape as IC2, different transform: `map string-length` turns the list of strings into a list of numbers, `foldr + 0` sums them. This is the pattern to internalize: **map changes the elements' type, foldr collapses the list.** Nearly every "compute something about all elements" problem is exactly these two pieces.

### IC4 — keep-positives

```racket
(define (keep-positives lst)
  (filter positive? lst))

(check-expect (keep-positives (list -1 2 -3 4)) (list 2 4))
(check-expect (keep-positives empty) empty)
```

**Why it works.** The function is literally `filter` with the predicate filled in. The hand-written unit-05 version chose, per element, *cons it or drop it* — that decision is now the predicate alone. The `empty` case is handled by `filter`'s contract: filtering an empty list is `empty`. Note: you cannot get *more* elements out than went in — `filter` is a sublist selector.

### IC5 — my-filter (reimplement a HOF)

```racket
(define (my-filter keep? lst)
  (cond
    [(empty? lst) empty]
    [else (if (keep? (first lst))
              (cons (first lst) (my-filter keep? (rest lst)))
              (my-filter keep? (rest lst)))]))

(check-expect (my-filter positive? (list -1 2 3)) (list 2 3))
(check-expect (my-filter even? (list 1 2 3 4)) (list 2 4))
```

**Why it works — and how to derive it from the template.** The list template says: empty → base (here `empty`, because the output is a list), else combine `(first lst)` with the recursion. In a *filter*, "combine" is a *decision*: if the first element passes `keep?`, it joins the filtered rest; otherwise the filtered rest *is* the answer. The two branches of the `if` are exactly the two possibilities — keep or drop. This is the cleanest possible demonstration that the template *is* the program: you never invent structure, you only fill in the one decision the problem asks about.

Trace: `(my-filter positive? (list -1 2 3))` → drop `-1` → keep `2` → keep `3` → `(list 2 3)`.

### IC6 — abstract-tree + tree-product

```racket
(define (abstract-tree base combine t)
  (cond
    [(empty? t) base]
    [else (combine (node-val t)
                   (abstract-tree base combine (node-left t))
                   (abstract-tree base combine (node-right t)))]))

(define (tree-product t)
  (abstract-tree 1 (lambda (v l r) (* v l r)) t))

(check-expect (tree-product t1) 120)
(check-expect (tree-product t2) 15120)
```

**Why it works.** The tree template has *two* recursive branches, so the combine function receives *three* arguments: the node value and the two folded subtrees. `base` handles the empty leaf. `tree-product` fills in the fold: identity `1` for the empty tree (multiplying by nothing leaves the product unchanged), and `(* v l r)` at each node. On `t1`:

```
(abstract-tree 1 (lambda (v l r) (* v l r)) t1)
= (combine 5 (fold of 3-leaf) (fold of 8-leaf))
= (* 5 (* 3 1 1) (* 8 1 1))
= (* 5 3 8)
= 120
```

The point of `abstract-tree`: `tree-product` contains **zero** recursion of its own. The recursion lives once, in `abstract-tree`; `tree-product` is only the "what to do at a node" bit.

---

## HOMEWORK

### HW1 — my-length via one foldr

```racket
(define (my-length lst)
  (foldr (lambda (x acc) (+ 1 acc)) 0 lst))

(check-expect (my-length (list 5 6 7)) 3)
(check-expect (my-length empty) 0)
```

**Why it works.** Every element contributes exactly `1` to the accumulator, regardless of its value — so the combiner ignores `x` completely. Trace: `(foldr f 0 (list 5 6 7))` = `(f 5 (f 6 (f 7 0)))` = `(f 5 (f 6 1))` = `(f 5 2)` = `3`. This is the extreme case of a fold: the element is a *count*, not a value.

### HW2 — my-reverse via one foldr

```racket
(define (my-reverse lst)
  (foldr (lambda (x acc) (append acc (list x))) empty lst))

(check-expect (my-reverse (list 1 2 3)) (list 3 2 1))
(check-expect (my-reverse (list 1 2 3 4 5)) (list 5 4 3 2 1))
```

**Why the obvious combiner fails — trace it.** The trap: `(foldr cons empty (list 1 2 3))` rebuilds the original list. Unroll it:

```
(foldr cons empty (list 1 2 3))
= (cons 1 (cons 2 (cons 3 empty)))     ; foldr hands you 3 first, then 2, then 1
= (list 1 2 3)
```

The order in which foldr *delivers* elements (rightmost first) and the position where `cons` *places* each element (front) cancel out. To reverse, each new element must go at the *back* — `(append acc (list x))` — so the accumulated result is always in front:

```
(foldr (lambda (x acc) (append acc (list x))) empty (list 1 2 3))
= (append (list 1) empty)            ; x = 3, acc = empty  → (3)
= (append (list 2) (list 3))         ; x = 2, acc = (3)    → (3 2)
= (append (list 1) (list 3 2))       ; x = 1, acc = (3 2)  → (3 2 1)
= (list 3 2 1)
```

Trade-off note: `append` copies its first argument, so this is O(n²). That's fine at this stage — and it's exactly the kind of thing you'll later replace with a left fold (which, as `02-foldr.rkt` shows, reverses with plain `cons`: `(foldl cons empty lst)`).

### HW3 — all-even?

```racket
(define (all-even? lst)
  (foldr (lambda (x acc) (and (even? x) acc)) #true lst))

(check-expect (all-even? (list 2 4 6)) #true)
(check-expect (all-even? (list 2 3 4)) #false)
(check-expect (all-even? empty) #true)
```

**Why it works.** A "for all elements" test is a boolean fold: start with `#true` (vacuously true for the empty list — every element of an empty list is even), and each element must *preserve* truth, which is `and`. The empty case: `(foldr f #true empty)` = `#true` — correct, and you got it for free. Once any odd element appears, `(and #false acc)` = `#false` forever after; `and` short-circuits.

### HW4 — price-lines

```racket
(define (price-lines lst)
  (map (lambda (p) (string-append "$" (number->string p) ".00")) lst))

(check-expect (price-lines (list 3 25)) (list "$3.00" "$25.00"))
(check-expect (price-lines empty) empty)
```

**Why it works.** Transform every price into a string — that's a `map`. The per-element operation is a `lambda` because it's a *custom* assembly: `number->string` converts, `string-append` glues the pieces. This is the standard "formatting" pattern: `map` + a small `lambda` + string functions. `(price-lines empty)` = `empty` because `map` over an empty list is empty — again, the edge case needs no code.

### HW5 — flatten-nested

```racket
(define (flatten-nested lst)
  (foldr append empty lst))

(check-expect (flatten-nested (list (list 1 2) (list 3) empty (list 4 5)))
              (list 1 2 3 4 5))
(check-expect (flatten-nested empty) empty)
```

**Why it works.** Flattening is "combine all the inner lists" — a fold whose combine operation already exists as `append` and whose identity is `empty`. Trace: `(foldr append empty (list (list 1 2) (list 3) empty (list 4 5)))` = `(append (list 1 2) (append (list 3) (append empty (append (list 4 5) empty))))` = `(list 1 2 3 4 5)`. The empty inner list contributes nothing, exactly like `0` contributes nothing to a sum.

### HW6 — tree-height via abstract-tree

```racket
(define (tree-height t)
  (abstract-tree 0 (lambda (v l r) (+ 1 (max l r))) t))

(check-expect (tree-height t1) 2)
(check-expect (tree-height t2) 3)
(check-expect (tree-height empty) 0)
```

**Why it works.** Height is a fold with base `0` (the empty tree has height 0). At a node, the height is `1` (the node itself) plus the height of the *taller* subtree — `(max l r)`. The node value `v` is irrelevant to height, so the lambda ignores it. Trace on `t1`:

```
(tree-height (make-node 5 (make-node 3 empty empty) (make-node 8 empty empty)))
= (combine 5 (tree-height (make-node 3 empty empty))
             (tree-height (make-node 8 empty empty)))
= (combine 5 (combine 3 0 0) (combine 8 0 0))
= (+ 1 (max 1 1))
= 2
```

### HW7 — tree-map via abstract-tree

```racket
(define (tree-map f t)
  (abstract-tree empty
                 (lambda (v l r) (make-node (f v) l r))
                 t))

(check-expect (tree-map sqr t1)
              (make-node 25 (make-node 9 empty empty) (make-node 64 empty empty)))
(check-expect (tree-map sqr t2)
              (make-node 100
                         (make-node 16 (make-node 1 empty empty) (make-node 36 empty empty))
                         (make-node 49 empty (make-node 81 empty empty))))
```

**Why it works.** The trick: `abstract-tree`'s result type `Y` can itself be a tree. Base = `empty` (map of an empty tree is empty). Combine case = *rebuild* the node with the transformed value: `(make-node (f v) l r)` — where `l` and `r` are already-mapped subtrees, because the recursion hands them over transformed. Read the second `check-expect` as the spec: every value in `t2` is squared, and the *shape* is untouched. If you also define `tree-sum-v2` via `abstract-tree`, then `(tree-sum-v2 (tree-map sqr t2))` = `100+16+1+36+49+81` = `283` — two generic functions composed.

### HW8 (challenge) — filter-via-foldr

```racket
(define (filter-via-foldr keep? lst)
  (foldr (lambda (x acc) (if (keep? x) (cons x acc) acc)) empty lst))

(check-expect (filter-via-foldr positive? (list -1 2 -3 4)) (list 2 4))
(check-expect (filter-via-foldr even? (list 1 2 3 4 5 6)) (list 2 4 6))
```

**Why it works — and why it's the deepest problem in the set.** Compare with IC5: `my-filter` recurses explicitly and branches on the test; `filter-via-foldr` moves that branch *inside the combiner*. The foldr combiner is called as `(f x acc)` for each element: keep → `(cons x acc)`, drop → `acc` unchanged. Because foldr delivers elements right-to-left and `cons` prepends, the survivors come out in the original order. Trace on `(list -1 2 3)` with `positive?`:

```
(foldr f empty (list -1 2 3))
= (f -1 (f 2 (f 3 empty)))          ; x = 3: keep   → (cons 3 empty) = (3)
= (f -1 (f 2 (3)))                  ; x = 2: keep   → (cons 2 (3)) = (2 3)
= (f -1 (2 3))                      ; x = -1: drop  → (2 3)
= (list 2 3)
```

**The insight.** `filter` is not a primitive operation — it is `foldr` wearing a costume: *fold over the list; the combiner decides, per element, whether the element joins the accumulator.* If you can reduce `filter` to `foldr`, you have seen that one universal pattern (fold) underlies transform, select, and combine — the entire unit in a single function.

---

## What to check before moving on

1. Run `racket solutions.rkt` — EXIT 0, and every printed value matches its `; expect` comment.
2. For each of your own solutions: does it contain explicit recursion where the problem forbade it? (Only IC5, IC6, and HW8 *should*.)
3. Can you now write `my-map`, `my-filter`, `my-foldr`, and `abstract-tree` from a blank file, given only the data definitions? If yes, the abstraction block has landed. If no, re-read `03-generic-functions.md` — the templates are the whole trick.
