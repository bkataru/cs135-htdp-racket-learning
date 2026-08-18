#reader(lib "htdp-beginner-reader.ss" "lang")((modname tree-solutions) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; ============================================================
;; solutions.rkt
;; Complete solutions to every problem in assignments.md.
;; Verified with:  racket solutions.rkt
;; ============================================================

;; ------------------------------------------------------------
;; Setup: structs and shared helpers (same ones as the concept
;; files, collected here so this file runs standalone)
;; ------------------------------------------------------------

(define-struct node (val left right))
(define-struct file (name size))
(define-struct folder (name contents))
(define-struct worker (name salary))
(define-struct manager (name reports))

;; A BT is one of:
;; - empty
;; - (make-node Number BT BT)

(define (tree-sum t)
  (cond
    [(empty? t) 0]
    [else (+ (node-val t)
             (tree-sum (node-left t))
             (tree-sum (node-right t)))]))

(define (tree-count-nodes t)
  (cond
    [(empty? t) 0]
    [else (+ 1
             (tree-count-nodes (node-left t))
             (tree-count-nodes (node-right t)))]))

(define (tree-count-leaves t)
  (cond
    [(empty? t) 0]
    [(and (empty? (node-left t)) (empty? (node-right t))) 1]
    [else (+ (tree-count-leaves (node-left t))
             (tree-count-leaves (node-right t)))]))

(define (tree-height t)
  (cond
    [(empty? t) 0]
    [else (+ 1 (max (tree-height (node-left t))
                    (tree-height (node-right t))))]))

(define (tree->list t)
  (cond
    [(empty? t) empty]
    [else (append (tree->list (node-left t))
                  (cons (node-val t)
                        (tree->list (node-right t))))]))

;; Sample trees reused by several problems (same ones as
;; 01-binary-trees.rkt, copied so this file runs standalone):

;;            5
;;           / \
;;          3   8
(define t1
  (make-node 5
             (make-node 3 empty empty)
             (make-node 8 empty empty)))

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

;; ------------------------------------------------------------
;; Problem 1 (in-class).  Build t4 from the ASCII diagram, then
;; run the taught functions on it.
;; ------------------------------------------------------------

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

(check-expect (tree-sum t4) 280)
(check-expect (tree-count-nodes t4) 6)
(check-expect (tree-count-leaves t4) 3)
(check-expect (tree-height t4) 3)

;; ------------------------------------------------------------
;; Problem 2 (in-class).  tree-count-nodes (implemented above
;; in the helpers -- here it is exercised on t4).
;; ------------------------------------------------------------

(check-expect (tree-count-nodes empty) 0)
(check-expect (tree-count-nodes (make-node 1 empty empty)) 1)

;; ------------------------------------------------------------
;; Problem 3 (in-class).  tree-sum-of-evens
;; ------------------------------------------------------------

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

;; ------------------------------------------------------------
;; Problem 4 (in-class).  tree-product
;; ------------------------------------------------------------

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

;; ------------------------------------------------------------
;; Problem 5 (homework).  tree-max
;; ------------------------------------------------------------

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
;; Trace for (tree-max t4): the 90 lives deep in the right side.
;;   = (max 50 (tree-max (node-left t4)) (tree-max (node-right t4)))
;;   = (max 50 (max 25 (tree-max 10) (tree-max 30))
;;            (max 75 (tree-max (make-node 90 empty empty))))
;;   = (max 50 (max 25 10 30) (max 75 90))
;;   = (max 50 30 90)
;;   = 90

;; ------------------------------------------------------------
;; Problem 6 (homework).  tree-depth-of-value
;; ------------------------------------------------------------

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

;; ------------------------------------------------------------
;; Problem 7 (homework).  mirror-tree
;; ------------------------------------------------------------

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

;; ------------------------------------------------------------
;; Problem 8 (homework).  tree-all-even?
;; ------------------------------------------------------------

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

;; ------------------------------------------------------------
;; Problem 9 (homework).  forest-sum and forest-count-nodes
;; ------------------------------------------------------------

;; A Forest is a List-of-BT.

;;      2           9           4
;;     / \         / \         / \
;;    1   3       8  (empty) (empty) 5
(define forest2
  (list (make-node 2 (make-node 1 empty empty)
                     (make-node 3 empty empty))
        (make-node 9 (make-node 8 empty empty) empty)
        (make-node 4 empty (make-node 5 empty empty))))

;; forest-sum : Forest -> Number
;; produces the sum of every value in every tree
(check-expect (forest-sum empty) 0)
(check-expect (forest-sum forest2) 32)

(define (forest-sum forest)
  (cond
    [(empty? forest) 0]
    [else (+ (tree-sum (first forest))
             (forest-sum (rest forest)))]))

;; forest-count-nodes : Forest -> Number
;; produces the total number of nodes in all the trees
(check-expect (forest-count-nodes empty) 0)
(check-expect (forest-count-nodes forest2) 7)

(define (forest-count-nodes forest)
  (cond
    [(empty? forest) 0]
    [else (+ (tree-count-nodes (first forest))
             (forest-count-nodes (rest forest)))]))

;; ------------------------------------------------------------
;; Problem 10 (homework).  file-system size and count
;; ------------------------------------------------------------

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

;; fsitem-size : FSItem -> Number
;; produces the total bytes used by item, files only
(check-expect (fsitem-size (make-file "x" 7)) 7)
(check-expect (fsitem-size fs2) 2702)

(define (fsitem-size item)
  (cond
    [(file? item) (file-size item)]
    [(folder? item) (folder-size (folder-contents item))]))

;; folder-size : List-of-FSItem -> Number
(define (folder-size lst)
  (cond
    [(empty? lst) 0]
    [else (+ (fsitem-size (first lst))
             (folder-size (rest lst)))]))

;; fsitem-count : FSItem -> Number
;; produces how many items live inside item, counting item itself
(check-expect (fsitem-count (make-file "x" 7)) 1)
(check-expect (fsitem-count fs2) 7)

(define (fsitem-count item)
  (cond
    [(file? item) 1]
    [(folder? item) (+ 1 (folder-count (folder-contents item)))]))

;; folder-count : List-of-FSItem -> Number
(define (folder-count lst)
  (cond
    [(empty? lst) 0]
    [else (+ (fsitem-count (first lst))
             (folder-count (rest lst)))]))

;; ------------------------------------------------------------
;; Problem 11 (homework).  count-employees and count-workers
;; ------------------------------------------------------------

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

;; count-employees : Employee -> Number
;; produces the number of people under emp, including emp themself
(check-expect (count-employees (make-worker "solo" 1)) 1)
(check-expect (count-employees org2) 7)

(define (count-employees emp)
  (cond
    [(worker? emp) 1]
    [(manager? emp) (+ 1 (count-employees-in-list (manager-reports emp)))]))

;; count-employees-in-list : List-of-Employee -> Number
(define (count-employees-in-list lst)
  (cond
    [(empty? lst) 0]
    [else (+ (count-employees (first lst))
             (count-employees-in-list (rest lst)))]))

;; count-workers : Employee -> Number
;; produces how many WORKERS are under emp (managers do not count)
(check-expect (count-workers (make-worker "solo" 1)) 1)
(check-expect (count-workers org2) 5)

(define (count-workers emp)
  (cond
    [(worker? emp) 1]
    [(manager? emp) (count-workers-in-list (manager-reports emp))]))

;; count-workers-in-list : List-of-Employee -> Number
(define (count-workers-in-list lst)
  (cond
    [(empty? lst) 0]
    [else (+ (count-workers (first lst))
             (count-workers-in-list (rest lst)))]))

;; total-salary : Employee -> Number
;; produces the sum of worker salaries under emp
(check-expect (total-salary (make-worker "solo" 1)) 1)
(check-expect (total-salary org2) 217000)

(define (total-salary emp)
  (cond
    [(worker? emp) (worker-salary emp)]
    [(manager? emp) (total-salary-in-list (manager-reports emp))]))

;; total-salary-in-list : List-of-Employee -> Number
(define (total-salary-in-list lst)
  (cond
    [(empty? lst) 0]
    [else (+ (total-salary (first lst))
             (total-salary-in-list (rest lst)))]))

;; ------------------------------------------------------------
;; Problem 12 (homework).  bst-insert
;; ------------------------------------------------------------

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

;; ------------------------------------------------------------
;; Problem 13 (homework).  bst-contains?
;; ------------------------------------------------------------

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

;; ------------------------------------------------------------
;; Problem 14 (challenge).  tree-balanced?
;; ------------------------------------------------------------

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
;; Trace for (tree-balanced? t3): root 7 has left height 2, right 0.
;;   = (and (<= (abs (- 2 0)) 1) (tree-balanced? left) (tree-balanced? right))
;;   = (and (<= 2 1) ...)         ; #false -- the and short-circuits
;;   = #false
;; The whole tree is unbalanced because the ROOT is unbalanced, even
;; though both subtrees are fine on their own.

;; ------------------------------------------------------------
;; CLI proof -- printed values are the evidence
;; ------------------------------------------------------------

(tree-sum t4)
(tree-count-nodes t4)
(tree-count-leaves t4)
(tree-height t4)
(tree-sum-of-evens t4)
(tree-sum-of-evens t1)
(tree-product t4)
(tree-max t4)
(tree-max (make-node 42 empty empty))
(tree-depth-of-value bst 6)
(tree-depth-of-value bst 5)
(tree-depth-of-value bst 8)
(tree->list (mirror-tree t1))
(tree->list (mirror-tree t3))
(tree-all-even? t1)
(tree-all-even? (make-node 2 (make-node 4 empty empty) empty))
(forest-sum forest2)
(forest-count-nodes forest2)
(fsitem-size fs2)
(fsitem-count fs2)
(count-employees org2)
(count-workers org2)
(total-salary org2)
(tree->list (bst-insert bst 5))
(bst-contains? bst 7)
(bst-contains? bst 5)
(tree-balanced? t3)
(tree-balanced? bst)
