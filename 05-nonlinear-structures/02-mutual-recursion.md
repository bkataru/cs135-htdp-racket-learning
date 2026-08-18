# 05-02 — Mutual Recursion

**Unit:** 05 — Non-Linear Structures
**File:** `02-mutual-recursion.md` + `02-mutual-recursion.rkt`
**Language level:** Beginning Student (BSL)
**Verify:** `racket 02-mutual-recursion.rkt` → EXIT:0, prints the proof values at the end.

Every code block in this file is copied verbatim from the verified
`02-mutual-recursion.rkt`.

---

## Learning goals

By the end of this lesson you can:

1. Recognize a *mutually referential* pair of data definitions (two
   definitions that point at each other).
2. Write the *two* templates such definitions demand — one function per
   data definition, calling each other.
3. Build a `Forest = List-of-BT` and sum/count/search across it.
4. Model a file system (`FSItem` = File or Folder) and compute size, item
   count, and name search over it.
5. Model an org chart (`Employee` = Worker or Manager) and count people,
   count workers, and total salary.
6. Explain *why* mutual recursion terminates: two structures, two size
   measures, one loop.

---

## 1. The idea in one paragraph

Everything in the previous lesson recursed on **one** data definition. But
real data is often circular: a folder contains files *and folders*; a
manager manages workers *and managers*; a forest is a list of trees. The
fix is a **function per data definition**, where each function calls the
other one. Templates still mirror the data — there are just *two*
templates, and they call each other.

```racket
;; So far every recursive function recursed on ONE data
;; definition.  But real data is often circular: a folder
;; contains files AND folders; a manager manages workers AND
;; managers; a forest is a list of trees.  The fix is a
;; function per data definition, where each function calls the
;; other one.  Templates still mirror the data -- there are
;; just TWO templates, and they call each other.
```

We will build up to the genuinely circular cases in three steps:
Forest (one-directional) → File system (fully circular) → Org chart
(fully circular, with a classic exam favourite: `count-employees`).

---

## 2. Step 1: Forest = List-of-BT (one-directional teamwork)

### The data

```racket
(define-struct node (val left right))

;; A BT is one of:
;; - empty
;; - (make-node Number BT BT)
;; (same struct as 01-binary-trees.rkt; copied so this file
;; runs standalone -- a real student file would do the same)
```

```racket
;; A Forest is a List-of-BT.
;; interp. a collection of trees that share no nodes
```

Three small trees, each with a name you can read off the diagram:

```racket
;;     1          10          100
;;    / \           \          |
;;   2   (empty)    20     (empty)
(define forest
  (list (make-node 1 (make-node 2 empty empty) empty)
        (make-node 10 empty (make-node 20 empty empty))
        (make-node 100 empty empty)))
```

A forest is *not* a new kind of structure — it is an ordinary list whose
elements happen to be trees. That is the whole trick of this step: **the
forest function reuses the list template, and delegates each element to
the tree function.**

### Worked example 1 — `forest-sum`

**Problem.** Sum every value in every tree of the forest.

**Recipe.** Two functions, one per data definition:

1. `tree-sum : BT -> Number` — already known from 01 (copied below).
2. `forest-sum : Forest -> Number` — the *list* template: empty → 0,
   otherwise `(tree-sum (first forest))` plus `(forest-sum (rest forest))`.

```racket
;; tree-sum : BT -> Number
;; produces the sum of every value in t
(check-expect (tree-sum empty) 0)
(check-expect (tree-sum (make-node 5 empty empty)) 5)

(define (tree-sum t)
  (cond
    [(empty? t) 0]
    [else (+ (node-val t)
             (tree-sum (node-left t))
             (tree-sum (node-right t)))]))
```

```racket
;; forest-sum : Forest -> Number
;; produces the sum of every value in every tree of the forest
(check-expect (forest-sum empty) 0)
(check-expect (forest-sum forest) 133)

(define (forest-sum forest)
  (cond
    [(empty? forest) 0]
    [else (+ (tree-sum (first forest))
             (forest-sum (rest forest)))]))
```

**Substitution trace** — watch the delegation happen at the very first
step; `tree-sum` swallows a whole tree, then control returns to
`forest-sum`:

```racket
;; Substitution trace for (forest-sum forest):
;;   = (+ (tree-sum (make-node 1 (make-node 2 empty empty) empty))
;;        (forest-sum (rest forest)))
;;   = (+ 3
;;        (+ (tree-sum (make-node 10 empty (make-node 20 empty empty)))
;;           (forest-sum (rest (rest forest)))))
;;   = (+ 3 (+ 30 (tree-sum (make-node 100 empty empty))))
;;   = (+ 3 (+ 30 100))
;;   = 133
```

**Output:** `133` (1+2+10+20+100 — you can add them in your head to
double-check).

Why "one-directional"? Because the tree function never looks at the
forest — the dependency goes one way only:

```racket
;; The pattern: the forest function handles the LIST structure
;; (first/rest/empty) and delegates each element to the TREE
;; function.  The tree function never looks at the forest --
;; so this is "one-directional" teamwork: forest-sum calls
;; tree-sum, never the other way around.
```

---

## 3. Same delegation, different combiners

The forest layer is *always* the same list-shaped skeleton; only the
combiner changes to match the question. Compare:

| Question | Forest combiner | Tree helper | Example |
|---|---|---|---|
| total of all values | `+` (add each tree's sum) | `tree-sum` | `(forest-sum forest)` → 133 |
| total leaves | `+` (add each tree's leaves) | `tree-count-leaves` | `(forest-count-leaves forest)` → 3 |
| tallest tree | `max` (take the tallest) | `tree-height` | `(forest-height forest)` → 2 |
| does target appear | `or` (any tree has it) | `tree-contains?` | `(forest-contains? forest 20)` → #true |
| collect all values | `append` (glue the lists) | `tree->list` | `(forest->list forest)` |

```racket
;; tree-count-leaves : BT -> Number
(check-expect (tree-count-leaves empty) 0)
(check-expect (tree-count-leaves (make-node 9 empty empty)) 1)

(define (tree-count-leaves t)
  (cond
    [(empty? t) 0]
    [(and (empty? (node-left t)) (empty? (node-right t))) 1]
    [else (+ (tree-count-leaves (node-left t))
             (tree-count-leaves (node-right t)))]))

;; forest-count-leaves : Forest -> Number
;; produces how many leaves all the trees have, added together
(check-expect (forest-count-leaves empty) 0)
(check-expect (forest-count-leaves forest) 3)

(define (forest-count-leaves forest)
  (cond
    [(empty? forest) 0]
    [else (+ (tree-count-leaves (first forest))
             (forest-count-leaves (rest forest)))]))
```

```racket
;; tree-height : BT -> Number
(check-expect (tree-height empty) 0)
(check-expect (tree-height (make-node 1 empty empty)) 1)

(define (tree-height t)
  (cond
    [(empty? t) 0]
    [else (+ 1 (max (tree-height (node-left t))
                    (tree-height (node-right t))))]))

;; forest-height : Forest -> Number
;; produces the height of the TALLEST tree in the forest
(check-expect (forest-height empty) 0)
(check-expect (forest-height forest) 2)

(define (forest-height forest)
  (cond
    [(empty? forest) 0]
    [else (max (tree-height (first forest))
               (forest-height (rest forest)))]))
```

```racket
;; tree-contains? : BT Number -> Boolean
(check-expect (tree-contains? (make-node 7 empty empty) 7) #true)
(check-expect (tree-contains? (make-node 7 empty empty) 8) #false)

(define (tree-contains? t target)
  (cond
    [(empty? t) #false]
    [else (or (= (node-val t) target)
              (tree-contains? (node-left t) target)
              (tree-contains? (node-right t) target))]))

;; forest-contains? : Forest Number -> Boolean
;; produces #true if target appears in ANY tree of the forest
(check-expect (forest-contains? empty 5) #false)
(check-expect (forest-contains? forest 20) #true)
(check-expect (forest-contains? forest 42) #false)

(define (forest-contains? forest target)
  (cond
    [(empty? forest) #false]
    [else (or (tree-contains? (first forest) target)
              (forest-contains? (rest forest) target))]))
```

```racket
;; tree->list : BT -> List-of-numbers
(check-expect (tree->list empty) empty)
(check-expect (tree->list (make-node 4 (make-node 2 empty empty) empty))
              (list 2 4))

(define (tree->list t)
  (cond
    [(empty? t) empty]
    [else (append (tree->list (node-left t))
                  (cons (node-val t)
                        (tree->list (node-right t))))]))

;; forest->list : Forest -> List-of-numbers
;; produces every value in every tree, one tree at a time
(check-expect (forest->list empty) empty)
(check-expect (forest->list forest) (list 2 1 10 20 100))

(define (forest->list forest)
  (cond
    [(empty? forest) empty]
    [else (append (tree->list (first forest))
                  (forest->list (rest forest)))]))
```racket
;; tree-count-leaves : BT -> Number
(check-expect (tree-count-leaves empty) 0)
(check-expect (tree-count-leaves (make-node 9 empty empty)) 1)

(define (tree-count-leaves t)
  (cond
    [(empty? t) 0]
    [(and (empty? (node-left t)) (empty? (node-right t))) 1]
    [else (+ (tree-count-leaves (node-left t))
             (tree-count-leaves (node-right t)))]))

;; forest-count-leaves : Forest -> Number
;; produces how many leaves all the trees have, added together
(check-expect (forest-count-leaves empty) 0)
(check-expect (forest-count-leaves forest) 3)

(define (forest-count-leaves forest)
  (cond
    [(empty? forest) 0]
    [else (+ (tree-count-leaves (first forest))
             (forest-count-leaves (rest forest)))]))

;; tree-height : BT -> Number
(check-expect (tree-height empty) 0)
(check-expect (tree-height (make-node 1 empty empty)) 1)

(define (tree-height t)
  (cond
    [(empty? t) 0]
    [else (+ 1 (max (tree-height (node-left t))
                    (tree-height (node-right t))))]))

;; forest-height : Forest -> Number
;; produces the height of the TALLEST tree in the forest
(check-expect (forest-height empty) 0)
(check-expect (forest-height forest) 2)

(define (forest-height forest)
  (cond
    [(empty? forest) 0]
    [else (max (tree-height (first forest))
               (forest-height (rest forest)))]))

;; tree-contains? : BT Number -> Boolean
(check-expect (tree-contains? (make-node 7 empty empty) 7) #true)
(check-expect (tree-contains? (make-node 7 empty empty) 8) #false)

(define (tree-contains? t target)
  (cond
    [(empty? t) #false]
    [else (or (= (node-val t) target)
              (tree-contains? (node-left t) target)
              (tree-contains? (node-right t) target))]))

;; forest-contains? : Forest Number -> Boolean
;; produces #true if target appears in ANY tree of the forest
(check-expect (forest-contains? empty 5) #false)
(check-expect (forest-contains? forest 20) #true)
(check-expect (forest-contains? forest 42) #false)

(define (forest-contains? forest target)
  (cond
    [(empty? forest) #false]
    [else (or (tree-contains? (first forest) target)
              (forest-contains? (rest forest) target))]))

;; tree->list : BT -> List-of-numbers
(check-expect (tree->list empty) empty)
(check-expect (tree->list (make-node 4 (make-node 2 empty empty) empty))
              (list 2 4))

(define (tree->list t)
  (cond
    [(empty? t) empty]
    [else (append (tree->list (node-left t))
                  (cons (node-val t)
                        (tree->list (node-right t))))]))

;; forest->list : Forest -> List-of-numbers
;; produces every value in every tree, one tree at a time
(check-expect (forest->list empty) empty)
(check-expect (forest->list forest) (list 2 1 10 20 100))

(define (forest->list forest)
  (cond
    [(empty? forest) empty]
    [else (append (tree->list (first forest))
                  (forest->list (rest forest)))]))
```

The forest functions all *look* identical — the only thing that changes
is which tree helper they call and how they combine the results:

```racket
;; NOTE the difference: forest-sum ADDS each tree's sum, but
;; forest-height takes the MAX of each tree's height.  Same
;; template, different combiner -- the combiner always matches
;; the meaning of the question being asked.
```

Memorize that sentence — "the combiner matches the meaning of the
question" — it is the tie-breaker for half the exam questions in this
block.

---

## 4. Step 2: a file system (TRUE mutual recursion)

### The data

Here the definitions genuinely point at each other: an `FSItem` can be a
`folder`, and a folder's `contents` is a `List-of-FSItem` — which is a
list of FSItems again.

```racket
(define-struct file (name size))
(define-struct folder (name contents))
```

```racket
;; A FSItem is one of:
;; - (make-file String Number)             ; name, size in bytes
;; - (make-folder String List-of-FSItem)   ; name, contents
;;
;; A Folder is a (make-folder String List-of-FSItem).
;;
;; These definitions point at EACH OTHER: an FSItem can be a
;; folder, and a folder's contents are FSItems again.  That is
;; what "mutually referential data definitions" means, and it is
;; exactly how real operating systems model directories.
```

### The template pair

Two data definitions → two templates. Each function's shape comes from
*its own* data definition; the cross-calls are exactly where the data
definitions cross:

```racket
;; The template pair for this data:
;;
;; (define (fsitem-fn item)
;;   (cond
;;     [(file? item) ...]
;;     [(folder? item) (... (folder-fn (folder-contents item)))]))
;;
;; (define (folder-fn lst)
;;   (cond
;;     [(empty? lst) ...]
;;     [else (... (fsitem-fn (first lst))
;;                (folder-fn (rest lst)))]))
;;
;; Each function's shape comes from ITS OWN data definition;
;; the cross-calls are exactly where the data definitions
;; cross.
```

Note the recursion path is now a *loop*: `fsitem-fn` → `folder-fn` →
`fsitem-fn` → `folder-fn` → … Every trip through the loop shrinks one of
the two structures, so it still terminates.

### The sample file system

```racket
;;                  "root"
;;               /    |     \
;;         "a.txt"  "src"  "b.txt"
;;                 /  |  \
;;           "main.rkt" "lib.rkt" "img"
;;                                 |
;;                              "logo.png"
(define fs
  (make-folder "root"
    (list (make-file "a.txt" 100)
          (make-folder "src"
            (list (make-file "main.rkt" 2000)
                  (make-file "lib.rkt" 1500)
                  (make-folder "img"
                    (list (make-file "logo.png" 500)))))
          (make-file "b.txt" 50))))
```

### Worked example 2 — `fsitem-size`

**Problem.** Total bytes used, counting every file at every depth.

**Recipe.**

1. `fsitem-size : FSItem -> Number` — the item template: a file
   contributes its size; a folder contributes the total of its contents
   (delegate to `folder-size`).
2. `folder-size : List-of-FSItem -> Number` — the list template: empty →
   0; else the first item's size plus the rest.

```racket
;; fsitem-size : FSItem -> Number
;; produces the total bytes used by item, counting every file
;; anywhere inside it
(check-expect (fsitem-size (make-file "tiny.txt" 3)) 3)
(check-expect (fsitem-size (make-folder "empty-dir" empty)) 0)
(check-expect (fsitem-size fs) 4150)

(define (fsitem-size item)
  (cond
    [(file? item) (file-size item)]
    [(folder? item) (folder-size (folder-contents item))]))
```

```racket
;; folder-size : List-of-FSItem -> Number
;; produces the total size of every item in the list
(check-expect (folder-size empty) 0)
(check-expect (folder-size (list (make-file "a" 1) (make-file "b" 2))) 3)

(define (folder-size lst)
  (cond
    [(empty? lst) 0]
    [else (+ (fsitem-size (first lst))
             (folder-size (rest lst)))]))
```

**Substitution trace** — follow the ping-pong between the two functions
as the size of `fs` (root → src → img → back out) is computed:

```racket
;; Watch the recursion go around the loop on (fsitem-size fs):
;;   fsitem-size(folder "root")
;;   = folder-size(contents of "root")
;;   = (+ (fsitem-size (make-file "a.txt" 100))
;;        (folder-size (rest of contents)))
;;   = (+ 100
;;        (+ (fsitem-size (make-folder "src" ...))
;;           (folder-size (list (make-file "b.txt" 50)))))
;;   = (+ 100 (+ (folder-size (contents of "src")) 50))
;;   = (+ 100 (+ (+ 2000 (+ 1500 (folder-size (list img)))) 50))
;;   = (+ 100 (+ (+ 2000 (+ 1500 500)) 50))
;;   = 4150
;; Every step shrinks SOME structure: either the list gets
;; shorter, or the item gets shallower.  That is why this
;; terminates -- two structures, two size measures, one loop.
```

**Output:** `4150` = 100 + 2000 + 1500 + 500 + 50.

The trace is worth re-reading twice: each `=` line is a call to one of
the two functions, and the two alternate the way the two data definitions
alternate. Structure of data, structure of code — always.

---

## 5. Two more file-system pairs

Once the pair exists, new questions are just new bodies in the same two
templates.

**Count items** (every file and folder counts, including the one you
start with — so a folder's count is `1 +` its contents' count):

```racket
;; fsitem-count : FSItem -> Number
;; produces how many items live inside item, counting item itself
(check-expect (fsitem-count (make-file "x" 1)) 1)
(check-expect (fsitem-count fs) 8)

(define (fsitem-count item)
  (cond
    [(file? item) 1]
    [(folder? item) (+ 1 (folder-count (folder-contents item)))]))
```

```racket
;; folder-count : List-of-FSItem -> Number
(check-expect (folder-count empty) 0)
(check-expect (folder-count (list (make-file "x" 1))) 1)

(define (folder-count lst)
  (cond
    [(empty? lst) 0]
    [else (+ (fsitem-count (first lst))
             (folder-count (rest lst)))]))
```

**Search by name** (folders check *their own* name too — the file-system
analogue of `or` over three places; here it is `or` over two):

```racket
;; fsitem-contains-name? : FSItem String -> Boolean
;; produces #true if something named target lives anywhere
;; inside item, including item itself
(check-expect (fsitem-contains-name? fs "logo.png") #true)
(check-expect (fsitem-contains-name? fs "src") #true)
(check-expect (fsitem-contains-name? fs "secret.txt") #false)

(define (fsitem-contains-name? item target)
  (cond
    [(file? item) (string=? (file-name item) target)]
    [(folder? item)
     (or (string=? (folder-name item) target)
         (folder-contains-name? (folder-contents item) target))]))
```

```racket
;; folder-contains-name? : List-of-FSItem String -> Boolean
(check-expect (folder-contains-name? empty "x") #false)
(check-expect (folder-contains-name? (list (make-file "x" 1) (make-file "y" 2)) "y")
              #true)

(define (folder-contains-name? lst target)
  (cond
    [(empty? lst) #false]
    [else (or (fsitem-contains-name? (first lst) target)
              (folder-contains-name? (rest lst) target))]))
```

Notice `fsitem-contains-name?` is the *only* function of the three pairs
whose folder clause has two branches to OR: the folder itself, and its
contents. Every other pair delegates the whole folder to the list
function. The extra `or` appears exactly when "the thing being searched
for" can live at the current level itself.

---

## 6. Step 3: the org chart — `count-employees`

This is the classic: a small company, managers and workers, and the
perennial exam question "how many people report, directly or indirectly?"

### The data

```racket
(define-struct worker (name salary))
(define-struct manager (name reports))
```

```racket
;; An Employee is one of:
;; - (make-worker String Number)             ; name, salary
;; - (make-manager String List-of-Employee)  ; name, direct reports
;;
;; A List-of-Employee is one of:
;; - empty
;; - (cons Employee List-of-Employee)
;;
;; Same mutual shape as the file system: an Employee can hold a
;; List-of-Employee, whose elements are Employees again.
```

This is the *third* time we have seen the same skeleton (forest, file
system, org chart). By now the shape should be screaming at you: two
definitions, one is a list of the other, templates call each other.

### The sample company

```racket
;;                "CEO"
;;             /   |    \
;;        "CTO"  "CFO"  "COO"
;;        /   \           |
;;   "DevLead" "QA"     "Ops"
;;    /     \
;; "Alice" "Bob"
(define org
  (make-manager "CEO"
    (list (make-manager "CTO"
            (list (make-manager "DevLead"
                    (list (make-worker "Alice" 90000)
                          (make-worker "Bob" 85000)))
                  (make-worker "QA" 70000)))
          (make-worker "CFO" 95000)
          (make-manager "COO"
            (list (make-worker "Ops" 60000))))))
```

### Worked example 3 — `count-employees`

**Problem.** How many people are in the whole reporting tree, including
the boss themselves?

**Recipe.**

1. `count-employees : Employee -> Number` — a worker is 1 person; a
   manager is 1 (themselves) plus the count of their direct reports.
2. `count-employees-in-list : List-of-Employee -> Number` — the list
   template again: empty → 0; else first person + rest.

```racket
;; count-employees : Employee -> Number
;; produces the number of people under emp, including emp themself
(check-expect (count-employees (make-worker "solo" 1)) 1)
(check-expect (count-employees (make-manager "lonely" empty)) 1)
(check-expect (count-employees org) 9)

(define (count-employees emp)
  (cond
    [(worker? emp) 1]
    [(manager? emp) (+ 1 (count-employees-in-list (manager-reports emp)))]))
```

```racket
;; count-employees-in-list : List-of-Employee -> Number
;; produces how many people are in the whole list of employees
(check-expect (count-employees-in-list empty) 0)
(check-expect (count-employees-in-list (list (make-worker "a" 1) (make-worker "b" 2)))
              2)

(define (count-employees-in-list lst)
  (cond
    [(empty? lst) 0]
    [else (+ (count-employees (first lst))
             (count-employees-in-list (rest lst)))]))
```

**Substitution trace** — the loop on the CTO subtree (CTO manages
DevLead and QA; DevLead manages Alice and Bob), the same ping-pong as the
file system:

```racket
;; Substitution trace of the loop on the CTO subtree:
;;   (count-employees (make-manager "CTO" (list DevLead QA)))
;;   = (+ 1 (count-employees-in-list (list DevLead QA)))
;;   = (+ 1 (+ (count-employees DevLead)
;;             (count-employees-in-list (list QA))))
;;   = (+ 1 (+ (+ 1 (count-employees-in-list (list Alice Bob)))
;;             (+ 1 (count-employees-in-list (list QA)))))
;;   = (+ 1 (+ (+ 1 (+ 1 1)) (+ 1 1)))          ; 3 + 2
;;   = 6                                        ; CTO + DevLead + Alice + Bob + QA
;; The two functions take turns reducing -- exactly like the
;; two data definitions take turns containing each other.
```

**Output:** `9` for the whole company (CEO, CTO, DevLead, Alice, Bob, QA,
CFO, COO, Ops).

---

## 7. Variations: `count-workers` and `total-salary`

Same pair-pattern; the only changes are *which clause produces a value*
and *which values get added*.

**Count only workers** — managers produce 0 (they are not workers), so
the manager clause delegates *without* adding 1:

```racket
;; count-workers : Employee -> Number
;; produces how many WORKERS are under emp (managers do not count)
(check-expect (count-workers (make-worker "solo" 1)) 1)
(check-expect (count-workers org) 5)

(define (count-workers emp)
  (cond
    [(worker? emp) 1]
    [(manager? emp) (count-workers-in-list (manager-reports emp))]))
```

**Total salary** — workers produce their salary; managers produce the sum
of their reports' salaries (managers have no salary field in this data
definition — that is a modelling choice, and a good discussion point):

```racket
;; total-salary : Employee -> Number
;; produces the sum of all worker salaries under emp (managers
;; have no salary field in this data definition)
(check-expect (total-salary (make-worker "solo" 1)) 1)
(check-expect (total-salary org) 400000)

(define (total-salary emp)
  (cond
    [(worker? emp) (worker-salary emp)]
    [(manager? emp) (total-salary-in-list (manager-reports emp))]))
```

Three questions, three function pairs, one skeleton. If you can write
`count-employees` from scratch, you can write all six functions in
sections 5–7 — and the file-system versions too.

---

## 8. The general recipe for mutual recursion

When you meet a new mutually referential pair, do this in order:

1. **Write both data definitions** and circle the places where they
   reference each other. E.g. `FSItem` contains `List-of-FSItem`;
   `Employee` contains `List-of-Employee`.
2. **Write one template per definition.** The "item" template has one
   clause per item case (worker/manager, file/folder); the "list"
   template is the ordinary two-clause list skeleton. Put the template
   pair in comments before writing any real function.
3. **Ask: what does each clause contribute?** A worker contributes 1; a
   manager contributes 1 + reports. A file contributes its size; a folder
   contributes the size of its contents. Fill in the bases: empty lists
   contribute the identity for the combiner (0, 1, `empty`, `#false`).
4. **Check the loop shrinks.** Every path from `item-fn` back to
   `item-fn` passes through `list-fn`, and each pass consumes either one
   list element or one level of nesting. Terminates.
5. **Test with a small, hand-drawn example** before running anything
   bigger — the traces above are exactly what you should reproduce by
   hand.

---

## 9. The CLI proof

```
$ racket 02-mutual-recursion.rkt
133
3
2
#true
#false
(cons 2 (cons 1 (cons 10 (cons 20 (cons 100 '())))))
4150
8
#true
#true
#false
9
5
400000
```

Exit code 0. Reading the lines: forest sum 133, forest leaves 3, forest
height 2, contains? #true/#false, flattened forest list (2 1 10 20 100),
file system size 4150, item count 8, name search #true/#true/#false, and
the org chart: 9 employees, 5 workers, total salary 400,000.

---

## 10. Gotchas

1. **One function per data definition — never fewer.** If you try to
   write `count-employees` as a single function, you'll find yourself
   duplicating the list recursion inline. The helper is not optional
   cleverness; it *is* the second half of the mutual definition.
2. **The manager/folder clause often needs a `+ 1` the worker/file
   clause doesn't.** "Count items including the one you started with"
   (`fsitem-count`) vs "sum sizes of files only" (`fsitem-size`) — read
   the problem statement and decide whether the container itself counts.
3. **`or` short-circuits.** In `folder-contains-name?`, the first `#true`
   stops all further searching. Correct — and usually faster than the
   naive version.
4. **Don't confuse `first`/`rest` (lists) with selectors (structs).** In
   `count-employees-in-list`, the element is an *Employee*; you must
   delegate back with `(count-employees (first lst))` — not try to call
   `manager-reports` on it (a worker has no such field).
5. **Strings need `string=?`, not `=`.** `(= "a" "a")` is a type error;
   the file-system search uses `string=?`. (And `equal?` would work too,
   but `string=?` is the precise tool.)
6. **The base case of the list half must match the combiner.** `+` sums
   base out at 0; `max` heights base out at 0; `append` flattens base out
   at `empty`; `or` searches base out at `#false`. One wrong base value
   silently corrupts every answer.

---

## 11. Why this matters

Mutual recursion is how you model *containment* — and containment is
everywhere: directories contain files and directories; companies contain
people who manage companies-shaped things; XML/JSON documents contain
documents. The two-function pattern you just learned is the shape of
every recursive-descent parser and every file-system traversal you'll
ever write. It is also the step that separates "I can follow the list
template" from "I can decompose a real system into data definitions" —
which is exactly the skill the rest of the course keeps grading.

---

## 12. Fun hook

Every operating system is secretly a mutual recursion problem. When you
run `du -sh`, something very close to `fsitem-size` walks your whole disk
tree. When you run `rm -rf`, something very close to a mutually recursive
function walks it *deleting*. And the next time you get a "your upload
exceeds the size limit" error, you can smile: that's just
`(fsitem-size (make-folder "you" ...))` doing its job.

Why do managers *always* recurse, even when they have zero reports? Try
`(count-employees (make-manager "lonely" empty))` — it returns 1, not 0.
A boss with nobody to manage is still an employee. The empty list is the
tree's `empty`: it terminates the recursion without pretending nothing
exists. Small modelling decisions like that one are the whole game.
