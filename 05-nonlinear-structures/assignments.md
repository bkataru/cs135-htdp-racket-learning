# 05 — Assignments: Non-Linear Structures

**Unit:** 05 — Non-Linear Structures
**Companion files:** `01-binary-trees.md`, `02-mutual-recursion.md`
**Language level:** Beginning Student (BSL)
**Verification:** every solution must run clean with `racket solutions.rkt`
(no errors, EXIT:0). Write `check-expect`s *before* implementing, as the
recipe demands; then add top-level expressions that print your key results.

**Ground rules.** Write each function with the full design recipe: data
definition (if new), signature, purpose, examples, template, body. Trees
below are given as ASCII diagrams — translate them into `make-node`
expressions yourself. The BT data definition from 01:

```
;; A BT is one of:
;; - empty
;; - (make-node Number BT BT)
```

---

## In-class (Tier 1 — tree basics)

### Problem 1 — Build the tree, predict, then verify

Translate this diagram into a BSL value named `t4`:

```
;;            50
;;           /  \
;;          25   75
;;         /  \    \
;;        10  30   90
```

Then, *before running anything*, predict these three results by hand:

- `(tree-sum t4)`           ; expected 280
- `(tree-count-leaves t4)`  ; expected 3
- `(tree-height t4)`        ; expected 3

Finally type the value into DrRacket (or your `trees.rkt` file) and check
your predictions against the functions from `01-binary-trees.rkt`.

### Problem 2 — `tree-count-nodes`

**`tree-count-nodes : BT -> Number`** — produces how many nodes the tree
contains.

- `(tree-count-nodes empty)` → 0
- `(tree-count-nodes t4)` → 6

Which function from 01 is this *almost identical* to? Say out loud what
you changed and why.

### Problem 3 — `tree-sum-of-evens`

**`tree-sum-of-evens : BT -> Number`** — produces the sum of only the even
values; odd values contribute nothing.

- `(tree-sum-of-evens empty)` → 0
- `(tree-sum-of-evens t1)` → 8       ; t1 is 5 over (3) and (8)
- `(tree-sum-of-evens t4)` → 180     ; 50 + 10 + 30 + 90

Hints: the `if` in the else-clause decides whether this node's value
counts. Your recursive calls do not change.

### Problem 4 — `tree-product`

**`tree-product : BT -> Number`** — produces the product of every value.

- `(tree-product empty)` → 1
- `(tree-product (make-node 5 empty empty))` → 5
- `(tree-product t4)` → 2531250000

Why is the base case 1 and not 0? Explain in one sentence.

---

## Homework (Tier 2 — height, leaves, max, mirror)

### Problem 5 — `tree-max` (the `max` gotcha)

**`tree-max : BT -> Number`** — produces the largest value in the tree.

**Precondition:** the input is not `empty` (an empty tree has no largest
value — decide what your function should do if it is violated, and
document it).

- `(tree-max (make-node 42 empty empty))` → 42
- `(tree-max t4)` → 90

The naive template *breaks* here. Why? Because `max` requires at least
one argument — and on a leaf, your recursive calls would hand `max` an
empty subtree to recurse into, which has no value to contribute. Figure
out how to check each child *before* recursing into it. There is no
single "right" answer to the empty-tree question; there are several
defensible ones — pick one, document it, and make your examples agree
with it.

### Problem 6 — `tree-depth-of-value`

**`tree-depth-of-value : BT Number -> Number`** — produces how many levels
below the root the target value sits, where the root is depth 0; produce
`-1` if the value is not in the tree at all.

- `(tree-depth-of-value t4 50)` → 0
- `(tree-depth-of-value t4 30)` → 2
- `(tree-depth-of-value t4 99)` → -1
- `(tree-depth-of-value empty 5)` → -1

Hints: you cannot just `+ 1` a single recursive result, because a subtree
answer of `-1` ("not there") must not become 0 ("at depth 0"). Options:
carry the current depth down as an extra parameter, or combine the two
subtree answers with a careful `max`. Choose one, trace it on `t4` by
hand.

### Problem 7 — `mirror-tree`

**`mirror-tree : BT -> BT`** — produces a new tree, same values, with
left and right children swapped at *every* node.

- `(mirror-tree empty)` → `empty`
- `(tree->list (mirror-tree t4))` → `(list 90 75 50 30 25 10)`

Verify your answer with `tree->list`: the mirrored in-order list should
be the reverse of the original in-order list. (This is a free check that
costs you nothing — use it.)

### Problem 8 — `tree-all-even?`

**`tree-all-even? : BT -> Boolean`** — produces `#true` exactly when every
value in the tree is even.

- `(tree-all-even? empty)` → `#true`
- `(tree-all-even? t1)` → `#false`
- `(tree-all-even? (make-node 2 (make-node 4 empty empty) empty))` → `#true`

(The empty case is `#true` — "all values are even" is vacuously true
with zero values. Be ready to defend that choice.)

---

## Homework (Tier 3 — mutual recursion)

### Problem 9 — `forest-sum` and `forest-count-nodes`

**`A Forest is a List-of-BT.`** Translate this forest into a value named
`forest2`:

```
;;      2           9           4
;;     / \         / \         / \
;;    1   3       8  (empty) (empty) 5
```

Then write **two functions** (this is the point — one per data
definition):

- **`forest-sum : Forest -> Number`** — sum of every value in every tree.
  - `(forest-sum empty)` → 0
  - `(forest-sum forest2)` → 32
- **`forest-count-nodes : Forest -> Number`** — total number of nodes
  across all trees (you will need a `tree-count-nodes` helper).
  - `(forest-count-nodes empty)` → 0
  - `(forest-count-nodes forest2)` → 7

### Problem 10 — file-system size and count

Model this directory with `make-file`/`make-folder` structs (fields:
`file : name, size` and `folder : name, contents`), and name it `fs2`:

```
;;          "home"
;;        /    |     \
;;   "notes.txt" "docs" "todo.txt"
;;             /    \
;;        "report.pdf" "pics"
;;                     |
;;                  "holiday.jpg"
```

Sizes: `notes.txt` 100, `report.pdf` 2048, `holiday.jpg` 512,
`todo.txt` 42.

Write **two pairs** of mutually recursive functions:

- **`fsitem-size : FSItem -> Number`** — total bytes used by every file
  inside, at any depth. `(fsitem-size fs2)` → 2702
- **`fsitem-count : FSItem -> Number`** — how many items live inside,
  counting the item itself. `(fsitem-count fs2)` → 7

Each needs its list-side partner (`folder-size`, `folder-count`). Trace
`(fsitem-size fs2)` by hand once — the ping-pong between the two
functions is the whole lesson.

### Problem 11 — the org chart

Model this company with `make-worker`/`make-manager` structs (fields:
`worker : name, salary` and `manager : name, reports`), named `org2`:

```
;;              "VP"
;;            /      \
;;      "EngLead"   "OpsLead"
;;      /   |   \        |
;;   "Ann" "Bo" "Cy"   "Dan"
```

Salaries: Ann 50000, Bo 55000, Cy 60000, Dan 52000.

Write:

- **`count-employees : Employee -> Number`** — everyone under the boss,
  including the boss. `(count-employees org2)` → 7
- **`count-workers : Employee -> Number`** — only the workers.
  `(count-workers org2)` → 5
- Bonus: **`total-salary : Employee -> Number`** — sum of worker
  salaries. `(total-salary org2)` → 217000

Each needs its `List-of-Employee` partner. Check: does the manager case
of `count-workers` add 1? Why (not)? Write the answer as a comment.

---

## Homework (Tier 4 — binary search trees)

### Problem 12 — `bst-insert`

A **BST** is a BT with an ordering property: at every node, all values
in the left subtree are *smaller* than the node's value and all values
in the right subtree are *larger*. Translate this BST into a value named
`bst`:

```
;;            8
;;           / \
;;          3   10
;;         / \    \
;;        1   6    14
;;           / \
;;          4   7
```

**`bst-insert : BST Number -> BST`** — produces a *new* tree equal to the
input with `n` inserted in the correct spot. Do not mutate the input.

- `(bst-insert empty 5)` → `(make-node 5 empty empty)`
- `(tree->list (bst-insert bst 5))` → `(list 1 3 4 5 6 7 8 10 14)`
- `(tree-sum (bst-insert bst 5))` → `(tree-sum bst) + 5`

Design question: at each node you make exactly one decision — go left or
go right — based on comparing `n` with the node's value. One recursive
call, not two. Which direction do you recurse when `n` is smaller? Which
when larger? And where does `n` end up when you hit `empty`?

### Problem 13 — `bst-contains?`

**`bst-contains? : BST Number -> Boolean`** — produces `#true` if the
target is in the tree. The twist: **recurse into exactly one subtree per
call.**

- `(bst-contains? empty 5)` → `#false`
- `(bst-contains? bst 7)` → `#true`
- `(bst-contains? bst 14)` → `#true`
- `(bst-contains? bst 5)` → `#false`   ; 5 is NOT in the original bst

Then answer in a comment: why is `bst-contains?` only correct if the
input really is a BST? What could go wrong if the property were
violated at some node? Compare the number of recursive calls this makes
with the number `tree-contains?` would make on the same tree — count
them for `(bst-contains? bst 14)`.

### Problem 14 — Challenge: `tree-balanced?`

**`tree-balanced? : BT -> Boolean`** — produces `#true` if at *every* node
the two subtrees differ in height by at most 1 (the AVL balance
condition).

- `(tree-balanced? empty)` → `#true`
- `(tree-balanced? t1)` → `#true`
- `(tree-balanced? bst)` → `#true`
- `(tree-balanced? t3)` → `#false`    ; root: left height 2, right 0
- `(tree-balanced? (make-node 5 (make-node 4 (make-node 3 empty empty) empty) empty))` → `#false`

You may reuse `tree-height`. Think about what `and` must combine: the
balance condition at *this* node, and the balance of *both* children.
Trace `(tree-balanced? t3)` by hand. For extra credit: what is the
height of the smallest unbalanced tree you can build, and why?
