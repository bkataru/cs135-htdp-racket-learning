# 05 — Answers: Non-Linear Structures

**Unit:** 05 — Non-Linear Structures
**How to use this file:** attempt every problem in `assignments.md` first,
with the design recipe. The complete solutions are below, every code
block copied verbatim from the verified `solutions.rkt` (run
`racket solutions.rkt` → EXIT:0, 28 printed proof values). Read the
prose *and* the traces — the traces are where the understanding lives.

**Setup you need for every problem** (also in `solutions.rkt`):

```racket
(define-struct node (val left right))
(define-struct file (name size))
(define-struct folder (name contents))
(define-struct worker (name salary))
(define-struct manager (name reports))
```

```racket
;; A BT is one of:
;; - empty
;; - (make-node Number BT BT)

(define (tree-sum t)
  (cond
    [(empty? t) 0]
    [else (+ (node-val t)
             (tree-sum (node-left t))
             (tree-sum (node-right t)))]))
```

```racket
(define (tree-count-nodes t)
  (cond
    [(empty? t) 0]
    [else (+ 1
             (tree-count-nodes (node-left t))
             (tree-count-nodes (node-right t)))]))
```

```racket
(define (tree-count-leaves t)
  (cond
    [(empty? t) 0]
    [(and (empty? (node-left t)) (empty? (node-right t))) 1]
    [else (+ (tree-count-leaves (node-left t))
             (tree-count-leaves (node-right t)))]))
```

```racket
(define (tree-height t)
  (cond
    [(empty? t) 0]
    [else (+ 1 (max (tree-height (node-left t))
                    (tree-height (node-right t))))]))
```

```racket
(define (tree->list t)
  (cond
    [(empty? t) empty]
    [else (append (tree->list (node-left t))
                  (cons (node-val t)
                        (tree->list (node-right t))))]))
```

And the two sample trees reused below (same values as 01):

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

---

## Problem 1 — Build `t4`, predict, verify

Read the diagram top-down: 50 is the root; its left child is 25 (with
children 10 and 30); its right child is 75 (with an empty left child and
a right child 90).

```racket
;;            50
;;           /  \
;;          25   75
;;         /  \    \
;;        10  30   90
(define t4
  (make-node 50
             (make-node 25 (make-node 10 empty empty)
                           (make-node 30 empty empty))
             (make-node 75 empty
                        (make-node 90 empty empty))))
```

```racket
(check-expect (tree-sum t4) 280)
(check-expect (tree-count-nodes t4) 6)
(check-expect (tree-count-leaves t4) 3)
(check-expect (tree-height t4) 3)
```

Why 280? 50+25+10+30+75+90 = 280. Why 3 leaves? 10, 30, 90 have no
children; 25 and 75 do. Why height 3? The longest root-to-leaf path is
50 → 25 → (10 or 30), three nodes. Your hand predictions should have
matched exactly — if they didn't, the bug is in your diagram-reading,
not in the functions.

## Problem 2 — `tree-count-nodes`

`tree-count-nodes` was already defined in the setup above. The tell: it
is `tree-sum` with `+ 1` in place of `(node-val t)` — counting nodes is
"adding 1 per node," summing values is "adding the value per node."

```racket
(check-expect (tree-count-nodes empty) 0)
(check-expect (tree-count-nodes (make-node 1 empty empty)) 1)
```

## Problem 3 — `tree-sum-of-evens`

The `if` decides whether *this* node's value joins the sum; the two
recursive calls are exactly the template's:

```racket
;; tree-sum-of-evens : BT -> Number
;; produces the sum of the EVEN values in t; odd values contribute 0
(check-expect (tree-sum-of-evens empty) 0)
(check-expect (tree-sum-of-evens t1) 8)
(check-expect (tree-sum-of-evens t4) 180)

(define (tree-sum-of-evens t)
  (cond
    [(empty? t) 0]
    [else (+ (if (even? (node-val t)) (node-val t) 0)
             (tree-sum-of-evens (node-left t))
             (tree-sum-of-evens (node-right t)))]))
```

On `t4`: 50 + 10 + 30 + 90 = 180 — the odd values (25, 75) contribute
their `if`-selected 0.

## Problem 4 — `tree-product`

```racket
;; tree-product : BT -> Number
;; produces the product of every value in t
(check-expect (tree-product empty) 1)
(check-expect (tree-product (make-node 5 empty empty)) 5)
(check-expect (tree-product t4) 2531250000)

(define (tree-product t)
  (cond
    [(empty? t) 1]
    [else (* (node-val t)
             (tree-product (node-left t))
             (tree-product (node-right t)))]))
```

The base case is 1, not 0, because 1 is the *identity* for
multiplication: `(* x 1) = x`, so an empty subtree must not wipe out the
product. A 0 base would make every tree's product 0.

## Problem 5 — `tree-max`

The naive template breaks because `max` needs at least one argument: on
a leaf, `(tree-max empty)` has no value to offer. The fix is to check
each child for emptiness before recursing — four cases: leaf (both
children empty), only right child, only left child, both children:

```racket
;; tree-max : BT -> Number
;; produces the largest value in t
;; ASSUME: t is not empty (an empty tree has no maximum)
;; GOTCHA: max needs at least one argument, so the naive
;; template -- which would call (tree-max empty) -- crashes.
;; Fix: check each child for emptiness before recursing.
(check-expect (tree-max (make-node 42 empty empty)) 42)
(check-expect (tree-max t1) 8)
(check-expect (tree-max t4) 90)
(check-expect (tree-max bst) 14)

(define (tree-max t)
  (cond
    [(empty? t) (error "tree-max: expected a non-empty tree")]
    [(and (empty? (node-left t)) (empty? (node-right t)))
     (node-val t)]
    [(empty? (node-left t))
     (max (node-val t) (tree-max (node-right t)))]
    [(empty? (node-right t))
     (max (node-val t) (tree-max (node-left t)))]
    [else
     (max (node-val t)
          (tree-max (node-left t))
          (tree-max (node-right t)))]))
```

We documented the precondition and chose to `error` when it is violated
— a clear message beats a confusing one. Trace on `t4`:

```racket
;; Trace for (tree-max t4): the 90 lives deep in the right side.
;;   = (max 50 (tree-max (node-left t4)) (tree-max (node-right t4)))
;;   = (max 50 (max 25 (tree-max 10) (tree-max 30))
;;            (max 75 (tree-max (make-node 90 empty empty))))
;;   = (max 50 (max 25 10 30) (max 75 90))
;;   = (max 50 30 90)
;;   = 90
```

## Problem 6 — `tree-depth-of-value`

The clean approach carries the current depth down as an extra argument.
`tree-depth-of-value` is a thin wrapper; `tree-depth-acc` does the work.
The `max` is the clever bit: `-1` ("not found") can never beat a real
depth (which is always ≥ 0), and if *both* subtrees miss, `max(-1, -1)`
stays `-1`:

```racket
;; tree-depth-of-value : BT Number -> Number
;; produces how many levels below the root target lives
;; (root is depth 0); -1 if target is not in t
;; Strategy: carry the current depth down as a second argument,
;; and use max so a "not found" (-1) never beats a real depth.
(check-expect (tree-depth-of-value empty 5) -1)
(check-expect (tree-depth-of-value bst 8) 0)
(check-expect (tree-depth-of-value bst 6) 2)
(check-expect (tree-depth-of-value bst 1) 3)
(check-expect (tree-depth-of-value bst 5) -1)

(define (tree-depth-of-value t target)
  (tree-depth-acc t target 0))

;; tree-depth-acc : BT Number Number -> Number
;; produces the depth of target measured from the current depth
(define (tree-depth-acc t target depth)
  (cond
    [(empty? t) -1]
    [(= (node-val t) target) depth]
    [else (max (tree-depth-acc (node-left t) target (+ depth 1))
               (tree-depth-acc (node-right t) target (+ depth 1)))]))
```

Trace: the value 6 sits two levels below the root of `bst` (8 → 3 → 6):

```racket
;; Trace for (tree-depth-of-value bst 6): 8 -> 3 -> 6, so depth 2.
;;   = (tree-depth-acc bst 6 0)
;;   = (max (tree-depth-acc (node-left bst) 6 1)
;;          (tree-depth-acc (node-right bst) 6 1))
;;   = (max (tree-depth-acc (make-node 3 ...) 6 1) (max -1 -1))
;;   = (max (max (tree-depth-acc (make-node 1 ...) 6 2)
;;               (tree-depth-acc (make-node 6 ...) 6 2))
;;          -1)
;;   = (max (max -1 2) -1)
;;   = 2
;; The -1 "not found" answers lose to the real depth 2 via max.
```

## Problem 7 — `mirror-tree`

Swap the children at every node — which is one recursive call each way:
the mirrored left child is `(mirror-tree (node-right t))`, and vice
versa:

```racket
;; mirror-tree : BT -> BT
;; produces a new tree with left and right swapped at every node
(check-expect (mirror-tree empty) empty)
(check-expect (tree->list (mirror-tree t1)) (list 8 5 3))
(check-expect (tree->list (mirror-tree t3)) (list 7 5 3 1))

(define (mirror-tree t)
  (cond
    [(empty? t) empty]
    [else (make-node (node-val t)
                     (mirror-tree (node-right t))
                     (mirror-tree (node-left t)))]))
```

The free check from the assignment: in-order of the mirror is the
reverse of in-order of the original. `(tree->list t1)` is `(3 5 8)`;
`(tree->list (mirror-tree t1))` is `(8 5 3)`. If your output isn't the
reverse, you swapped something other than the children.

## Problem 8 — `tree-all-even?`

`and` combines three facts: this node is even, the left subtree is all
even, the right subtree is all even. The empty tree is `#true` —
vacuously, there is no odd value to contradict the claim:

```racket
;; tree-all-even? : BT -> Boolean
;; produces #true if every value in t is even
(check-expect (tree-all-even? empty) #true)
(check-expect (tree-all-even? t1) #false)
(check-expect (tree-all-even? (make-node 2 (make-node 4 empty empty) empty)) #true)

(define (tree-all-even? t)
  (cond
    [(empty? t) #true]
    [else (and (even? (node-val t))
               (tree-all-even? (node-left t))
               (tree-all-even? (node-right t)))]))
```

## Problem 9 — `forest-sum` and `forest-count-nodes`

`forest2` first (read each tree off the diagram independently):

```racket
;; A Forest is a List-of-BT.

;;      2           9           4
;;     / \         / \         / \
;;    1   3       8  (empty) (empty) 5
(define forest2
  (list (make-node 2 (make-node 1 empty empty)
                     (make-node 3 empty empty))
        (make-node 9 (make-node 8 empty empty) empty)
        (make-node 4 empty (make-node 5 empty empty))))
```

One function per data definition: `forest-sum` handles the *list*
structure and delegates each element to `tree-sum` (defined in setup):

```racket
;; forest-sum : Forest -> Number
;; produces the sum of every value in every tree
(check-expect (forest-sum empty) 0)
(check-expect (forest-sum forest2) 32)

(define (forest-sum forest)
  (cond
    [(empty? forest) 0]
    [else (+ (tree-sum (first forest))
             (forest-sum (rest forest)))]))
```

```racket
;; forest-count-nodes : Forest -> Number
;; produces the total number of nodes in all the trees
(check-expect (forest-count-nodes empty) 0)
(check-expect (forest-count-nodes forest2) 7)

(define (forest-count-nodes forest)
  (cond
    [(empty? forest) 0]
    [else (+ (tree-count-nodes (first forest))
             (forest-count-nodes (rest forest)))]))
```

Checks: sum = 2+1+3 + 9+8 + 4+5 = 32. Nodes = 3 + 2 + 2 = 7. The
template pair is the same for both — only the tree helper and the
combiner change.

## Problem 10 — file-system size and count

Translate the diagram (folders hold a `List-of-FSItem`):

```racket
;; A FSItem is one of:
;; - (make-file String Number)
;; - (make-folder String List-of-FSItem)

;;          "home"
;;        /    |     \
;;   "notes.txt" "docs" "todo.txt"
;;             /    \
;;        "report.pdf" "pics"
;;                     |
;;                  "holiday.jpg"
(define fs2
  (make-folder "home"
    (list (make-file "notes.txt" 100)
          (make-folder "docs"
            (list (make-file "report.pdf" 2048)
                  (make-folder "pics"
                    (list (make-file "holiday.jpg" 512)))))
          (make-file "todo.txt" 42))))
```

**Size pair** — a file contributes its size; a folder contributes the
total of its contents:

```racket
;; fsitem-size : FSItem -> Number
;; produces the total bytes used by item, files only
(check-expect (fsitem-size (make-file "x" 7)) 7)
(check-expect (fsitem-size fs2) 2702)

(define (fsitem-size item)
  (cond
    [(file? item) (file-size item)]
    [(folder? item) (folder-size (folder-contents item))]))
```

```racket
;; folder-size : List-of-FSItem -> Number
(define (folder-size lst)
  (cond
    [(empty? lst) 0]
    [else (+ (fsitem-size (first lst))
             (folder-size (rest lst)))]))
```

100 + 2048 + 512 + 42 = 2702. Folders have no size of their own; only
files do. (That is a modelling decision — a "folder size" that included
the folder itself would add a `+ 1` in `folder-size`.)

**Count pair** — here the folder *does* count itself, so its clause is
`+ 1` plus the count of contents:

```racket
;; fsitem-count : FSItem -> Number
;; produces how many items live inside item, counting item itself
(check-expect (fsitem-count (make-file "x" 7)) 1)
(check-expect (fsitem-count fs2) 7)

(define (fsitem-count item)
  (cond
    [(file? item) 1]
    [(folder? item) (+ 1 (folder-count (folder-contents item)))]))
```

```racket
;; folder-count : List-of-FSItem -> Number
(define (folder-count lst)
  (cond
    [(empty? lst) 0]
    [else (+ (fsitem-count (first lst))
             (folder-count (rest lst)))]))
```

`fs2` contains: home, notes.txt, docs, report.pdf, pics, holiday.jpg,
todo.txt — 7 items. If you hand-traced `(fsitem-size fs2)` (the ping-pong
home → docs → pics → back out), you saw the two functions alternate
exactly the way the two data definitions alternate.

## Problem 11 — the org chart

```racket
;; An Employee is one of:
;; - (make-worker String Number)
;; - (make-manager String List-of-Employee)

;;              "VP"
;;            /      \
;;      "EngLead"   "OpsLead"
;;      /   |   \        |
;;   "Ann" "Bo" "Cy"   "Dan"
(define org2
  (make-manager "VP"
    (list (make-manager "EngLead"
            (list (make-worker "Ann" 50000)
                  (make-worker "Bo" 55000)
                  (make-worker "Cy" 60000)))
          (make-manager "OpsLead"
            (list (make-worker "Dan" 52000))))))
```

**`count-employees`** — a worker is 1; a manager is 1 (themselves) plus
their reports' count:

```racket
;; count-employees : Employee -> Number
;; produces the number of people under emp, including emp themself
(check-expect (count-employees (make-worker "solo" 1)) 1)
(check-expect (count-employees org2) 7)

(define (count-employees emp)
  (cond
    [(worker? emp) 1]
    [(manager? emp) (+ 1 (count-employees-in-list (manager-reports emp)))]))
```

```racket
;; count-employees-in-list : List-of-Employee -> Number
(define (count-employees-in-list lst)
  (cond
    [(empty? lst) 0]
    [else (+ (count-employees (first lst))
             (count-employees-in-list (rest lst)))]))
```

VP + EngLead + Ann + Bo + Cy + OpsLead + Dan = 7.

**`count-workers`** — the manager clause adds **no** `+ 1`: managers are
people, but they are not workers. That is the whole difference from
`count-employees`:

```racket
;; count-workers : Employee -> Number
;; produces how many WORKERS are under emp (managers do not count)
(check-expect (count-workers (make-worker "solo" 1)) 1)
(check-expect (count-workers org2) 5)

(define (count-workers emp)
  (cond
    [(worker? emp) 1]
    [(manager? emp) (count-workers-in-list (manager-reports emp))]))
```

```racket
;; count-workers-in-list : List-of-Employee -> Number
(define (count-workers-in-list lst)
  (cond
    [(empty? lst) 0]
    [else (+ (count-workers (first lst))
             (count-workers-in-list (rest lst)))]))
```

**Bonus `total-salary`** — workers produce their salary; managers
produce the total of their reports (managers carry no salary field in
this data definition):

```racket
;; total-salary : Employee -> Number
;; produces the sum of worker salaries under emp
(check-expect (total-salary (make-worker "solo" 1)) 1)
(check-expect (total-salary org2) 217000)

(define (total-salary emp)
  (cond
    [(worker? emp) (worker-salary emp)]
    [(manager? emp) (total-salary-in-list (manager-reports emp))]))
```

```racket
;; total-salary-in-list : List-of-Employee -> Number
(define (total-salary-in-list lst)
  (cond
    [(empty? lst) 0]
    [else (+ (total-salary (first lst))
             (total-salary-in-list (rest lst)))]))
```

50000 + 55000 + 60000 + 52000 = 217000. Three questions, three function
pairs, one skeleton.

## Problem 12 — `bst-insert`

The BST ordering property means every node has exactly one "correct
child" for the new value — the left one if the new value is smaller, the
right one otherwise. So `bst-insert` recurses once per node, rebuilding
each visited node on the way back out:

```racket
;; A BST is a BT with an extra property: at every node, all
;; values in the LEFT subtree are smaller than the node's value
;; and all values in the RIGHT subtree are larger.

;;            8
;;           / \
;;          3   10
;;         / \    \
;;        1   6    14
;;           / \
;;          4   7
(define bst
  (make-node 8
             (make-node 3 (make-node 1 empty empty)
                           (make-node 6 (make-node 4 empty empty)
                                         (make-node 7 empty empty)))
             (make-node 10 empty
                        (make-node 14 empty empty))))
```

```racket
;; bst-insert : BST Number -> BST
;; produces a new BST that is bst with n added in the correct
;; place; does NOT mutate the input (builds a new tree)
(check-expect (bst-insert empty 5) (make-node 5 empty empty))
(check-expect (tree->list (bst-insert bst 5))
              (list 1 3 4 5 6 7 8 10 14))
(check-expect (tree-sum (bst-insert bst 5)) (+ (tree-sum bst) 5))

(define (bst-insert t n)
  (cond
    [(empty? t) (make-node n empty empty)]
    [(< n (node-val t))
     (make-node (node-val t)
                (bst-insert (node-left t) n)
                (node-right t))]
    [else
     (make-node (node-val t)
                (node-left t)
                (bst-insert (node-right t) n))]))
```

Inserting 5 into `bst` — the descent and the rebuilds:

```racket
;; Trace for (bst-insert bst 5): a single descent, then rebuilds.
;;   5 < 8  -> rebuild root 8 with (bst-insert (node-left bst) 5)
;;   5 > 3  -> rebuild node 3 with (bst-insert (right child of 3) 5)
;;   5 < 6  -> rebuild node 6 with (bst-insert (left child of 6) 5)
;;   5 > 4  -> rebuild node 4 with (bst-insert empty 5)
;;   base case: (bst-insert empty 5) = (make-node 5 empty empty)
;;   node 4 becomes (make-node 4 empty (make-node 5 empty empty)),
;;   node 6 becomes (make-node 6 <that> (make-node 7 empty empty)),
;;   node 3 becomes (make-node 3 (make-node 1 empty empty) <that node 6>),
;;   and the new root is:
;;   (make-node 8
;;     (make-node 3 (make-node 1 empty empty)
;;                   (make-node 6 (make-node 4 empty
;;                                             (make-node 5 empty empty))
;;                                 (make-node 7 empty empty)))
;;     (make-node 10 empty (make-node 14 empty empty)))
;; In-order listing: (list 1 3 4 5 6 7 8 10 14) -- still sorted.
```

Two things worth noticing. First, the input `bst` is *untouched* — we
built a new tree along the path; every other subtree is shared by
reference (the `(node-right t)` passed straight through in the
left-branch rebuild). Second, the in-order listing stays sorted, which
is your free correctness check for every BST operation.

## Problem 13 — `bst-contains?`

Exactly one subtree per call, decided by comparison:

```racket
;; bst-contains? : BST Number -> Boolean
;; produces #true if target is in t; recurses into ONE subtree
;; per call, using the ordering property of the BST
(check-expect (bst-contains? empty 5) #false)
(check-expect (bst-contains? bst 7) #true)
(check-expect (bst-contains? bst 14) #true)
(check-expect (bst-contains? bst 5) #false)

(define (bst-contains? t target)
  (cond
    [(empty? t) #false]
    [(= target (node-val t)) #true]
    [(< target (node-val t)) (bst-contains? (node-left t) target)]
    [else (bst-contains? (node-right t) target)]))
```

Why correct only on a real BST? Because the comparison assumes that
"everything relevant is on one side": if `target < (node-val t)`, the
answer can only be in the left subtree — but that is only true if every
value in the right subtree is *larger* than the node, which is exactly
the BST property. Violate the property (say, a 3 hiding in the right
subtree of a 2) and `bst-contains?` will look in the wrong place and
answer `#false` for a value that is really there. `tree-contains?` never
makes that assumption — it pays for it by checking both subtrees.

Count the calls for `(bst-contains? bst 14)`: 8 (no), 10 (no), 14 (yes)
— **3 calls**. `tree-contains?` on the same tree would visit nodes 8, 3,
1, 6, 4, 7, 10, 14 — **8 calls**, and it checks both sides at every
step. On a tree of 1 million nodes, that's ~20 calls vs ~1,000,000.
That factor is the entire point of sorted data.

## Problem 14 — Challenge: `tree-balanced?`

Reuse `tree-height` (setup); `and` must hold at *this* node and at both
children:

```racket
;; tree-balanced? : BT -> Boolean
;; produces #true if at every node the two subtrees differ in
;; height by at most 1 (an AVL-style balance check)
(check-expect (tree-balanced? empty) #true)
(check-expect (tree-balanced? t1) #true)
(check-expect (tree-balanced? bst) #true)
(check-expect (tree-balanced? t3) #false)
(check-expect (tree-balanced?
               (make-node 5 (make-node 4 (make-node 3 empty empty) empty) empty))
              #false)

(define (tree-balanced? t)
  (cond
    [(empty? t) #true]
    [else (and (<= (abs (- (tree-height (node-left t))
                           (tree-height (node-right t))))
                   1)
               (tree-balanced? (node-left t))
               (tree-balanced? (node-right t)))]))
```

Trace on `t3` (7 with a 3-level left side and no right side):

```racket
;; Trace for (tree-balanced? t3): root 7 has left height 2, right 0.
;;   = (and (<= (abs (- 2 0)) 1) (tree-balanced? left) (tree-balanced? right))
;;   = (and (<= 2 1) ...)         ; #false -- the and short-circuits
;;   = #false
;; The whole tree is unbalanced because the ROOT is unbalanced, even
;; though both subtrees are fine on their own.
```

Extra credit: the smallest unbalanced tree has 4 nodes — a chain like
`(make-node 5 (make-node 4 (make-node 3 empty empty) empty) empty)` has
left height 2 and right height 0 at the root, and 3 nodes can only ever
be balanced (a 2-node chain has heights 1 and 0 at the root — difference
1; a 3-node full tree is trivially fine). So 4 is the minimum.

---

## The CLI proof

`solutions.rkt` ends with top-level expressions; running it prints:

```
280
6
3
3
180
8
2531250000
90
42
2
-1
0
(cons 8 (cons 5 (cons 3 '())))
(cons 7 (cons 5 (cons 3 (cons 1 '()))))
#false
#true
32
7
2702
7
7
4
217000
(cons 1 (cons 3 (cons 4 (cons 5 (cons 6 (cons 7 (cons 8 (cons 10 (cons 14 '())))))))))
#true
#false
#false
#true
```

Exit code 0. Spot-check the hard ones: `(tree-depth-of-value bst 6)` → 2,
`(tree->list (bst-insert bst 5))` → `(1 3 4 5 6 7 8 10 14)` (still
sorted — 5 landed between 4 and 6), `(bst-contains? bst 5)` → `#false`
(5 was never in the original), `(tree-balanced? bst)` → `#true` while
`(tree-balanced? t3)` → `#false`.
