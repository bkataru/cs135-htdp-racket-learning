#reader(lib "htdp-beginner-reader.ss" "lang")((modname sd-solutions) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =========================================================
;; solutions.rkt — ALL assignment solutions for Unit 01
;; (assignments.md problems A1-A7 and B1-B7)
;; Run:  racket solutions.rkt   — every value below prints
;; =========================================================

;; ---------------------------------------------------------
;; Part A — In-class
;; ---------------------------------------------------------

;; ---------- A1. Bare expressions ----------
;; (a) area of a circle with radius 7:
(* 3.14159 7 7)                     ; => 153.93791
;; (b) hypotenuse of a 3-4 right triangle:
(sqrt (+ (sqr 3) (sqr 4)))          ; => 5
;; (c) mean of 12, 18, and 27:
(/ (+ 12 18 27) 3)                  ; => 19
;; (d) tens digit of 1234:
(quotient (remainder 1234 100) 10)  ; => 3
;;    (remainder 1234 100) => 34, then (quotient 34 10) => 3

;; ---------- A2. circle-circumference ----------
;; Signature:   circle-circumference : Number -> Number
;; Purpose:     produces the circumference of a circle: 2 * pi * r
;; Examples:    (circle-circumference 1) ~ 6.28318
;; Template:    (define (circle-circumference r) ...)
(define (circle-circumference r)
  (* 2 3.14159 r))
(check-within (circle-circumference 1) 6.28318 0.001)
(check-within (circle-circumference 2) 12.56636 0.001)

;; ---------- A3. strictly-between? ----------
;; Signature:   strictly-between? : Number Number Number -> Boolean
;; Purpose:     produces #true if x is strictly between lo and hi
;;              (both inequalities exclusive)
;; Examples:    (strictly-between? 15 10 20) => #true
;;              (strictly-between? 10 10 20) => #false
;;              (strictly-between? 20 10 20) => #false
;; Template:    combine the two exclusive comparisons with and
(define (strictly-between? x lo hi)
  (and (< lo x) (< x hi)))
(check-expect (strictly-between? 15 10 20) #true)
(check-expect (strictly-between? 10 10 20) #false)
(check-expect (strictly-between? 20 10 20) #false)

;; ---------- A4. one-or-three-true? ----------
;; Signature:   one-or-three-true? : Boolean Boolean Boolean -> Boolean
;; Purpose:     produces #true if exactly one OR exactly three of the
;;              inputs are #true (odd number of trues)
;; Examples:    (one-or-three-true? #true #false #false) => #true
;;              (one-or-three-true? #true #true #true) => #true
;;              (one-or-three-true? #true #true #false) => #false
;;              (one-or-three-true? #false #false #false) => #false
;; Template:    or of the four "count" cases; each case is an and
(define (one-or-three-true? p q r)
  (or (and p q r)                    ; exactly three trues
      (and p (not q) (not r))        ; exactly one: only p
      (and (not p) q (not r))        ; exactly one: only q
      (and (not p) (not q) r)))      ; exactly one: only r
(check-expect (one-or-three-true? #true #false #false) #true)
(check-expect (one-or-three-true? #true #true #true) #true)
(check-expect (one-or-three-true? #true #true #false) #false)
(check-expect (one-or-three-true? #false #false #false) #false)

;; ---------- A5. cube (full recipe) ----------
;; STEP 1 — Data Definition: the input is a Number, the output is a Number.
;; STEP 2 — Signature:       cube : Number -> Number
;; STEP 3 — Purpose:         produces the cube of x: x * x^2
;; STEP 4 — Examples:        (cube 2) => 8, (cube 3) => 27, (cube -2) => -8
;; STEP 5 — Template:        (define (cube x) ...)
;; STEP 6 — Body + tests:    composition: cube calls sqr
(define (cube x)
  (* x (sqr x)))
(check-expect (cube 2) 8)
(check-expect (cube 3) 27)
(check-expect (cube -2) -8)

;; ---------- A6. sign ----------
;; Signature:   sign : Number -> Symbol
;; Purpose:     produces 'negative, 'zero, or 'positive for a number
;; Examples:    (sign -5) => 'negative, (sign 0) => 'zero, (sign 5) => 'positive
;; Template:    cond with one clause per case, else as catch-all
(define (sign n)
  (cond
    [(< n 0) 'negative]
    [(= n 0) 'zero]
    [else 'positive]))
(check-expect (sign -5) 'negative)
(check-expect (sign 0) 'zero)
(check-expect (sign 5) 'positive)

;; ---------- A7. initials and shout ----------
;; Signature:   initials : String String -> String
;; Purpose:     produces the initials of a first and last name
;; Examples:    (initials "Aaron" "Turner") => "AT"
(define (initials first last)
  (string-append (substring first 0 1) (substring last 0 1)))
(check-expect (initials "Aaron" "Turner") "AT")
(check-expect (initials "Grace" "Hopper") "GH")

;; Signature:   shout : String -> String
;; Purpose:     produces the input with "!!!" appended
;; Examples:    (shout "help") => "help!!!"
(define (shout s)
  (string-append s "!!!"))
(check-expect (shout "help") "help!!!")
(check-expect (shout "no") "no!!!")

;; ---------------------------------------------------------
;; Part B — Homework
;; ---------------------------------------------------------

;; ---------- B1. distance-2d ----------
;; Signature:   distance-2d : Number Number Number Number -> Number
;; Purpose:     produces the Euclidean distance between (x1,y1) and (x2,y2)
;; Examples:    (distance-2d 0 0 3 4) => 5, (distance-2d 1 1 1 1) => 0
;; Trace:
;;   (distance-2d 0 0 3 4)
;; = (sqrt (+ (sqr (- 0 3)) (sqr (- 0 4))))
;; = (sqrt (+ (sqr -3) (sqr -4)))
;; = (sqrt (+ 9 16))
;; = (sqrt 25)
;; = 5
(define (distance-2d x1 y1 x2 y2)
  (sqrt (+ (sqr (- x1 x2)) (sqr (- y1 y2)))))
(check-expect (distance-2d 0 0 3 4) 5)
(check-expect (distance-2d 1 1 1 1) 0)
(check-expect (distance-2d 0 0 5 12) 13)
;; (distance-2d 1 1 2 2) would be (sqrt 2) — irrational, so a check-within
;; case would be the right test for that input:
(check-within (distance-2d 1 1 2 2) 1.41421 0.001)

;; ---------- B2. is-teen? ----------
;; Signature:   is-teen? : Number -> Boolean
;; Purpose:     produces #true if age is between 13 and 19, INCLUSIVE
;; Examples:    (is-teen? 13) => #true, (is-teen? 19) => #true
;;              (is-teen? 12) => #false, (is-teen? 20) => #false
;; Template:    one and: the two inclusive bounds
(define (is-teen? age)
  (and (>= age 13) (<= age 19)))
(check-expect (is-teen? 13) #true)
(check-expect (is-teen? 19) #true)
(check-expect (is-teen? 12) #false)
(check-expect (is-teen? 20) #false)

;; ---------- B3. donut-area (composition) ----------
;; Signature:   circle-area : Number -> Number
;; Purpose:     produces the area of a circle: pi * r^2
(define (circle-area r)
  (* 3.14159 (sqr r)))
;; Signature:   donut-area : Number Number -> Number
;; Purpose:     produces the area of a ring with outer radius R and
;;              inner radius r: outer circle area minus inner circle area
;; Examples:    (donut-area 2 1) => 9.42477, (donut-area 3 0) => 28.27431
;; Template:    call circle-area twice and subtract
(define (donut-area R r)
  (- (circle-area R) (circle-area r)))
(check-within (donut-area 2 1) 9.42477 0.001)
(check-within (donut-area 3 0) 28.27431 0.001)

;; ---------- B4. days-in-month ----------
;; Signature:   days-in-month : Number -> Number
;; Purpose:     produces the number of days in month m (1-12); February
;;              has 28 (no leap years); returns 0 for invalid months
;; Examples:    (days-in-month 1) => 31, (days-in-month 2) => 28,
;;              (days-in-month 4) => 30, (days-in-month 12) => 31
;; Template:    one cond; or-of-= clauses group the same-length months
(define (days-in-month m)
  (cond
    [(or (= m 1) (= m 3) (= m 5) (= m 7) (= m 8) (= m 10) (= m 12)) 31]
    [(or (= m 4) (= m 6) (= m 9) (= m 11)) 30]
    [(= m 2) 28]
    [else 0]))
(check-expect (days-in-month 1) 31)
(check-expect (days-in-month 2) 28)
(check-expect (days-in-month 4) 30)
(check-expect (days-in-month 12) 31)
(check-expect (days-in-month 13) 0)

;; ---------- B5. fizzbuzz-word ----------
;; Signature:   fizzbuzz-word : Number -> String
;; Purpose:     produces "fizzbuzz" if n is divisible by 3 and 5,
;;              "fizz" if divisible by 3, "buzz" if divisible by 5,
;;              otherwise the number itself as a string
;; Examples:    (fizzbuzz-word 15) => "fizzbuzz", (fizzbuzz-word 9) => "fizz",
;;              (fizzbuzz-word 10) => "buzz", (fizzbuzz-word 7) => "7"
;; Template:    cond; the combined case MUST come first (else 15 would
;;              match "fizz" and never reach "fizzbuzz")
;; Trace — why the combined clause must come FIRST:
;;   (fizzbuzz-word 15)
;; = (cond [(and (= 0 (remainder 15 3)) (= 0 (remainder 15 5))) "fizzbuzz"] ...)
;; = (cond [(and #true #true) "fizzbuzz"] ...)
;; = "fizzbuzz"
(define (fizzbuzz-word n)
  (cond
    [(and (= 0 (remainder n 3)) (= 0 (remainder n 5))) "fizzbuzz"]
    [(= 0 (remainder n 3)) "fizz"]
    [(= 0 (remainder n 5)) "buzz"]
    [else (number->string n)]))
(check-expect (fizzbuzz-word 15) "fizzbuzz")
(check-expect (fizzbuzz-word 9) "fizz")
(check-expect (fizzbuzz-word 10) "buzz")
(check-expect (fizzbuzz-word 7) "7")
(check-expect (fizzbuzz-word 30) "fizzbuzz")

;; ---------- B6. vowel? ----------
;; Signature:   vowel? : Character -> Boolean
;; Purpose:     produces #true if ch is a lowercase vowel (a, e, i, o, u);
;;              uppercase letters are out of scope
;; Examples:    (vowel? #\a) => #true, (vowel? #\b) => #false,
;;              (vowel? #\A) => #false
;; Template:    one big or of char=? comparisons — no cond needed
(define (vowel? ch)
  (or (char=? ch #\a)
      (char=? ch #\e)
      (char=? ch #\i)
      (char=? ch #\o)
      (char=? ch #\u)))
(check-expect (vowel? #\a) #true)
(check-expect (vowel? #\e) #true)
(check-expect (vowel? #\b) #false)
(check-expect (vowel? #\A) #false)

;; ---------- B7. username (challenge) ----------
;; Signature:   username : String String -> String
;; Purpose:     produces first-initial (lowercased) + last name (lowercased)
;; Examples:    (username "Aaron" "Turner") => "aturner"
;;              (username "Grace" "Hopper") => "ghopper"
;; Template:    compose substring, string-downcase, string-append
(define (username first last)
  (string-append (string-downcase (substring first 0 1))
                 (string-downcase last)))
(check-expect (username "Aaron" "Turner") "aturner")
(check-expect (username "Grace" "Hopper") "ghopper")

;; ---------- B7 stretch: initials3 ----------
;; Signature:   initials3 : String String String -> String
;; Purpose:     produces the three initials of first, middle, last names
;; Examples:    (initials3 "Alan" "Mathison" "Turing") => "AMT"
(define (initials3 first middle last)
  (string-append (substring first 0 1)
                 (substring middle 0 1)
                 (substring last 0 1)))
(check-expect (initials3 "Alan" "Mathison" "Turing") "AMT")

;; ---------------------------------------------------------
;; CLI proof — every line prints; compare with the comments.
;; ---------------------------------------------------------
(* 3.14159 7 7)                     ; expect 153.93791
(sqrt (+ (sqr 3) (sqr 4)))          ; expect 5
(/ (+ 12 18 27) 3)                  ; expect 19
(quotient (remainder 1234 100) 10)  ; expect 3
(circle-circumference 1)            ; expect 6.28318
(circle-circumference 2)            ; expect 12.56636
(strictly-between? 15 10 20)        ; expect #true
(strictly-between? 10 10 20)        ; expect #false
(one-or-three-true? #true #false #false) ; expect #true
(one-or-three-true? #true #true #false)  ; expect #false
(cube 3)                            ; expect 27
(cube -2)                           ; expect -8
(sign -5)                           ; expect 'negative
(sign 0)                            ; expect 'zero
(sign 5)                            ; expect 'positive
(initials "Aaron" "Turner")         ; expect "AT"
(shout "no")                        ; expect "no!!!"
(distance-2d 0 0 3 4)               ; expect 5
(distance-2d 1 1 1 1)               ; expect 0
(is-teen? 13)                       ; expect #true
(is-teen? 20)                       ; expect #false
(donut-area 2 1)                    ; expect 9.42477
(days-in-month 2)                   ; expect 28
(days-in-month 4)                   ; expect 30
(fizzbuzz-word 15)                  ; expect "fizzbuzz"
(fizzbuzz-word 9)                   ; expect "fizz"
(fizzbuzz-word 10)                  ; expect "buzz"
(fizzbuzz-word 7)                   ; expect "7"
(vowel? #\a)                        ; expect #true
(vowel? #\A)                        ; expect #false
(username "Aaron" "Turner")         ; expect "aturner"
(initials3 "Alan" "Mathison" "Turing") ; expect "AMT"
