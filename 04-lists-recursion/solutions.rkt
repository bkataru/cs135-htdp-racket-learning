#reader(lib "htdp-beginner-abbr-reader.ss" "lang")((modname assignment-solutions) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; ============================================================
;; UNIT 04 - SOLUTIONS for assignments.md (BSL+)
;; Every problem from assignments.md, solved and verified.
;; Run: racket solutions.rkt
;; ============================================================

;; ==================== IN-CLASS ====================

;; ---------- 1. build the same list three ways ----------
;; (list 1 4 9 16 25): nested cons, (list ...), and '( ... )
(define squares-cons (cons 1 (cons 4 (cons 9 (cons 16 (cons 25 empty))))))
(define squares-list (list 1 4 9 16 25))
(define squares-quote '(1 4 9 16 25))
(check-expect squares-cons squares-list)
(check-expect squares-cons squares-quote)
squares-cons
squares-list
squares-quote

;; ---------- 2a. last-element via list-ref and length ----------
;; last-element : List-of-numbers -> Number
;; produces the last element of lst (requires: lst is nonempty)
(check-expect (last-element '(7 14 21 28)) 28)
(define (last-element lst)
  (list-ref lst (- (length lst) 1)))
(last-element '(7 14 21 28))     ; 28

;; ---------- 2b. last element by hand: nested first/rest ----------
(define lst4 '(7 14 21 28))
(first (rest (rest (rest lst4))))  ; 28

;; ---------- 3. my-length: reimplement the built-in ----------
;; my-length : List-of-numbers -> Number
(check-expect (my-length empty) 0)
(check-expect (my-length '(9 8 7 6)) 4)
(define (my-length lst)
  (cond
    [(empty? lst) 0]
    [else (+ 1 (my-length (rest lst)))]))
(my-length empty)                ; 0
(my-length '(9 8 7 6))           ; 4

;; ---------- 4. product ----------
;; product : List-of-numbers -> Number
;; produces the product of all numbers in lst
(check-expect (product empty) 1)
(check-expect (product '(2 3 4)) 24)
(define (product lst)
  (cond
    [(empty? lst) 1]
    [else (* (first lst) (product (rest lst)))]))
(product empty)                  ; 1
(product '(2 3 4))               ; 24

;; ---------- 5. all-positive? ----------
;; all-positive? : List-of-numbers -> Boolean
(check-expect (all-positive? '(1 2 3)) #true)
(check-expect (all-positive? '(1 -2 3)) #false)
(define (all-positive? lst)
  (cond
    [(empty? lst) #true]
    [else (and (positive? (first lst)) (all-positive? (rest lst)))]))
(all-positive? '(1 2 3))         ; #true
(all-positive? '(1 -2 3))        ; #false

;; ==================== HOMEWORK ====================

;; ---------- 6. count-evens ----------
;; count-evens : List-of-numbers -> Number
;; produces how many elements of lst are even
(check-expect (count-evens empty) 0)
(check-expect (count-evens '(1 2 3 4 5 6)) 3)
(check-expect (count-evens '(2 4 6)) 3)
(define (count-evens lst)
  (cond
    [(empty? lst) 0]
    [else (cond
            [(even? (first lst)) (add1 (count-evens (rest lst)))]
            [else (count-evens (rest lst))])]))
(count-evens empty)              ; 0
(count-evens '(1 2 3 4 5 6))     ; 3
(count-evens '(2 4 6))           ; 3

;; ---------- 7. my-max ----------
;; my-max : List-of-numbers -> Number
;; produces the largest number in lst (requires: lst is nonempty)
(check-expect (my-max '(3 1 4 1 5 9 2 6)) 9)
(check-expect (my-max '(7)) 7)
(define (my-max lst)
  (cond
    [(empty? (rest lst)) (first lst)]
    [else (max (first lst) (my-max (rest lst)))]))
(my-max '(3 1 4 1 5 9 2 6))      ; 9
(my-max '(7))                    ; 7

;; ---------- 8. contains? ----------
;; contains? : List-of-numbers Number -> Boolean
;; produces #true if n appears in lst
(check-expect (contains? '(4 8 15 16 23 42) 16) #true)
(check-expect (contains? '(4 8 15 16 23 42) 7) #false)
(define (contains? lst n)
  (cond
    [(empty? lst) #false]
    [else (or (= (first lst) n) (contains? (rest lst) n))]))
(contains? '(4 8 15 16 23 42) 16)  ; #true
(contains? '(4 8 15 16 23 42) 7)   ; #false

;; ---------- 9. all-caps ----------
;; all-caps : List-of-strings -> List-of-strings
;; produces a list with every string uppercased
(check-expect (all-caps empty) empty)
(check-expect (all-caps '("hi" "there")) '("HI" "THERE"))
(define (all-caps lst)
  (cond
    [(empty? lst) empty]
    [else (cons (string-upcase (first lst)) (all-caps (rest lst)))]))
(all-caps empty)                 ; '()
(all-caps '("hi" "there"))       ; (list "HI" "THERE")

;; ---------- 10. my-append ----------
;; my-append : List-of-numbers List-of-numbers -> List-of-numbers
;; produces lst1 followed by lst2
;; recurse on the FIRST list; base case returns the SECOND list
(check-expect (my-append empty empty) empty)
(check-expect (my-append '(1 2) '(3 4)) '(1 2 3 4))
(define (my-append lst1 lst2)
  (cond
    [(empty? lst1) lst2]
    [else (cons (first lst1) (my-append (rest lst1) lst2))]))
(my-append empty empty)          ; '()
(my-append '(1 2) '(3 4))        ; (list 1 2 3 4)

;; ---------- 11. my-reverse ----------
;; my-reverse : List-of-numbers -> List-of-numbers
;; produces lst with its elements in the opposite order
(check-expect (my-reverse empty) empty)
(check-expect (my-reverse '(1 2 3 4)) '(4 3 2 1))
(define (my-reverse lst)
  (cond
    [(empty? lst) empty]
    [else (append (my-reverse (rest lst)) (list (first lst)))]))
(my-reverse empty)               ; '()
(my-reverse '(1 2 3 4))          ; (list 4 3 2 1)

;; ---------- 12. zip-sum ----------
;; zip-sum : List-of-numbers List-of-numbers -> List-of-numbers
;; produces the pairwise sums (requires: both lists have equal length)
(check-expect (zip-sum empty empty) empty)
(check-expect (zip-sum '(1 2 3) '(10 20 30)) '(11 22 33))
(define (zip-sum lst1 lst2)
  (cond
    [(empty? lst1) empty]
    [else (cons (+ (first lst1) (first lst2))
                (zip-sum (rest lst1) (rest lst2)))]))
(zip-sum empty empty)            ; '()
(zip-sum '(1 2 3) '(10 20 30))   ; (list 11 22 33)

;; ---------- 13. running-sum ----------
;; running-sum : List-of-numbers -> List-of-numbers
;; produces the running totals: (list 1 2 3 4) -> (list 1 3 6 10)
;; the helper threads the running total down the recursion
;; running-sum-acc : List-of-numbers Number -> List-of-numbers
(check-expect (running-sum empty) empty)
(check-expect (running-sum '(1 2 3 4)) '(1 3 6 10))
(define (running-sum-acc lst total)
  (cond
    [(empty? lst) empty]
    [else (cons (+ total (first lst))
                (running-sum-acc (rest lst) (+ total (first lst))))]))
(define (running-sum lst)
  (running-sum-acc lst 0))
(running-sum empty)              ; '()
(running-sum '(1 2 3 4))         ; (list 1 3 6 10)

;; ---------- 14. longest-string ----------
;; longest-string : List-of-strings -> String
;; produces the longest string in lst (requires: lst is nonempty;
;; ties are broken in favor of the earlier string)
(check-expect (longest-string '("cat" "hippopotamus" "dog")) "hippopotamus")
(check-expect (longest-string '("a")) "a")
(define (longest-string lst)
  (cond
    [(empty? (rest lst)) (first lst)]
    [else (cond
            [(> (string-length (first lst))
                (string-length (longest-string (rest lst))))
             (first lst)]
            [else (longest-string (rest lst))])]))
(longest-string '("cat" "hippopotamus" "dog"))  ; "hippopotamus"
(longest-string '("a"))          ; "a"
