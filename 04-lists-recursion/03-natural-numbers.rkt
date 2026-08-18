#reader(lib "htdp-beginner-reader.ss" "lang")((modname natural-numbers) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; ============================================================
;; UNIT 04 - 03: NATURAL NUMBERS AS RECURSIVE DATA (BSL)
;; Run: racket 03-natural-numbers.rkt
;; ============================================================

;; ---------- 1. the data definition ----------
;; A Nat is one of:
;; - 0
;; - (add1 Nat)

;; ---------- 2. add1, sub1, zero?: the Nat building blocks ----------
(add1 0)                     ; 1
(add1 (add1 0))              ; 2
(add1 (add1 (add1 0)))       ; 3
(sub1 5)                     ; 4
(zero? 0)                    ; #true
(zero? 3)                    ; #false
(add1 (sub1 5))              ; 5
(sub1 (add1 5))              ; 5

;; ---------- 3. the template, mirroring the Nat data def ----------
(define (nat-template n)
  (cond
    [(zero? n) "base case: the answer for 0"]
    [else "combine n with (nat-template (sub1 n))"]))
(nat-template 0)
(nat-template 5)

;; ---------- 4. factorial: the classic ----------
;; factorial : Nat -> Number
;; produces n! = n * (n-1) * ... * 1, with 0! = 1
(check-expect (factorial 0) 1)
(check-expect (factorial 5) 120)
(define (factorial n)
  (cond
    [(zero? n) 1]
    [else (* n (factorial (sub1 n)))]))
(factorial 0)                ; 1
(factorial 5)                ; 120

;; ---------- 5. sum-to: the triangle numbers ----------
;; sum-to : Nat -> Number
;; produces 1 + 2 + ... + n (and 0 for 0)
(check-expect (sum-to 0) 0)
(check-expect (sum-to 4) 10)
(define (sum-to n)
  (cond
    [(zero? n) 0]
    [else (+ n (sum-to (sub1 n)))]))
(sum-to 0)                   ; 0
(sum-to 4)                   ; 10

;; ---------- 6. pow2: exponentiation by repeated doubling ----------
;; pow2 : Nat -> Number
;; produces 2 to the power n
(check-expect (pow2 0) 1)
(check-expect (pow2 5) 32)
(define (pow2 n)
  (cond
    [(zero? n) 1]
    [else (* 2 (pow2 (sub1 n)))]))
(pow2 0)                     ; 1
(pow2 5)                     ; 32

;; ---------- 7. countdown: Nat -> List-of-numbers ----------
;; base case is empty, because the OUTPUT is a list
(check-expect (countdown 0) empty)
(check-expect (countdown 3) (cons 3 (cons 2 (cons 1 empty))))
(define (countdown n)
  (cond
    [(zero? n) empty]
    [else (cons n (countdown (sub1 n)))]))
(countdown 0)                ; '()
(countdown 3)                ; (cons 3 (cons 2 (cons 1 '())))
(countdown 5)                ; (cons 5 (cons 4 (cons 3 (cons 2 (cons 1 '())))))

;; ---------- 8. count-up: build the list in increasing order ----------
(check-expect (count-up 0) empty)
(check-expect (count-up 4) (cons 1 (cons 2 (cons 3 (cons 4 empty)))))
(define (count-up n)
  (cond
    [(zero? n) empty]
    [else (append (count-up (sub1 n)) (cons n empty))]))
(count-up 0)                 ; '()
(count-up 4)                 ; (cons 1 (cons 2 (cons 3 (cons 4 '()))))

;; ---------- 9. star-string: n copies of "*" ----------
;; star-string : Nat -> String
(check-expect (star-string 0) "")
(check-expect (star-string 4) "****")
(define (star-string n)
  (cond
    [(zero? n) ""]
    [else (string-append "*" (star-string (sub1 n)))]))
(star-string 0)              ; ""
(star-string 4)              ; "****"
(star-string 7)              ; "*******"

;; ---------- 10. rocket-line: a countdown string for liftoff ----------
(check-expect (rocket-line 3) "3... 2... 1... LIFTOFF!")
(define (rocket-line n)
  (cond
    [(zero? n) "LIFTOFF!"]
    [else (string-append (number->string n) "... " (rocket-line (sub1 n)))]))
(rocket-line 0)              ; "LIFTOFF!"
(rocket-line 3)              ; "3... 2... 1... LIFTOFF!"

;; ---------- 11. digit-sum: recursion does NOT need sub1 ----------
;; it only needs the argument to move toward the base case
(check-expect (digit-sum 0) 0)
(check-expect (digit-sum 1234) 10)
(define (digit-sum n)
  (cond
    [(zero? n) 0]
    [else (+ (remainder n 10) (digit-sum (quotient n 10)))]))
(digit-sum 0)                ; 0
(digit-sum 1234)             ; 10
(digit-sum 999)              ; 27
