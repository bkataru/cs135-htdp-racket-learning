#reader(lib "htdp-beginner-reader.ss" "lang")((modname sd-conditionals) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =========================================================
;; 04-conditionals.rkt — if, cond, and symbols as tags
;; Pair with 04-conditionals.md. Run:  racket 04-conditionals.rkt
;; =========================================================

;; ---------------------------------------------------------
;; Section 1 — if: exactly two branches
;; ---------------------------------------------------------
;; Shape: (if <question> <answer-when-true> <answer-when-false>)
;; Exactly ONE question, exactly TWO branches. No more, no less.

(if (> 5 3) "yes" "no")             ; => "yes"
(if (> 3 5) "yes" "no")             ; => "no"

;; The question must be a Boolean-producing expression:
(if (= 2 2) "equal" "not equal")    ; => "equal"

;; abs-val: the classic if function
(define (abs-val x)
  (if (< x 0)
      (- x)
      x))

(abs-val -5)               ; => 5
(abs-val 5)                ; => 5
(abs-val 0)                ; => 0

;; Substitution trace:
;;   (abs-val -5)
;; = (if (< -5 0) (- -5) -5)
;; = (if #true (- -5) -5)   ; question first, then pick ONE branch
;; = (- -5)
;; = 5

(define (bigger x y)
  (if (> x y) x y))
(bigger 3 7)               ; => 7
(bigger 7 3)               ; => 7
(bigger 7 7)               ; => 7

;; NOTE: if evaluates ONLY the chosen branch. The other branch is
;; ignored — that's what makes if control flow, not arithmetic.

;; ---------------------------------------------------------
;; Section 2 — clamp and guard functions (if in the wild)
;; ---------------------------------------------------------

(define (clamp-to-zero x)
  (if (< x 0) 0 x))
(clamp-to-zero -5)         ; => 0
(clamp-to-zero 5)          ; => 5
(clamp-to-zero 0)          ; => 0

(define (safe-divide n d)
  (if (= d 0)
      0
      (/ n d)))
(safe-divide 10 2)         ; => 5
(safe-divide 10 0)         ; => 0    no error — guard caught it

;; Redundant-if anti-pattern: don't write this
(define (pass? score)
  (if (>= score 50) #true #false))
;; (>= score 50) ALREADY produces #true/#false — the if adds nothing!
(pass? 80)                 ; => #true
(pass? 30)                 ; => #false
;; Correct version is just: (define (pass? score) (>= score 50))
;; Spotting redundant ifs is a code-review skill — it means the
;; author didn't realize comparisons already produce Booleans.

;; ---------------------------------------------------------
;; Section 3 — cond: multi-way branching
;; ---------------------------------------------------------
;; Shape: (cond [question answer] [question answer] ... [else answer])
;; Questions are checked top to bottom; the FIRST #true wins.

(define (sign n)
  (cond
    [(< n 0) 'negative]
    [(= n 0) 'zero]
    [else 'positive]))

(sign -5)                  ; => 'negative
(sign 0)                   ; => 'zero
(sign 5)                   ; => 'positive

;; Substitution trace:
;;   (sign 0)
;; = (cond [(< 0 0) 'negative] [(= 0 0) 'zero] [else 'positive])
;; = (cond [#false 'negative] [(= 0 0) 'zero] [else 'positive])
;; = (cond [#false 'negative] [#true 'zero] [else 'positive])
;; = 'zero                  ; first #true question wins

;; else is the catch-all — it ALWAYS matches, so it must be last:
(define (grade score)
  (cond
    [(>= score 90) "A"]
    [(>= score 80) "B"]
    [(>= score 70) "C"]
    [(>= score 60) "D"]
    [else "F"]))

(grade 95)                 ; => "A"
(grade 82)                 ; => "B"
(grade 70)                 ; => "C"
(grade 60)                 ; => "D"
(grade 59)                 ; => "F"

;; Trace for grade — note how the first #true question wins:
;;   (grade 82)
;; = (cond [(>= 82 90) "A"] [(>= 82 80) "B"] ...)
;; = (cond [#false "A"] [#true "B"] ...)
;; = "B"

;; ---------------------------------------------------------
;; Section 4 — clause order matters (bmi-category)
;; ---------------------------------------------------------
;; Ranges must be tested smallest-first (or largest-first consistently).
;; Also: guard the invalid input BEFORE the real ranges.

(define (bmi-category bmi)
  (cond
    [(<= bmi 0) "invalid"]
    [(< bmi 18.5) "underweight"]
    [(< bmi 25) "normal"]
    [(< bmi 30) "overweight"]
    [else "obese"]))

(bmi-category 17)          ; => "underweight"
(bmi-category 22)          ; => "normal"
(bmi-category 27)          ; => "overweight"
(bmi-category 31)          ; => "obese"
(bmi-category 0)           ; => "invalid"   (the guard fires first)
(bmi-category -5)          ; => "invalid"

;; What if we'd tested overweight before normal?
;;   [(< bmi 30) "overweight"] would catch EVERYTHING under 30 —
;;   including normal and underweight people. Order is the logic.

;; ---------------------------------------------------------
;; Section 5 — symbols as tags
;; ---------------------------------------------------------
;; A symbol ('red) is a lightweight, self-describing constant — an
;; enum tag. Symbols print with a quote: 'red. Compare with symbol=?.

(define (traffic-light-action color)
  (cond
    [(symbol=? color 'red) "stop"]
    [(symbol=? color 'yellow) "slow down"]
    [(symbol=? color 'green) "go"]))

(traffic-light-action 'red)     ; => "stop"
(traffic-light-action 'yellow)  ; => "slow down"
(traffic-light-action 'green)   ; => "go"

;; Tag + no else is OK here: the data definition says color is one of
;; the three symbols, so every case is covered. (If a stray symbol
;; arrives, cond errors — which is a FEATURE: it flags bad data.)

(define (season month)
  (cond
    [(or (= month 12) (= month 1) (= month 2)) "winter"]
    [(or (= month 3) (= month 4) (= month 5)) "spring"]
    [(or (= month 6) (= month 7) (= month 8)) "summer"]
    [(or (= month 9) (= month 10) (= month 11)) "fall"]
    [else "invalid"]))

(season 1)                 ; => "winter"
(season 4)                 ; => "spring"
(season 7)                 ; => "summer"
(season 10)                ; => "fall"
(season 13)                ; => "invalid"

;; ---------------------------------------------------------
;; Section 6 — ticket-price: if vs cond style
;; ---------------------------------------------------------
;; Same idea as bmi-category: ordered thresholds, else as the tail.

(define (ticket-price age)
  (cond
    [(< age 5) "free"]
    [(< age 18) "child"]
    [(< age 65) "adult"]
    [else "senior"]))

(ticket-price 3)           ; => "free"
(ticket-price 17)          ; => "child"
(ticket-price 30)          ; => "adult"
(ticket-price 65)          ; => "senior"

;; ---------------------------------------------------------
;; Section 7 — if vs cond: when to use which
;; ---------------------------------------------------------
;; Use if when there are EXACTLY two cases (the answer is "yes/no or
;; this/that"). Use cond when there are 3+ cases — or when the
;; two-branch version would need nested ifs (always use cond then).
;; General rule from HtDP: cond is the default; if is the special case.

;; Nested-if horror show — works, but why?:
(define (sign-with-nested-if n)
  (if (< n 0)
      'negative
      (if (= n 0)
          'zero
          'positive)))
(sign-with-nested-if -5)   ; => 'negative
(sign-with-nested-if 0)    ; => 'zero
(sign-with-nested-if 5)    ; => 'positive
;; Compare readability with the cond version of sign above.
;; The nesting "staircase" is exactly the bug factory cond eliminates.

;; ---------------------------------------------------------
;; Section 8 — tests
;; ---------------------------------------------------------
(check-expect (abs-val -5) 5)
(check-expect (abs-val 5) 5)
(check-expect (abs-val 0) 0)
(check-expect (bigger 3 7) 7)
(check-expect (bigger 7 3) 7)
(check-expect (clamp-to-zero -5) 0)
(check-expect (clamp-to-zero 5) 5)
(check-expect (safe-divide 10 2) 5)
(check-expect (safe-divide 10 0) 0)
(check-expect (pass? 80) #true)
(check-expect (pass? 30) #false)
(check-expect (sign -5) 'negative)
(check-expect (sign 0) 'zero)
(check-expect (sign 5) 'positive)
(check-expect (grade 95) "A")
(check-expect (grade 82) "B")
(check-expect (grade 70) "C")
(check-expect (grade 60) "D")
(check-expect (grade 59) "F")
(check-expect (bmi-category 17) "underweight")
(check-expect (bmi-category 22) "normal")
(check-expect (bmi-category 27) "overweight")
(check-expect (bmi-category 31) "obese")
(check-expect (bmi-category 0) "invalid")
(check-expect (traffic-light-action 'red) "stop")
(check-expect (traffic-light-action 'yellow) "slow down")
(check-expect (traffic-light-action 'green) "go")
(check-expect (season 1) "winter")
(check-expect (season 7) "summer")
(check-expect (season 13) "invalid")
(check-expect (ticket-price 3) "free")
(check-expect (ticket-price 17) "child")
(check-expect (ticket-price 30) "adult")
(check-expect (ticket-price 65) "senior")
(check-expect (sign-with-nested-if 0) 'zero)

;; ---------------------------------------------------------
;; Section 9 — CLI proof
;; ---------------------------------------------------------
(if (> 5 3) "yes" "no")             ; expect "yes"
(abs-val -5)                        ; expect 5
(bigger 3 7)                        ; expect 7
(clamp-to-zero -5)                  ; expect 0
(safe-divide 10 0)                  ; expect 0
(pass? 80)                          ; expect #true
(sign -5)                           ; expect 'negative
(sign 0)                            ; expect 'zero
(sign 5)                            ; expect 'positive
(grade 95)                          ; expect "A"
(grade 82)                          ; expect "B"
(grade 59)                          ; expect "F"
(bmi-category 22)                   ; expect "normal"
(bmi-category 31)                   ; expect "obese"
(bmi-category 0)                    ; expect "invalid"
(traffic-light-action 'red)         ; expect "stop"
(traffic-light-action 'green)       ; expect "go"
(season 1)                          ; expect "winter"
(season 10)                         ; expect "fall"
(ticket-price 3)                    ; expect "free"
(ticket-price 65)                   ; expect "senior"
(sign-with-nested-if 0)             ; expect 'zero
