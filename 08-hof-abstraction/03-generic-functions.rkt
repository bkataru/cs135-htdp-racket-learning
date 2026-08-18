#reader(lib "htdp-intermediate-lambda-reader.ss" "lang")((modname hof03) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =========================================================
;; 03-generic-functions.rkt — generic functions & abstract trees
;; Pair with 03-generic-functions.md.  Run:  racket 03-generic-functions.rkt
;; Every top-level expression prints its value when the file
;; runs; those printed values are the CLI proof.
;; =========================================================

;; ---------------------------------------------------------
;; Section 1 — the list template, recalled
;; ---------------------------------------------------------
;; Every List-of-X function starts from the same structural template:
;;
;;   (define (lst-fn lst)
;;     (cond
;;       [(empty? lst) ...BASE...]
;;       [else (...COMBINE... (first lst) (lst-fn (rest lst)))]))
;;
;; my-map, my-filter and my-foldr are the three standard ways to fill
;; that template in.  Each one holds the recursion FIXED and takes
;; the changing part as a function parameter.

;; ---------------------------------------------------------
;; Section 2 — my-map, from the template
;; ---------------------------------------------------------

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

;; substitution trace:
;;   (my-map sqr (list 1 2 3))
;; = (cons (sqr 1) (my-map sqr (list 2 3)))
;; = (cons 1 (cons (sqr 2) (my-map sqr (list 3))))
;; = (cons 1 (cons 4 (cons (sqr 3) (my-map sqr empty))))
;; = (cons 1 (cons 4 (cons 9 empty)))
;; = (list 1 4 9)

;; ---------------------------------------------------------
;; Section 3 — my-filter, from the template
;; ---------------------------------------------------------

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

;; substitution trace:
;;   (my-filter positive? (list -1 2 -3))
;; = (my-filter positive? (list 2 -3))      ; -1 fails: drop it
;; = (cons 2 (my-filter positive? (list -3))) ; 2 passes: keep it
;; = (cons 2 (my-filter positive? empty))   ; -3 fails: drop it
;; = (cons 2 empty)
;; = (list 2)

;; ---------------------------------------------------------
;; Section 4 — my-foldr, from the template
;; ---------------------------------------------------------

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

;; substitution trace:
;;   (my-foldr + 0 (list 1 2 3))
;; = (+ 1 (my-foldr + 0 (list 2 3)))
;; = (+ 1 (+ 2 (my-foldr + 0 (list 3))))
;; = (+ 1 (+ 2 (+ 3 (my-foldr + 0 empty))))
;; = (+ 1 (+ 2 (+ 3 0)))
;; = (+ 1 (+ 2 3))
;; = (+ 1 5)
;; = 6

;; ---------------------------------------------------------
;; Section 5 — our versions agree with the built-ins
;; ---------------------------------------------------------
(define lst1 (list 3 1 4 1 5 9 2 6))

(check-expect (equal? (my-map sqr lst1) (map sqr lst1)) #true)
(check-expect (equal? (my-filter even? lst1) (filter even? lst1)) #true)
(check-expect (equal? (my-foldr + 0 lst1) (foldr + 0 lst1)) #true)
(check-expect (equal? (my-foldr cons empty lst1) (foldr cons empty lst1)) #true)
(check-expect (equal? (my-filter (lambda (n) (> n 4)) lst1)
                      (filter (lambda (n) (> n 4)) lst1)) #true)

;; ---------------------------------------------------------
;; Section 6 — parametric data definitions (type variables)
;; ---------------------------------------------------------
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

;; ---------------------------------------------------------
;; Section 7 — the same move on trees: abstract-tree
;; ---------------------------------------------------------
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

;; ---------------------------------------------------------
;; Section 8 — abstract-tree also BUILDS trees: tree-map
;; ---------------------------------------------------------
;; The combine case is not limited to numbers: let it rebuild a node
;; around a transformed value, and abstract-tree becomes tree-map.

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

;; ---------------------------------------------------------
;; Section 9 — gotchas in the wild
;; ---------------------------------------------------------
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

;; ---------------------------------------------------------
;; Section 10 — CLI proof: these values print when the file runs
;; ---------------------------------------------------------
(my-map sqr (list 1 2 3))                  ; expect (list 1 4 9)
(my-map (lambda (x) (* 2 x)) (list 1 2 3)) ; expect (list 2 4 6)
(my-filter positive? (list -1 2 -3 4))     ; expect (list 2 4)
(my-filter even? (list 1 2 3 4 5 6))       ; expect (list 2 4 6)
(my-foldr + 0 (list 1 2 3 4))              ; expect 10
(my-foldr cons empty (list 1 2 3))         ; expect (list 1 2 3)
(equal? (my-map sqr lst1) (map sqr lst1))  ; expect #true
(equal? (my-filter even? lst1) (filter even? lst1)) ; expect #true
(my-map point-x pts2)                      ; expect (list 3 -1)
(tree-sum-v2 t1)                           ; expect 16
(tree-height-v2 t1)                        ; expect 2
(tree-count-nodes t1)                      ; expect 3
(tree-product t1)                          ; expect 120
(tree-all-positive? t1)                    ; expect #true
(tree-sum-v2 t2)                           ; expect 37
(tree-height-v2 t2)                        ; expect 3
(tree-product t2)                          ; expect 15120
(tree-map sqr t2)                          ; expect the squared tree
(tree-sum-v2 (tree-map sqr t2))            ; expect 283
