#reader(lib "htdp-beginner-reader.ss" "lang")((modname binary-trees) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; ============================================================
;; 01-binary-trees.rkt
;; Binary trees: the data definition, the two-branch template,
;; and six core functions that fall straight out of it.
;; Verified with:  racket 01-binary-trees.rkt
;; ============================================================

;; ------------------------------------------------------------
;; Section 1. The data definition
;; ------------------------------------------------------------

(define-struct node (val left right))

;; A BT (binary tree of numbers) is one of:
;; - empty
;; - (make-node Number BT BT)
;; interp. empty means "there is no tree here"; a node holds a
;;         value plus a left subtree and a right subtree.
;;
;; Two example trees to keep in mind:
;;   (make-node 42 empty empty)                  ; a leaf
;;   (make-node 5 (make-node 3 empty empty) empty) ; a stubby tree

;; Why two recursive positions?  A list has one "rest"; a binary
;; tree has two children.  That is the ENTIRE difference between
;; this block and the list block.  Everything else is the same
;; recipe: template mirrors the data definition, base case
;; matches the empty clause, recursive calls match the fields.

;; ------------------------------------------------------------
;; Section 2. Sample trees (with ASCII diagrams)
;; ------------------------------------------------------------

;;            5
;;           / \
;;          3   8
(define t1
  (make-node 5
             (make-node 3 empty empty)
             (make-node 8 empty empty)))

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

;; t3 is deliberately lopsided: every node has a left child but
;; the root has no right child at all.  Recursion does not care.
;; A tree does not have to be balanced or pretty to be a BT.

;; ------------------------------------------------------------
;; Section 3. The template (memorize this shape)
;; ------------------------------------------------------------
;; A function over a BT always starts life as this skeleton,
;; copied mechanically from the data definition:
;;
;; (define (bt-fn t)
;;   (cond
;;     [(empty? t) ...]
;;     [else (... (node-val t)
;;                (bt-fn (node-left t))
;;                (bt-fn (node-right t)))]))
;;
;; Two clauses, because the data definition has two clauses.
;; Two recursive calls, because the node has two BT fields.
;; The recursion is STRUCTURAL: every call gets a strict
;; sub-part of the input, so it terminates for free.

;; ------------------------------------------------------------
;; Section 4. tree-sum  (producing a Number)
;; ------------------------------------------------------------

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

;; Substitution trace for (tree-sum t1), t1 = 5 over (3) and (8):
;;   = (+ 5 (tree-sum (make-node 3 empty empty))
;;          (tree-sum (make-node 8 empty empty)))
;;   = (+ 5 (+ 3 (tree-sum empty) (tree-sum empty))
;;          (+ 8 (tree-sum empty) (tree-sum empty)))
;;   = (+ 5 (+ 3 0 0) (+ 8 0 0))
;;   = (+ 5 3 8)
;;   = 16

;; ------------------------------------------------------------
;; Section 5. tree-height  (structural, uses max)
;; ------------------------------------------------------------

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

;; The node itself contributes one level; below it, the tree
;; extends as deep as its TALLER child.  Hence max, not +.
;; (Adding the two child heights would double-count shared
;; levels -- a classic trap.)

;; ------------------------------------------------------------
;; Section 6. tree-count-nodes and tree-count-leaves
;; ------------------------------------------------------------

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

;; NOTE the extra clause!  The template has two clauses, but
;; "leaf" is not a separate case of the DATA -- it is a node
;; with two empty children.  We special-case it by inspecting
;; the node's children.  This is the standard trick for
;; "count the interesting nodes" functions.

;; ------------------------------------------------------------
;; Section 7. tree-product  (one more Number producer)
;; ------------------------------------------------------------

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

;; The base case is 1, not 0 -- multiplying by 0 would zero
;; out every tree.  Same lesson as product over a list.

;; ------------------------------------------------------------
;; Section 8. tree-contains?  (producing a Boolean)
;; ------------------------------------------------------------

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

;; "Search everywhere" = OR together the three places a value
;; could be: this node, the left subtree, the right subtree.
;; BSL's or stops at the first #true, so a hit deep in the
;; left subtree never wastes time on the right one.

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

;; ------------------------------------------------------------
;; Section 9. tree-map-double  (producing a NEW BT)
;; ------------------------------------------------------------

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

;; Output type is a BT, so the base case is empty (not 0, not
;; #false).  Each recursive call rebuilds one child with the
;; same recipe.  Shape is preserved; only the values change.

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

;; ------------------------------------------------------------
;; Section 10. tree->list  (collecting into a list)
;; ------------------------------------------------------------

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

;; Read the else-clause as: "everything on the left, then my
;; value, then everything on the right."  append glues the
;; three pieces.  On t2 (a proper BST shape) this produces a
;; sorted list -- that is not an accident, and we will use it
;; in the BST assignments.

;; Substitution trace for (tree->list t1):
;;   = (append (tree->list (make-node 3 empty empty))
;;             (cons 5 (tree->list (make-node 8 empty empty))))
;;   = (append (append empty (cons 3 (tree->list empty)))
;;             (cons 5 (append empty (cons 8 (tree->list empty)))))
;;   = (append (cons 3 empty) (cons 5 (cons 8 empty)))
;;   = (list 3 5 8)

;; ------------------------------------------------------------
;; Section 11. CLI proof -- printed values are the evidence
;; ------------------------------------------------------------

(tree-sum t1)
(tree-sum t2)
(tree-sum t3)
(tree-height t1)
(tree-height t2)
(tree-height t3)
(tree-count-nodes t2)
(tree-count-leaves t1)
(tree-count-leaves t2)
(tree-count-leaves (make-node 42 empty empty))
(tree-product t2)
(tree-contains? t2 15)
(tree-contains? t2 99)
(tree-map-double t1)
(tree->list t2)
(tree->list t3)
