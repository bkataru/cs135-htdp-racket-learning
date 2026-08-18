#reader(lib "htdp-beginner-abbr-reader.ss" "lang")((modname structural-recursion) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; ============================================================
;; UNIT 04 - 02: STRUCTURAL RECURSION ON LISTS (BSL+)
;; THE core file of the unit. Run: racket 02-structural-recursion.rkt
;; ============================================================

;; ---------- 1. the data definition (a comment, but the foundation) ----------
;; A List-of-numbers is one of:
;; - empty
;; - (cons Number List-of-numbers)

;; ---------- 2. the template, mechanically derived from the data def ----------
(define (lon-template lst)
  (cond
    [(empty? lst) "base case goes here"]
    [else "combine (first lst) with (lon-template (rest lst))"]))
(lon-template empty)
(lon-template (list 1 2 3))

;; ---------- 3. BSL+ unlock: three ways to write the SAME list ----------
(cons 1 (cons 2 (cons 3 empty)))
(list 1 2 3)
'(1 2 3)
(equal? (cons 1 (cons 2 (cons 3 empty))) '(1 2 3))   ; #true

;; ---------- 4. sum: the canonical fold-into-a-number ----------
;; sum : List-of-numbers -> Number
;; produces the sum of all the numbers in lst
(check-expect (sum empty) 0)
(check-expect (sum '(1 2 3)) 6)
(check-expect (sum '(10 -2 4)) 12)
(define (sum lst)
  (cond
    [(empty? lst) 0]
    [else (+ (first lst) (sum (rest lst)))]))
(sum empty)                 ; 0
(sum '(1 2 3))              ; 6
(sum '(10 -2 4))            ; 12

;; ---------- 5. my-length: reimplementing the built-in ----------
;; my-length : List-of-numbers -> Number
;; produces how many elements are in lst
(check-expect (my-length empty) 0)
(check-expect (my-length '(7 8 9 10)) 4)
(define (my-length lst)
  (cond
    [(empty? lst) 0]
    [else (+ 1 (my-length (rest lst)))]))
(my-length empty)           ; 0
(my-length '(7 8 9 10))     ; 4

;; ---------- 6. all-positive?: fold into a Boolean ----------
;; all-positive? : List-of-numbers -> Boolean
;; produces #true if every number in lst is > 0
(check-expect (all-positive? empty) #true)
(check-expect (all-positive? '(1 2 3)) #true)
(check-expect (all-positive? '(1 -2 3)) #false)
(define (all-positive? lst)
  (cond
    [(empty? lst) #true]
    [else (and (positive? (first lst)) (all-positive? (rest lst)))]))
(all-positive? empty)       ; #true
(all-positive? '(1 2 3))    ; #true
(all-positive? '(1 -2 3))   ; #false

;; ---------- 7. double-all: build a NEW list ----------
;; double-all : List-of-numbers -> List-of-numbers
;; produces a list where every element is twice the input's
;; BASE CASE IS empty, NOT 0: the output is a list!
(check-expect (double-all empty) empty)
(check-expect (double-all '(1 2 3)) '(2 4 6))
(define (double-all lst)
  (cond
    [(empty? lst) empty]
    [else (cons (* 2 (first lst)) (double-all (rest lst)))]))
(double-all empty)          ; '()
(double-all '(1 2 3))       ; (list 2 4 6)

;; ---------- 8. product: same shape as sum, different base ----------
;; product : List-of-numbers -> Number
;; produces the product of all the numbers in lst
(check-expect (product empty) 1)
(check-expect (product '(2 3 4)) 24)
(define (product lst)
  (cond
    [(empty? lst) 1]
    [else (* (first lst) (product (rest lst)))]))
(product empty)             ; 1
(product '(2 3 4))          ; 24

;; ---------- 9. sum-of-squares: combine with a fancier operator ----------
;; sum-of-squares : List-of-numbers -> Number
;; produces the sum of the squares of all numbers in lst
(check-expect (sum-of-squares empty) 0)
(check-expect (sum-of-squares '(1 2 3)) 14)
(define (sum-of-squares lst)
  (cond
    [(empty? lst) 0]
    [else (+ (* (first lst) (first lst)) (sum-of-squares (rest lst)))]))
(sum-of-squares empty)      ; 0
(sum-of-squares '(1 2 3))   ; 14

;; ---------- 10. count-evens: a cond INSIDE the recursive case ----------
;; count-evens : List-of-numbers -> Number
;; produces how many elements of lst are even
(check-expect (count-evens empty) 0)
(check-expect (count-evens '(1 2 3 4 5 6)) 3)
(check-expect (count-evens '(1 3 5)) 0)
(define (count-evens lst)
  (cond
    [(empty? lst) 0]
    [else (cond
            [(even? (first lst)) (add1 (count-evens (rest lst)))]
            [else (count-evens (rest lst))])]))
(count-evens empty)         ; 0
(count-evens '(1 2 3 4 5 6)) ; 3
(count-evens '(1 3 5))      ; 0

;; ---------- 11. contains?: or-based search ----------
;; contains? : List-of-numbers Number -> Boolean
;; produces #true if n appears somewhere in lst
(check-expect (contains? '(4 8 15 16 23 42) 16) #true)
(check-expect (contains? '(4 8 15 16 23 42) 7) #false)
(define (contains? lst n)
  (cond
    [(empty? lst) #false]
    [else (or (= (first lst) n) (contains? (rest lst) n))]))
(contains? '(4 8 15 16 23 42) 16)   ; #true
(contains? '(4 8 15 16 23 42) 7)    ; #false

;; ---------- 12. the three template shapes, side by side ----------
(sum '(1 2 3))              ; 6
(all-positive? '(1 2 3))    ; #true
(double-all '(1 2 3))       ; (list 2 4 6)
