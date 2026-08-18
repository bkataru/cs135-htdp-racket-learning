# Unit 08 — Assignments: Higher-Order Functions & Abstraction

All problems are solvable with the material in `01-map-filter.md`, `02-foldr.md`, `03-generic-functions.md`. Verify each function with `check-expect` in DrRacket, then check your work against `answers.md` and `solutions.rkt`. Every solution must avoid explicit recursion **except** where the problem says to reimplement a HOF (IC5, IC6, HW8).

**Shared data for the tree problems (IC6, HW6, HW7):**

```racket
(define-struct node (val left right))

;;        5
;;       / \
;;      3   8
(define t1 (make-node 5 (make-node 3 empty empty) (make-node 8 empty empty)))

;;        10
;;       /  \
;;      4    7
;;     / \    \
;;    1   6    9
(define t2
  (make-node 10
             (make-node 4 (make-node 1 empty empty) (make-node 6 empty empty))
             (make-node 7 empty (make-node 9 empty empty))))
```

---

## IN-CLASS (tier 1 — rewrite recursion via map / filter / foldr)

### IC1 — count-positives
Write `count-positives : List-of-Number -> Number` — how many elements are positive — **in one line** using `filter` and `length`.

- `(count-positives (list -1 2 -3 4))` → `2`
- `(count-positives empty)` → `0`

### IC2 — sum-of-squares
Write `sum-of-squares : List-of-Number -> Number` — the sum of the squares of the elements — **in one line** using `map` and `foldr`.

- `(sum-of-squares (list 1 2 3))` → `14` (1 + 4 + 9)
- `(sum-of-squares empty)` → `0`

### IC3 — total-string-length
Write `total-string-length : List-of-String -> Number` — the sum of the lengths of all strings — **in one line** using `map` and `foldr`.

- `(total-string-length (list "a" "bb" "ccc"))` → `6`
- `(total-string-length empty)` → `0`

### IC4 — keep-positives
Write `keep-positives : List-of-Number -> List-of-Number` — the sublist of positive elements — using `filter`. (You wrote this by hand in unit 05; this time it is one expression.)

- `(keep-positives (list -1 2 -3 4))` → `(list 2 4)`
- `(keep-positives empty)` → `empty`

### IC5 — my-filter (reimplement a HOF)
Reimplement `my-filter : (X -> Boolean) List-of-X -> List-of-X` from the structural list template. **Do not use the built-in `filter`** (you may use `map`, `foldr`, `cons`, `cond`, `if`, `empty?`, `first`, `rest`, `empty`). Then use it to redo IC4.

- `(my-filter positive? (list -1 2 3))` → `(list 2 3)`
- `(my-filter even? (list 1 2 3 4))` → `(list 2 4)`

### IC6 — abstract-tree + tree-product
Write `abstract-tree : Y (X Y Y -> Y) BT-of-X -> Y` from the structural tree template: `empty` folds to `base`; a node folds to `(combine v (fold left) (fold right))`. **Do not use recursion anywhere except inside `abstract-tree` itself.** Then use it to define `tree-product : BT-of-Number -> Number` (product of all node values).

- `(tree-product t1)` → `120`
- `(tree-product t2)` → `15120`

---

## HOMEWORK (tier 2 — foldr mastery)

### HW1 — my-length via one foldr
Write `my-length : List-of-X -> Number` using **a single `foldr` call** — no `map` first, no explicit recursion.

- `(my-length (list 5 6 7))` → `3`
- `(my-length empty)` → `0`

Hint: the element's *value* is irrelevant; every element contributes `(+ 1 acc)`.

### HW2 — my-reverse via one foldr
Write `my-reverse : List-of-X -> List-of-X` using **a single `foldr` call** — no explicit recursion.

- `(my-reverse (list 1 2 3))` → `(list 3 2 1)`
- `(my-reverse (list 1 2 3 4 5))` → `(list 5 4 3 2 1)`

The "obvious" combiner `(foldr cons empty lst)` gives back the **original** list. Figure out why (which element does foldr hand you first, and where does `cons` put it?), then find a combiner that actually reverses.

### HW3 — all-even?
Write `all-even? : List-of-Number -> Boolean` — `#true` iff every element is even — using `foldr` with `and` inside the `lambda`. No explicit recursion.

- `(all-even? (list 2 4 6))` → `#true`
- `(all-even? (list 2 3 4))` → `#false`
- `(all-even? empty)` → `#true`

### HW4 — price-lines
Write `price-lines : List-of-Number -> List-of-String` — turns each price `n` into the string `"$n.00"` (so `3` → `"$3.00"`) — using `map` and a `lambda`. Use `number->string` and `string-append`. No explicit recursion.

- `(price-lines (list 3 25))` → `(list "$3.00" "$25.00")`
- `(price-lines empty)` → `empty`

### HW5 — flatten-nested
Write `flatten-nested : List-of-List-of-X -> List-of-X` — concatenates all the inner lists in order — using **a single `foldr` call**. No explicit recursion.

- `(flatten-nested (list (list 1 2) (list 3) empty (list 4 5)))` → `(list 1 2 3 4 5)`
- `(flatten-nested empty)` → `empty`

Hint: the combine operation already exists; `append` is a binary function.

---

## HOMEWORK (tier 3 — abstract over trees)

### HW6 — tree-height via abstract-tree
Using the `abstract-tree` you wrote in IC6, define `tree-height : BT-of-X -> Number` — the height of the tree, where the empty tree has height 0 — **without writing recursion yourself**.

- `(tree-height t1)` → `2`
- `(tree-height t2)` → `3`
- `(tree-height empty)` → `0`

Hint: the height of a node is `1` plus the height of its *taller* subtree — `max` is your friend.

### HW7 — tree-map via abstract-tree
Using `abstract-tree`, define `tree-map : (X -> Y) BT-of-X -> BT-of-Y` — a new tree with `f` applied to every node value — **without writing recursion yourself**. The base is `empty`; the combine case rebuilds a node around the transformed value.

- `(tree-map sqr t1)` → `(make-node 25 (make-node 9 empty empty) (make-node 64 empty empty))`
- `(tree-map sqr t2)` → `(make-node 100 (make-node 16 (make-node 1 empty empty) (make-node 36 empty empty)) (make-node 49 empty (make-node 81 empty empty)))`
- `(tree-sum-v2 (tree-map sqr t2))` → `283` (if you also define `tree-sum-v2` via `abstract-tree`)

### HW8 (challenge) — filter-via-foldr
Reimplement filtering **with `foldr` instead of explicit recursion**: `filter-via-foldr : (X -> Boolean) List-of-X -> List-of-X`. The combiner decides per element — keep it (`cons` it onto the accumulator) or drop it (pass the accumulator through unchanged). This shows that `foldr` is powerful enough to subsume `filter`.

- `(filter-via-foldr positive? (list -1 2 -3 4))` → `(list 2 4)`
- `(filter-via-foldr even? (list 1 2 3 4 5 6))` → `(list 2 4 6)`

---

## Submission checklist

1. Every function has a signature comment and at least two `check-expect`s (including an edge case: `empty` where sensible).
2. Tier-1 and tier-2 solutions contain **no** explicit `cond`-recursion — only `map`/`filter`/`foldr` (except IC5, IC6, HW8 by design).
3. Run your file with `racket <file>.rkt` — every top-level expression prints, and the printed values match the examples above.
4. Compare with `answers.md` (explanations + traces) and `solutions.rkt` (verified code).
