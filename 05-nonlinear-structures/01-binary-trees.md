# 05-01 — Binary Trees

**Unit:** 05 — Non-Linear Structures
**File:** `01-binary-trees.md` + `01-binary-trees.rkt`
**Language level:** Beginning Student (BSL)
**Verify:** `racket 01-binary-trees.rkt` → EXIT:0, prints the proof values at the end.

Every code block in this file is copied verbatim from the verified
`01-binary-trees.rkt`. What you read is exactly what ran.

---

## Learning goals

By the end of this lesson you can:

1. Explain what makes a tree *non-linear*, and write the BT data definition.
2. Derive the two-branch template from that data definition, mechanically.
3. Write functions that consume a BT: summing, counting, searching, mapping.
4. Write functions that produce a *new* tree (structural mapping) and
   functions that collect tree values into a list.
5. Read ASCII tree diagrams and translate them into `make-node` expressions.

---

## 1. Why "non-linear"? What was linear before?

Everything in the lists block was a **line**: one value, then the rest, then
the rest of the rest. One recursive position, one `rest` field, one recursive
call in the template.

A binary tree is the same idea with **two** recursive positions:

| | List | Binary tree |
|---|---|---|
| Data definition | `empty` or `(cons Number List)` | `empty` or `(make-node Number BT BT)` |
| Recursive positions | 1 (`rest`) | 2 (`left`, `right`) |
| Base case | `(empty? lst)` | `(empty? t)` |
| Template calls | 1 recursive call | 2 recursive calls |
| Shape | a line | a branching structure |

That's the *entire* conceptual delta. If you can write `sum` over a list,
you can write `tree-sum` — the recipe is identical, you just do everything
twice per node.

Real things are shaped like trees: folder structures, org charts, family
trees, parse trees of expressions, tournament brackets, taxonomies. Lists
can't represent "and then there are two possibilities" without lying.

---

## 2. The data definition

Here is the whole lesson's foundation, exactly as it appears in the file:

```racket
(define-struct node (val left right))

;; A BT (binary tree of numbers) is one of:
;; - empty
;; - (make-node Number BT BT)
;; interp. empty means "there is no tree here"; a node holds a
;;         value plus a left subtree and a right subtree.
```

Two tiny example trees to keep in your head:

```racket
;;   (make-node 42 empty empty)                  ; a leaf
;;   (make-node 5 (make-node 3 empty empty) empty) ; a stubby tree
```

A **leaf** is a node whose two children are both `empty` — one value, no
branches. A tree with no nodes at all is just `empty`.

Read the definition out loud: *"A BT is either nothing, or a node holding a
number and two BTs."* The phrase "and two BTs" is what makes the definition
**recursive** — a node contains trees, which contain nodes, which contain
trees. There is no "the tree stops here" special marker beyond `empty`.

---

## 3. Sample trees, with diagrams

The three trees below are used for every example in this file. Learn to
read the ASCII sideways: `/\` is the node's two children; a blank means
`empty`.

```racket
;;            5
;;           / \
;;          3   8
(define t1
  (make-node 5
             (make-node 3 empty empty)
             (make-node 8 empty empty)))
```

```racket
;;              10
;;             /  \
;;            4    20
;;           / \   / \
;;          2   6 15  25
(define t2
  (make-node 10
             (make-node 4 (make-node 2 empty empty)
                           (make-node 6 empty empty))
             (make-node 20 (make-node 15 empty empty)
                           (make-node 25 empty empty))))
```

```racket
;;           7
;;          /
;;         3
;;        / \
;;       1   5
(define t3
  (make-node 7
             (make-node 3 (make-node 1 empty empty)
                           (make-node 5 empty empty))
             empty))
```

```racket
;; t3 is deliberately lopsided: every node has a left child but
;; the root has no right child at all.  Recursion does not care.
;; A tree does not have to be balanced or pretty to be a BT.
```

`t3` is the important one: it is ugly, unbalanced, and 100% legal. Trees
are data, not decorations — recursion handles any shape because it never
looks at the whole tree, only at "this node and its two children."

---

## 4. The template: two branches, two calls

The design recipe says: **template mirrors the data definition**. Two data
clauses → two `cond` clauses. Two recursive fields → two recursive calls.
There is nothing else to decide:

```racket
;; (define (bt-fn t)
;;   (cond
;;     [(empty? t) ...]
;;     [else (... (node-val t)
;;                (bt-fn (node-left t))
;;                (bt-fn (node-right t)))]))
```

```racket
;; Two clauses, because the data definition has two clauses.
;; Two recursive calls, because the node has two BT fields.
;; The recursion is STRUCTURAL: every call gets a strict
;; sub-part of the input, so it terminates for free.
```

Structural recursion is the phrase to remember: each recursive call is fed
a *strictly smaller piece of the input* (a child, not the whole tree), so
the recursion physically cannot loop forever — it runs out of tree. No
termination argument needed; the data definition guarantees it.

---

## 5. Worked example 1 — `tree-sum` (the "hello world" of trees)

**Problem.** Add up every value in a tree.

**Design recipe walk-through.**

1. *Data definition*: BT (above). One function, `tree-sum : BT -> Number`.
2. *Purpose*: produces the sum of every value in `t`.
3. *Examples*: empty tree sums to 0; `t1` = 5+3+8 = 16; `t2` = 82; `t3` = 16.
4. *Template*: from the skeleton, but the base case needs a concrete value.
   The sum of no numbers is 0, so `empty` → 0.
5. *Body*: `node-val` plus the sum of the left subtree plus the sum of the
   right subtree.

```racket
;; tree-sum : BT -> Number
;; produces the sum of every value in t
(check-expect (tree-sum empty) 0)
(check-expect (tree-sum t1) 16)
(check-expect (tree-sum t2) 82)
(check-expect (tree-sum t3) 16)

(define (tree-sum t)
  (cond
    [(empty? t) 0]
    [else (+ (node-val t)
             (tree-sum (node-left t))
             (tree-sum (node-right t)))]))
```

**Substitution trace** — watch the two branches fan out and collapse:

```racket
;; Substitution trace for (tree-sum t1), t1 = 5 over (3) and (8):
;;   = (+ 5 (tree-sum (make-node 3 empty empty))
;;          (tree-sum (make-node 8 empty empty)))
;;   = (+ 5 (+ 3 (tree-sum empty) (tree-sum empty))
;;          (+ 8 (tree-sum empty) (tree-sum empty)))
;;   = (+ 5 (+ 3 0 0) (+ 8 0 0))
;;   = (+ 5 3 8)
;;   = 16
```

The recursion "unrolls" the whole tree into one big addition — the shape of
the tree becomes the shape of the expression. That is not a coincidence:
it is exactly why the template works.

**Output** (from `racket 01-binary-trees.rkt`): `16` for `(tree-sum t1)`.

---

## 6. Worked example 2 — `tree-height`

**Problem.** How many levels deep is a tree? An empty tree has 0 levels; a
single node has 1.

The interesting design question: when combining the two child heights, do
we add them or take the maximum? The tree goes as deep as its **taller**
child — the shorter child adds no extra levels. So the combiner is `max`.

```racket
;; tree-height : BT -> Number
;; produces the number of levels in t (empty tree has height 0)
(check-expect (tree-height empty) 0)
(check-expect (tree-height t1) 2)
(check-expect (tree-height t2) 3)
(check-expect (tree-height t3) 3)

(define (tree-height t)
  (cond
    [(empty? t) 0]
    [else (+ 1 (max (tree-height (node-left t))
                    (tree-height (node-right t))))]))
```

```racket
;; The node itself contributes one level; below it, the tree
;; extends as deep as its TALLER child.  Hence max, not +.
;; (Adding the two child heights would double-count shared
;; levels -- a classic trap.)
```

Check your mental model on `t3` (7, then 3, then 1 and 5): three levels
deep, even though the right side of the root is `empty` — height 3, not 2.
The `max` picked the tall left side and ignored the empty right side.

---

## 7. Worked example 3 — counting nodes and leaves

**Problem A.** `tree-count-nodes` — how many nodes are in the tree? This is
`+ 1` for the node itself, then count both children. It is `tree-sum` with
`+ 1` instead of `(node-val t)`.

```racket
;; tree-count-nodes : BT -> Number
;; produces how many nodes t contains (empty has none)
(check-expect (tree-count-nodes empty) 0)
(check-expect (tree-count-nodes t1) 3)
(check-expect (tree-count-nodes t2) 7)
(check-expect (tree-count-nodes t3) 4)

(define (tree-count-nodes t)
  (cond
    [(empty? t) 0]
    [else (+ 1
             (tree-count-nodes (node-left t))
             (tree-count-nodes (node-right t)))]))
```

**Problem B.** `tree-count-leaves` — how many *leaves* (nodes with two empty
children)? This one needs a third `cond` clause, because "leaf" is not a
separate case of the *data* — it is a special kind of node, detected by
looking at the node's children:

```racket
;; tree-count-leaves : BT -> Number
;; produces how many leaves t has; a leaf is a node whose left
;; AND right children are both empty
(check-expect (tree-count-leaves empty) 0)
(check-expect (tree-count-leaves (make-node 42 empty empty)) 1)
(check-expect (tree-count-leaves t1) 2)
(check-expect (tree-count-leaves t2) 4)
(check-expect (tree-count-leaves t3) 2)

(define (tree-count-leaves t)
  (cond
    [(empty? t) 0]
    [(and (empty? (node-left t)) (empty? (node-right t))) 1]
    [else (+ (tree-count-leaves (node-left t))
             (tree-count-leaves (node-right t)))]))
```

```racket
;; NOTE the extra clause!  The template has two clauses, but
;; "leaf" is not a separate case of the DATA -- it is a node
;; with two empty children.  We special-case it by inspecting
;; the node's children.  This is the standard trick for
;; "count the interesting nodes" functions.
```

This "extra clause for interesting nodes" pattern generalizes: any time
you need to *select* nodes by a property (leaves, even values, large
values), you add a clause between the base case and the recursive case.

---

## 8. Worked example 4 — `tree-product`

**Problem.** Multiply every value in the tree.

The design question here is the base case: an empty tree's product is
**1**, not 0 — multiplying by 0 would zero out every tree. Same lesson as
`product` over a list; the base value must be the *identity* for the
combiner.

```racket
;; tree-product : BT -> Number
;; produces the product of every value in t
(check-expect (tree-product empty) 1)
(check-expect (tree-product t1) 120)
(check-expect (tree-product t2) 3600000)
(check-expect (tree-product t3) 105)

(define (tree-product t)
  (cond
    [(empty? t) 1]
    [else (* (node-val t)
             (tree-product (node-left t))
             (tree-product (node-right t)))]))
```

```racket
;; The base case is 1, not 0 -- multiplying by 0 would zero
;; out every tree.  Same lesson as product over a list.
```

---

## 9. Worked example 5 — `tree-contains?`

**Problem.** Does a target value appear anywhere in the tree?

The combiner is `or` — a value can live in exactly three places (this
node, the left subtree, the right subtree), and finding it in any one of
them is enough. BSL's `or` short-circuits: once a branch returns `#true`,
the remaining subtrees are never explored.

```racket
;; tree-contains? : BT Number -> Boolean
;; produces #true if target appears somewhere in t, else #false
(check-expect (tree-contains? t1 5) #true)
(check-expect (tree-contains? t1 8) #true)
(check-expect (tree-contains? t1 9) #false)
(check-expect (tree-contains? t2 15) #true)
(check-expect (tree-contains? empty 1) #false)

(define (tree-contains? t target)
  (cond
    [(empty? t) #false]
    [else (or (= (node-val t) target)
              (tree-contains? (node-left t) target)
              (tree-contains? (node-right t) target))]))
```

**Substitution trace** — the search wanders down the left side of `t3`
looking for 5:

```racket
;; Substitution trace for (tree-contains? t3 5), t3 = 7 over
;; (3 over (1) and (5)) and empty:
;;   = (or (= 7 5)
;;         (tree-contains? (node-left t3) 5)
;;         (tree-contains? (node-right t3) 5))
;;   = (or #false
;;         (or (= 3 5)
;;             (tree-contains? (make-node 1 empty empty) 5)
;;             (tree-contains? (make-node 5 empty empty) 5))
;;         #false)
;;   = (or #false
;;         (or #false #false
;;             (or (= 5 5)
;;                 (tree-contains? empty 5)
;;                 (tree-contains? empty 5)))
;;         #false)
;;   = (or #false (or #false #false #true) #false)
;;   = #true
```

This "check all three places" pattern is exactly what `bst-contains?`
(assignments 13) will *not* do — that's the whole point of binary search
trees, coming up.

---

## 10. Worked example 6 — `tree-map-double`

**Problem.** Produce a *new* tree, same shape as the input, with every
value doubled. Do not mutate the input — build fresh nodes.

The output type is a BT, so the base case is `empty` (not 0, not `#false`
— the base value's type must match the *output* type). Each node rebuilds
itself with `make-node`, recursing into both children:

```racket
;; tree-map-double : BT -> BT
;; produces a new tree, same shape as t, every value doubled
(check-expect (tree-map-double empty) empty)
(check-expect (tree-map-double t1)
              (make-node 10
                         (make-node 6 empty empty)
                         (make-node 16 empty empty)))
(check-expect (tree-map-double t3)
              (make-node 14
                         (make-node 6 (make-node 2 empty empty)
                                       (make-node 10 empty empty))
                         empty))
(check-expect (tree-sum (tree-map-double t2)) 164)

(define (tree-map-double t)
  (cond
    [(empty? t) empty]
    [else (make-node (* 2 (node-val t))
                     (tree-map-double (node-left t))
                     (tree-map-double (node-right t)))]))
```

```racket
;; Output type is a BT, so the base case is empty (not 0, not
;; #false).  Each recursive call rebuilds one child with the
;; same recipe.  Shape is preserved; only the values change.
```

**Substitution trace** — the tree is rebuilt level by level:

```racket
;; Substitution trace for (tree-map-double t1):
;;   = (make-node (* 2 5)
;;                (tree-map-double (make-node 3 empty empty))
;;                (tree-map-double (make-node 8 empty empty)))
;;   = (make-node 10
;;                (make-node (* 2 3)
;;                           (tree-map-double empty)
;;                           (tree-map-double empty))
;;                (make-node (* 2 8)
;;                           (tree-map-double empty)
;;                           (tree-map-double empty)))
;;   = (make-node 10 (make-node 6 empty empty) (make-node 16 empty empty))
```

Notice the input tree `t1` is untouched — `(tree-sum t1)` is still 16
afterwards. This is the functional style: *computing* a new structure
instead of *editing* an old one. It is the same discipline as
`double-all` from the lists block, and it is why `bst-insert` (assignment
12) will be able to "insert" without ever mutating.

---

## 11. Worked example 7 — `tree->list`

**Problem.** Collect all the values into a list. Order matters: we use
**in-order** — everything in the left subtree, then the node's own value,
then everything in the right subtree.

The base case is `empty` again (output is a list). The node's value goes
between the two recursive results, so `append` glues the three pieces:

```racket
;; tree->list : BT -> List-of-numbers
;; produces the values of t in in-order: left, then node, then
;; right
(check-expect (tree->list empty) empty)
(check-expect (tree->list t1) (list 3 5 8))
(check-expect (tree->list t2) (list 2 4 6 10 15 20 25))
(check-expect (tree->list t3) (list 1 3 5 7))

(define (tree->list t)
  (cond
    [(empty? t) empty]
    [else (append (tree->list (node-left t))
                  (cons (node-val t)
                        (tree->list (node-right t))))]))
```

```racket
;; Read the else-clause as: "everything on the left, then my
;; value, then everything on the right."  append glues the
;; three pieces.  On t2 (a proper BST shape) this produces a
;; sorted list -- that is not an accident, and we will use it
;; in the BST assignments.
```

**Substitution trace**:

```racket
;; Substitution trace for (tree->list t1):
;;   = (append (tree->list (make-node 3 empty empty))
;;             (cons 5 (tree->list (make-node 8 empty empty))))
;;   = (append (append empty (cons 3 (tree->list empty)))
;;             (cons 5 (append empty (cons 8 (tree->list empty)))))
;;   = (append (cons 3 empty) (cons 5 (cons 8 empty)))
;;   = (list 3 5 8)
```

A bonus observation you should file away: `t2` happens to be a **binary
search tree** (left child smaller, right child larger, at every node), and
`(tree->list t2)` came out sorted. That link between "sorted output" and
"ordering property in the data" is the seed of the whole BST idea.

---

## 12. The CLI proof

Every function in this file ends with `check-expect`s (for DrRacket) and
the file itself ends with top-level expressions whose printed values are
the evidence. Running it:

```
$ racket 01-binary-trees.rkt
16
82
16
2
3
3
7
2
4
1
3600000
#true
#false
(make-node 10 (make-node 6 '() '()) (make-node 16 '() '()))
(cons 2 (cons 4 (cons 6 (cons 10 (cons 15 (cons 20 (cons 25 '())))))))
(cons 1 (cons 3 (cons 5 (cons 7 '()))))
```

Exit code 0. Reading the lines: sums 16/82/16, heights 2/3/3, 7 nodes,
2/4/1 leaves, product 3,600,000, contains? `#true`/`#false`, doubled `t1`,
and the in-order lists.

**Two display gotchas worth knowing now:**

- BSL prints `empty` as `'()`. So `(make-node 10 (make-node 6 '() '()) ...)`
  *is* the tree we expected — the `'()` are empty children.
- The CLI prints lists as `cons` chains (`(cons 2 (cons 4 ...))`), while
  DrRacket's interactions window shows them as `(list 2 4 6 ...)`. Same
  value, two printers. Don't let either surprise you on a test.

---

## 13. Gotchas (learn these before they bite)

1. **Forgetting the `empty` base case.** The template's first clause is
   not optional decoration — without it, recursion hits `empty`, calls
   `node-val` on nothing, and errors. BSL's error will name the function,
   which is a helpful debugging signal, not a punishment.
2. **`max` needs at least one argument** (see assignment 5, `tree-max`).
   The naive template breaks on the leaf case; you must check children
   for emptiness before recursing into them.
3. **Base case type must match the output type.** Counting functions base
   out at `0`; tree-producing functions base out at `empty`; predicates
   base out at `#true` or `#false`. Mixing these is the most common
   beginner bug.
4. **`tree-height` uses `max`, not `+`.** Adding child heights
   double-counts shared levels. (Fun fact: the *number of nodes* in a
   complete tree is exponential in height — heights are logs, not sums.)
5. **Wrong field in the recursive call** — e.g. `(tree-sum t)` instead of
   `(tree-sum (node-left t))`. That is an infinite loop; DrRacket will
   eventually tell you the stack ran out.
6. **The leaf case is a *special node*, not a separate data case.** If
   your `cond` has a clause for leaves, it must come *after* the `empty?`
   clause — a leaf is a `make-node`, so `(empty? ...)` is `#false` for it.

---

## 14. Why this matters

Binary trees are the first *data structure* — a shape whose meaning is
carried by its arrangement, not just its contents. Everything after this
block builds on it: `forest-sum` (02) makes trees compose; binary search
trees turn "search everywhere" into "search half" (assignments 12–13);
and in the abstraction block, the *same* template you just learned will
be packaged once into a function you can reuse for every tree function
you'll ever write. Get the template-to-function derivation fluent now,
while the trees are small enough to draw.

---

## 15. Fun hook

Why "binary"? Because every node has exactly two children — no more, no
less. Computer science would like to apologize for the naming: a "binary
tree" where every node has only one child is still a binary tree (see
`t3`). It's the *capacity*, not the occupancy, that makes it binary.
Think of a tournament bracket: one winner per match, but a single player
can't hold both semifinal spots — every match has a left side and a right
side. Same shape as a `node`: `(make-node winner (match left) (match right))`.

And the next lesson answers the question you should be asking right now:
*what happens when a tree contains a list of trees, or a list contains a
mix of files and folders?* That's mutual recursion — and it's where this
template trick pays off twice over.
