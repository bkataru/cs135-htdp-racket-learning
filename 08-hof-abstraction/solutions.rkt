#reader(lib "htdp-intermediate-lambda-reader.ss" "lang")((modname hof-solutions) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =========================================================
;; solutions.rkt — all assignment solutions for unit 08
;; Pair with assignments.md and answers.md.
;; Run:  racket solutions.rkt
;; Every top-level expression prints its value when the file
;; runs; those printed values are the CLI proof.
;; =========================================================

;; ---------------------------------------------------------
;; Shared data — trees used by the abstract-tree problems
;; ---------------------------------------------------------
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

;; =========================================================
;; IN-CLASS PROBLEMS
;; =========================================================

;; ---------------------------------------------------------
;; IC1 — count-positives : List-of-Number -> Number
;; produces how many elements of lst are positive
;; one line: filter keeps the positives, length counts them
;; ---------------------------------------------------------
(define (count-positives lst)
  (length (filter positive? lst)))

(check-expect (count-positives (list -1 2 -3 4)) 2)
(check-expect (count-positives empty) 0)

;; ---------------------------------------------------------
;; IC2 — sum-of-squares : List-of-Number -> Number
;; produces the sum of the squares of the elements
;; one line: map squares each element, foldr sums them
;; ---------------------------------------------------------
(define (sum-of-squares lst)
  (foldr + 0 (map sqr lst)))

(check-expect (sum-of-squares (list 1 2 3)) 14)
(check-expect (sum-of-squares empty) 0)

;; ---------------------------------------------------------
;; IC3 — total-string-length : List-of-String -> Number
;; produces the sum of the lengths of all the strings
;; one line: map string-length, then foldr +
;; ---------------------------------------------------------
(define (total-string-length lst)
  (foldr + 0 (map string-length lst)))

(check-expect (total-string-length (list "a" "bb" "ccc")) 6)
(check-expect (total-string-length empty) 0)

;; ---------------------------------------------------------
;; IC4 — keep-positives : List-of-Number -> List-of-Number
;; produces the sublist containing only the positive elements
;; filter does the whole job
;; ---------------------------------------------------------
(define (keep-positives lst)
  (filter positive? lst))

(check-expect (keep-positives (list -1 2 -3 4)) (list 2 4))
(check-expect (keep-positives empty) empty)

;; ---------------------------------------------------------
;; IC5 — my-filter : (X -> Boolean) List-of-X -> List-of-X
;; produces the sublist of lst whose elements pass the keep? test
;; reimplemented from the structural template (no builtin filter)
;; ---------------------------------------------------------
(define (my-filter keep? lst)
  (cond
    [(empty? lst) empty]
    [else (if (keep? (first lst))
              (cons (first lst) (my-filter keep? (rest lst)))
              (my-filter keep? (rest lst)))]))

(check-expect (my-filter positive? (list -1 2 3)) (list 2 3))
(check-expect (my-filter even? (list 1 2 3 4)) (list 2 4))

;; ---------------------------------------------------------
;; IC6 — abstract-tree : Y (X Y Y -> Y) BT-of-X -> Y
;; folds a tree: empty -> base; node -> (combine v (fold left) (fold right))
;; then tree-product : BT-of-Number -> Number via abstract-tree
;; ---------------------------------------------------------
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

;; =========================================================
;; HOMEWORK PROBLEMS
;; =========================================================

;; ---------------------------------------------------------
;; HW1 — my-length : List-of-X -> Number
;; produces how many elements are in lst
;; ONE foldr call: every element contributes (+ 1 acc)
;; ---------------------------------------------------------
(define (my-length lst)
  (foldr (lambda (x acc) (+ 1 acc)) 0 lst))

(check-expect (my-length (list 5 6 7)) 3)
(check-expect (my-length empty) 0)

;; ---------------------------------------------------------
;; HW2 — my-reverse : List-of-X -> List-of-X
;; produces lst with its elements in the opposite order
;; ONE foldr call.  Naive idea (foldr cons empty lst) rebuilds the
;; ORIGINAL list — cons puts each element at the FRONT, and foldr
;; processes from the back, so the front element is added last and
;; ends up first.  Fix: append the element at the END of the
;; accumulated result instead.
;; ---------------------------------------------------------
(define (my-reverse lst)
  (foldr (lambda (x acc) (append acc (list x))) empty lst))

(check-expect (my-reverse (list 1 2 3)) (list 3 2 1))
(check-expect (my-reverse (list 1 2 3 4 5)) (list 5 4 3 2 1))

;; ---------------------------------------------------------
;; HW3 — all-even? : List-of-Number -> Boolean
;; produces #true if every element of lst is even
;; foldr + and: acc starts #true; each element must pass even?
;; ---------------------------------------------------------
(define (all-even? lst)
  (foldr (lambda (x acc) (and (even? x) acc)) #true lst))

(check-expect (all-even? (list 2 4 6)) #true)
(check-expect (all-even? (list 2 3 4)) #false)
(check-expect (all-even? empty) #true)

;; ---------------------------------------------------------
;; HW4 — price-lines : List-of-Number -> List-of-String
;; produces one "$X.00" line per price (3 -> "$3.00")
;; map + lambda + number->string
;; ---------------------------------------------------------
(define (price-lines lst)
  (map (lambda (p) (string-append "$" (number->string p) ".00")) lst))

(check-expect (price-lines (list 3 25)) (list "$3.00" "$25.00"))
(check-expect (price-lines empty) empty)

;; ---------------------------------------------------------
;; HW5 — flatten-nested : List-of-List-of-X -> List-of-X
;; concatenates all the inner lists, in order
;; foldr + append: append IS the combine operation
;; ---------------------------------------------------------
(define (flatten-nested lst)
  (foldr append empty lst))

(check-expect (flatten-nested (list (list 1 2) (list 3) empty (list 4 5)))
              (list 1 2 3 4 5))
(check-expect (flatten-nested empty) empty)

;; ---------------------------------------------------------
;; HW6 — tree-height : BT-of-X -> Number  (via abstract-tree)
;; produces the height of the tree (empty tree has height 0)
;; combine: 1 + the taller of the two subtrees
;; ---------------------------------------------------------
(define (tree-height t)
  (abstract-tree 0 (lambda (v l r) (+ 1 (max l r))) t))

(check-expect (tree-height t1) 2)
(check-expect (tree-height t2) 3)
(check-expect (tree-height empty) 0)

;; ---------------------------------------------------------
;; HW7 — tree-map : (X -> Y) BT-of-X -> BT-of-Y  (via abstract-tree)
;; produces a new tree with f applied to every node value
;; combine rebuilds the node around the transformed value
;; ---------------------------------------------------------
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

;; ---------------------------------------------------------
;; HW8 (challenge) — filter-via-foldr : (X -> Boolean) List-of-X -> List-of-X
;; my-filter reimplemented with foldr instead of explicit recursion.
;; The foldr combiner decides per element: keep it (cons it onto the
;; accumulator) or drop it (pass the accumulator through unchanged).
;; ---------------------------------------------------------
(define (filter-via-foldr keep? lst)
  (foldr (lambda (x acc) (if (keep? x) (cons x acc) acc)) empty lst))

(check-expect (filter-via-foldr positive? (list -1 2 -3 4)) (list 2 4))
(check-expect (filter-via-foldr even? (list 1 2 3 4 5 6)) (list 2 4 6))

;; =========================================================
;; CLI PROOF — these values print when the file runs
;; =========================================================
(count-positives (list -1 2 -3 4))        ; expect 2
(sum-of-squares (list 1 2 3))            ; expect 14
(total-string-length (list "a" "bb" "ccc")) ; expect 6
(keep-positives (list -1 2 -3 4))        ; expect (list 2 4)
(my-filter positive? (list -1 2 3))      ; expect (list 2 3)
(tree-product t1)                        ; expect 120
(my-length (list 5 6 7))                 ; expect 3
(my-reverse (list 1 2 3))                ; expect (list 3 2 1)
(all-even? (list 2 4 6))                 ; expect #true
(all-even? (list 2 3 4))                 ; expect #false
(price-lines (list 3 25))                ; expect (list "$3.00" "$25.00")
(flatten-nested (list (list 1 2) (list 3) empty (list 4 5))) ; expect (list 1 2 3 4 5)
(tree-height t1)                         ; expect 2
(tree-height t2)                         ; expect 3
(tree-map sqr t1)                        ; expect squared t1
(tree-map sqr t2)                        ; expect squared t2
(filter-via-foldr positive? (list -1 2 -3 4)) ; expect (list 2 4)
(filter-via-foldr even? (list 1 2 3 4 5 6))   ; expect (list 2 4 6)
