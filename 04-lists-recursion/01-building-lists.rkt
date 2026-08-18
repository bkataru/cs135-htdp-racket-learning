#reader(lib "htdp-beginner-reader.ss" "lang")((modname building-lists) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; ============================================================
;; UNIT 04 - 01: BUILDING AND TAKING APART LISTS (BSL)
;; Run:  racket 01-building-lists.rkt
;; Every top-level expression prints. Match the printed values
;; against the comments; they are the CLI proof.
;; ============================================================

;; ---------- 1. empty: the list with zero elements ----------
empty                            ; prints '()
(empty? empty)                   ; #true
(cons? empty)                    ; #false

;; ---------- 2. cons: glue ONE value onto the FRONT ----------
(cons 1 empty)                   ; (list 1)
(cons "milk" empty)              ; (list "milk")
(cons #true empty)               ; (list #true)

;; ---------- 3. nested cons: build longer lists ----------
(cons 1 (cons 2 empty))          ; (list 1 2)
(cons 1 (cons 2 (cons 3 empty)))
(cons 1 (cons 2 (cons 3 (cons 4 (cons 5 empty)))))

;; ---------- 4. give lists names ----------
(define ages (cons 18 (cons 19 (cons 21 empty))))
ages
(define days (cons "Mon" (cons "Tue" (cons "Wed" empty))))
days
(define one-two-three (cons 1 (cons 2 (cons 3 empty))))
one-two-three

;; ---------- 5. first: the FRONT element ----------
(first one-two-three)            ; 1
(first (cons 42 empty))          ; 42

;; ---------- 6. rest: everything EXCEPT the front ----------
(rest one-two-three)             ; (list 2 3)
(rest (rest one-two-three))      ; (list 3)
(rest (rest (rest one-two-three)))  ; '()

;; ---------- 7. chain first and rest to reach deep elements ----------
(first (rest one-two-three))          ; 2
(first (rest (rest one-two-three)))   ; 3

;; ---------- 8. helpers built from first/rest (no recursion yet) ----------
(define (my-second lst) (first (rest lst)))
(define (my-third lst) (first (rest (rest lst))))
(my-second one-two-three)        ; 2
(my-third one-two-three)         ; 3
(define (first-two lst) (list (first lst) (my-second lst)))
(first-two one-two-three)        ; (list 1 2)

;; ---------- 9. predicates: empty? and cons? ----------
(empty? one-two-three)                    ; #false
(cons? one-two-three)                     ; #true
(empty? (rest (rest (rest one-two-three))))  ; #true
(cons? (rest (rest (rest one-two-three))))   ; #false

;; ---------- 10. length ----------
(length empty)                   ; 0
(length one-two-three)           ; 3
(length days)                    ; 3

;; ---------- 11. append: two lists become one ----------
(append one-two-three (list 4 5))
(define vowels (list "a" "e" "i"))
(define consonants (list "b" "c" "d"))
(append vowels consonants)       ; (list "a" "e" "i" "b" "c" "d")
(append empty one-two-three)     ; (list 1 2 3)
(append one-two-three empty)     ; (list 1 2 3)

;; ---------- 12. reverse ----------
(reverse one-two-three)          ; (list 3 2 1)
(reverse (list "a" "b" "c" "d")) ; (list "d" "c" "b" "a")

;; ---------- 13. member?: is a value in the list? ----------
(member? 2 one-two-three)        ; #true
(member? 9 one-two-three)        ; #false
(member? "Mon" days)             ; #true
(member? "Sat" days)             ; #false

;; ---------- 14. list-ref: index, counting from 0 ----------
(list-ref one-two-three 0)       ; 1
(list-ref one-two-three 2)       ; 3
(define nums (list 4 8 15 16 23 42))
(list-ref nums 0)                ; 4
(list-ref nums 5)                ; 42

;; ---------- 15. (list ...) is shorthand for nested cons ----------
;; NOTE: the even shorter quote form '(1 2 3) needs BSL+;
;; it is verified in 02-structural-recursion.rkt.
(list 1 2 3)                     ; (list 1 2 3)
(equal? (list 1 2 3) one-two-three)  ; #true

;; ---------- 16. a list can hold lists ----------
(list (list 1 2) (list 3 4 5))   ; (list (list 1 2) (list 3 4 5))
(first (list (list 1 2) (list 3 4 5)))  ; (list 1 2)
(length (list (list 1 2) (list 3 4 5))) ; 2

;; ---------- 17. exercise: build the same list three ways ----------
;; (the quote way is shown in 02 once BSL+ is unlocked)
(define squares-a (cons 1 (cons 4 (cons 9 (cons 16 (cons 25 empty))))))
(define squares-b (list 1 4 9 16 25))
squares-a
squares-b
(check-expect squares-a squares-b)

;; ---------- 18. exercise: bare expressions on a defined list ----------
(define lst (list 4 8 15 16 23 42))
(first lst)                      ; 4
(my-third lst)                   ; 15
(rest lst)                       ; (list 8 15 16 23 42)
(empty? lst)                     ; #false
(reverse lst)                    ; (list 42 23 16 15 8 4)
(member? 7 lst)                  ; #false
(list-ref lst 3)                 ; 16

;; ---------- 19. last element: two idioms ----------
(define payroll (list 18 19 21 25 30))
(list-ref payroll (- (length payroll) 1))  ; 30
(first (reverse payroll))                   ; 30
