#reader(lib "htdp-intermediate-lambda-reader.ss" "lang")((modname hof02) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =========================================================
;; 02-foldr.rkt — foldr: the general "combine a list" pattern
;; Pair with 02-foldr.md.  Run:  racket 02-foldr.rkt
;; Every top-level expression prints its value when the file
;; runs; those printed values are the CLI proof.
;; =========================================================

;; ---------------------------------------------------------
;; Section 1 — three recursions with the same skeleton
;; ---------------------------------------------------------

;; my-sum : List-of-Number -> Number
;; produces the sum of the elements
(define (my-sum lst)
  (cond
    [(empty? lst) 0]
    [else (+ (first lst) (my-sum (rest lst)))]))

(check-expect (my-sum (list 1 2 3 4)) 10)

;; my-product : List-of-Number -> Number
;; produces the product of the elements
(define (my-product lst)
  (cond
    [(empty? lst) 1]
    [else (* (first lst) (my-product (rest lst)))]))

(check-expect (my-product (list 2 3 4)) 24)

;; my-strings-concat : List-of-String -> String
;; produces all strings glued together, in order
(define (my-strings-concat lst)
  (cond
    [(empty? lst) ""]
    [else (string-append (first lst) (my-strings-concat (rest lst)))]))

(check-expect (my-strings-concat (list "a" "b" "c")) "abc")

;; The skeleton is the same in all three:
;;   (cond
;;     [(empty? lst) BASE]
;;     [else (COMBINE (first lst) (recursive call on (rest lst)))])
;;
;; Only two things change per function:
;;   BASE    : 0   vs  1   vs  ""
;;   COMBINE : +   vs  *   vs  string-append
;; foldr packages exactly this: (foldr combine base lst).

;; ---------------------------------------------------------
;; Section 2 — foldr: combine and base, both parameterized
;; ---------------------------------------------------------
(foldr + 0 (list 1 2 3 4))                    ; => 10
(foldr * 1 (list 2 3 4))                      ; => 24
(foldr string-append "" (list "a" "b" "c"))   ; => "abc"
(foldr cons empty (list 1 2 3))               ; => (list 1 2 3)  rebuilds the list!

;; the three functions from Section 1, as one-liners:
(define (sum-v2 lst) (foldr + 0 lst))
(define (product-v2 lst) (foldr * 1 lst))
(check-expect (sum-v2 (list 1 2 3 4)) 10)
(check-expect (product-v2 (list 2 3 4)) 24)

;; ---------------------------------------------------------
;; Section 3 — foldr works RIGHT-TO-LEFT
;; ---------------------------------------------------------
;; Definition:
;;   (foldr f base empty) = base
;;   (foldr f base (cons x xs)) = (f x (foldr f base xs))
;;
;; So (foldr f base (list a b c)), i.e. (foldr f base (cons a (cons b (cons c empty)))),
;; unrolls to:
;;
;;          f
;;         / \
;;        a   f
;;           / \
;;          b   f
;;             / \
;;            c  base
;;
;;   (foldr f base (list a b c)) = (f a (f b (f c base)))
;;
;; The FIRST element sits on the OUTSIDE; the result is assembled
;; bottom-up, starting from the empty end.  The combine function is
;; called as (f element result-from-the-right).

;; A non-commutative operation shows the direction clearly:
(foldr - 0 (list 1 2 3))
;; = (- 1 (- 2 (- 3 0)))
;; = (- 1 (- 2 3))
;; = (- 1 -1)
;; = 2

;; Strings show it too.  The combiner's SECOND argument is the
;; accumulated result; here we PREPEND it, which reverses the order:
(foldr (lambda (x acc) (string-append acc x)) "" (list "a" "b" "c"))
;; = (f "a" (f "b" (f "c" "")))
;; = (f "a" (f "b" "c"))
;; = (f "a" "cb")
;; = "cba"

;; ---------------------------------------------------------
;; Section 4 — foldr with lambda: counting and boolean folds
;; ---------------------------------------------------------
;; The lambda takes TWO arguments: the current element and the
;; accumulated result.  Name them (x acc) by convention.

;; count-evens-v3 : List-of-Number -> Number
;; produces how many elements are even, using foldr
(define (count-evens-v3 lst)
  (foldr (lambda (x acc) (if (even? x) (+ 1 acc) acc)) 0 lst))

(check-expect (count-evens-v3 (list 1 2 3 4 5 6)) 3)

;; all-even? : List-of-Number -> Boolean
;; produces #true if every element is even
(define (all-even? lst)
  (foldr (lambda (x acc) (and (even? x) acc)) #true lst))

(check-expect (all-even? (list 2 4 6)) #true)
(check-expect (all-even? (list 2 3 4)) #false)

;; my-length2 : List-of-X -> Number
;; produces how many elements are in lst (one foldr call, no recursion)
(define (my-length2 lst)
  (foldr (lambda (x acc) (+ 1 acc)) 0 lst))

(check-expect (my-length2 (list 5 6 7)) 3)

;; my-max2 : List-of-Number -> Number
;; produces the largest element (assumes lst is non-empty)
(define (my-max2 lst)
  (foldr max (first lst) lst))

(check-expect (my-max2 (list 3 1 4 1 5)) 5)

;; ---------------------------------------------------------
;; Section 5 — folds that BUILD lists
;; ---------------------------------------------------------
;; (foldr cons empty lst) rebuilds the ORIGINAL list:
(foldr cons empty (list 1 2 3))               ; => (list 1 2 3)  still forward!
;; Why?  (cons 1 (cons 2 (cons 3 empty))) is exactly how the input
;; was built.  To reverse, the accumulated result must go FIRST,
;; i.e. PREPENDED to the current element's front... but cons builds
;; with the element first.  The fix: append the single element at
;; the END of the accumulated result.

;; my-reverse2 : List-of-X -> List-of-X
;; produces lst with its elements in the opposite order
(define (my-reverse2 lst)
  (foldr (lambda (x acc) (append acc (list x))) empty lst))

(check-expect (my-reverse2 (list 1 2 3)) (list 3 2 1))

;; flatten-nested : List-of-List-of-X -> List-of-X
;; concatenates all the inner lists, in order
(define (flatten-nested lst)
  (foldr append empty lst))

(check-expect (flatten-nested (list (list 1 2) (list 3) empty (list 4 5)))
              (list 1 2 3 4 5))

;; ---------------------------------------------------------
;; Section 6 — gotchas in the wild
;; ---------------------------------------------------------
;; (1) combiner argument ORDER: (lambda (x acc) ...) — element FIRST,
;;     accumulated result SECOND.  Flip them and non-commutative
;;     operations change their answer (Section 3's "cba" example).
;;
;; (2) BASE must be the identity of COMBINE: + needs 0, * needs 1,
;;     string-append needs "", cons needs empty.
;;     (foldr + 1 (list 1 2 3)) = 7, not 6 — a silent off-by-base.
;;
;; (3) the combiner takes TWO arguments; a unary lambda is an error.
;;
;; (4) foldr folds RIGHT-TO-LEFT; foldl folds LEFT-TO-RIGHT.  Both
;;     call the combiner as (f element accumulated-result), so:
;;       (foldr f base (list a b c)) = (f a (f b (f c base)))
;;       (foldl f base (list a b c)) = (f c (f b (f a base)))
;;     For commutative operations (+ and *) the two agree, which is
;;     why the direction is easy to forget about.  With cons they
;;     differ visibly — foldl + cons even REVERSES the list:
(foldr - 0 (list 1 2 3))                       ; => 2   (folds right)
(foldl - 0 (list 1 2 3))                       ; => 2   (folds left; same answer here by luck)
(foldl cons empty (list 1 2 3))                ; => (list 3 2 1)  reversed!

;; ---------------------------------------------------------
;; Section 7 — CLI proof: these values print when the file runs
;; ---------------------------------------------------------
(my-sum (list 1 2 3 4))                    ; expect 10
(my-product (list 2 3 4))                  ; expect 24
(my-strings-concat (list "a" "b" "c"))     ; expect "abc"
(foldr + 0 (list 1 2 3 4))                 ; expect 10
(foldr * 1 (list 2 3 4))                   ; expect 24
(foldr string-append "" (list "a" "b" "c")) ; expect "abc"
(foldr cons empty (list 1 2 3))            ; expect (list 1 2 3)
(foldr - 0 (list 1 2 3))                   ; expect 2
(foldr (lambda (x acc) (string-append acc x)) "" (list "a" "b" "c")) ; expect "cba"
(count-evens-v3 (list 1 2 3 4 5 6))        ; expect 3
(all-even? (list 2 4 6))                   ; expect #true
(all-even? (list 2 3 4))                   ; expect #false
(my-length2 (list 5 6 7))                  ; expect 3
(my-max2 (list 3 1 4 1 5))                 ; expect 5
(my-reverse2 (list 1 2 3))                 ; expect (list 3 2 1)
(flatten-nested (list (list 1 2) (list 3) empty (list 4 5))) ; expect (list 1 2 3 4 5)
(foldl - 0 (list 1 2 3))                   ; expect 2
(foldl cons empty (list 1 2 3))            ; expect (list 3 2 1)  -- reversed
