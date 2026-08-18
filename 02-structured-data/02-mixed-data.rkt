#reader(lib "htdp-beginner-reader.ss" "lang")((modname mixeddata) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; ============================================================
;; Unit 02, Concept 2: Mixed Data -- "one of" types
;; ============================================================
;; Run this file with:  racket 02-mixed-data.rkt
;; Every top-level expression below prints its value.

;; ------------------------------------------------------------
;; 1. The idea: one value, several possible shapes
;; ------------------------------------------------------------

;; A Shape is one of:
;; - (make-circle Number)      -- a circle; field is the radius
;; - (make-square Number)      -- a square; field is the side length

(define-struct circle (radius))
(define-struct square (side))

(make-circle 2)
(make-square 5)
(circle? (make-circle 2))
(square? (make-circle 2))
(square? (make-square 5))

;; ------------------------------------------------------------
;; 2. Deriving the template from the data definition
;; ------------------------------------------------------------
;; One case in the data definition = one cond clause.
;; The case's type predicate is the clause's question.
;; The case's fields (via selectors) are available in the body.
;;
;;   ;; A Shape is one of:
;;   ;; - (make-circle Number)
;;   ;; - (make-square Number)
;;
;;   (define (shape-fn s)
;;     (cond
;;       [(circle? s) ... (circle-radius s) ...]
;;       [(square? s) ... (square-side s) ...]))
;;
;; Fill in the dots and the function is done. THE DATA DEFINITION
;; DETERMINES THE CODE -- this is the skill being assessed.

(define (shape-area s)
  (cond
    [(circle? s) (* pi (sqr (circle-radius s)))]
    [(square? s) (sqr (square-side s))]))

(shape-area (make-circle 2))
(shape-area (make-square 5))
(check-within (shape-area (make-circle 2)) 12.566 0.01)
(check-expect (shape-area (make-square 5)) 25)

(define (shape-description s)
  (cond
    [(circle? s) (string-append "a circle of radius "
                                (number->string (circle-radius s)))]
    [(square? s) (string-append "a square of side "
                                (number->string (square-side s)))]))
(shape-description (make-circle 2))
(shape-description (make-square 5))
(check-expect (shape-description (make-square 5)) "a square of side 5")

;; ------------------------------------------------------------
;; 3. A three-case union: circle, rect, triangle
;; ------------------------------------------------------------

(define-struct rect (width height))
(define-struct triangle (base height))
;; A Shape3 is one of:
;; - (make-circle Number)          -- radius
;; - (make-rect Number Number)     -- width, height
;; - (make-triangle Number Number) -- base, height

(define (area3 s)
  (cond
    [(circle? s) (* pi (sqr (circle-radius s)))]
    [(rect? s) (* (rect-width s) (rect-height s))]
    [(triangle? s) (/ (* (triangle-base s) (triangle-height s)) 2)]))

(area3 (make-circle 2))
(area3 (make-rect 2 5))
(area3 (make-triangle 3 4))
(check-expect (area3 (make-rect 2 5)) 10)
(check-expect (area3 (make-triangle 3 4)) 6)
(check-within (area3 (make-circle 2)) 12.566 0.01)

;; One union, two functions: same template, different bodies.
;; perimeter3 assumes the triangle is right-angled with base and
;; height as its two legs, so the third side is sqrt(base^2+height^2).
(define (perimeter3 s)
  (cond
    [(circle? s) (* 2 pi (circle-radius s))]
    [(rect? s) (* 2 (+ (rect-width s) (rect-height s)))]
    [(triangle? s) (+ (triangle-base s) (triangle-height s)
                      (sqrt (+ (sqr (triangle-base s)) (sqr (triangle-height s)))))]))
(perimeter3 (make-circle 2))
(perimeter3 (make-rect 2 5))
(perimeter3 (make-triangle 3 4))
(check-within (perimeter3 (make-circle 2)) 12.566 0.01)
(check-expect (perimeter3 (make-rect 2 5)) 14)
(check-expect (perimeter3 (make-triangle 3 4)) 12)

;; ------------------------------------------------------------
;; 4. Built-in type predicates for primitive data
;; ------------------------------------------------------------
;; number?  string?  boolean?  symbol?
;; These play the same role for plain values that X? plays
;; for structs: they are the questions in a mixed-data cond.

(number? 42)
(number? "42")
(string? "hello")
(string? 42)
(boolean? #true)
(boolean? 0)
(symbol? 'red)
(symbol? "red")

;; | predicate | #true for            | #false for              |
;; | number?   | 42, 3.14, 1/2, -7    | "42", 'red, #true       |
;; | string?   | "hi", ""             | 'hi, 42                 |
;; | boolean?  | #true, #false        | 0, "true", 'true        |
;; | symbol?   | 'red, 'green         | "red", 42, #false       |

;; ------------------------------------------------------------
;; 5. Struct-or-primitive: MaybeNumber
;; ------------------------------------------------------------

;; A MaybeNumber is one of:
;; - Number
;; - #false
;; interp. a number, or #false meaning "no number here"

(define (double-if-present mn)
  (cond
    [(number? mn) (* 2 mn)]
    [else mn]))
(double-if-present 5)
(double-if-present #false)
(check-expect (double-if-present 5) 10)
(check-expect (double-if-present #false) #false)

(define (describe-maybe-number mn)
  (cond
    [(number? mn) (string-append "found: " (number->string mn))]
    [else "not found"]))
(describe-maybe-number 7)
(describe-maybe-number #false)
(check-expect (describe-maybe-number 7) "found: 7")
(check-expect (describe-maybe-number #false) "not found")

;; ------------------------------------------------------------
;; 6. SearchResult: same pattern, different meaning
;; ------------------------------------------------------------

;; A SearchResult is one of:
;; - Number     -- index where the value was found
;; - #false     -- value not found
(define (describe-search sr)
  (cond
    [(number? sr) (string-append "found at index " (number->string sr))]
    [else "not found"]))
(describe-search 3)
(describe-search #false)
(check-expect (describe-search 3) "found at index 3")
(check-expect (describe-search #false) "not found")

;; ------------------------------------------------------------
;; 7. Union of symbols: TrafficSignal
;; ------------------------------------------------------------

;; A TrafficSignal is one of:
;; - 'red
;; - 'yellow
;; - 'green

(define (safe-to-go? signal)
  (cond
    [(symbol=? signal 'red) #false]
    [(symbol=? signal 'yellow) #false]
    [(symbol=? signal 'green) #true]))
(safe-to-go? 'red)
(safe-to-go? 'yellow)
(safe-to-go? 'green)
(check-expect (safe-to-go? 'red) #false)
(check-expect (safe-to-go? 'green) #true)

(define (next-signal signal)
  (cond
    [(symbol=? signal 'red) 'green]
    [(symbol=? signal 'green) 'yellow]
    [(symbol=? signal 'yellow) 'red]))
(next-signal 'red)
(next-signal 'green)
(check-expect (next-signal 'red) 'green)
(check-expect (next-signal 'yellow) 'red)

;; ------------------------------------------------------------
;; 8. Zero-field structs: Grade
;; ------------------------------------------------------------

(define-struct excused ())
;; A Grade is one of:
;; - Number            -- a score out of 100
;; - (make-excused)    -- student was excused

(define (grade->points g)
  (cond
    [(number? g) g]
    [(excused? g) 100]))
(grade->points 88)
(grade->points (make-excused))
(check-expect (grade->points 88) 88)
(check-expect (grade->points (make-excused)) 100)

(define (grade->letter g)
  (cond
    [(number? g) (cond
                   [(>= g 90) 'A]
                   [(>= g 80) 'B]
                   [(>= g 70) 'C]
                   [(>= g 60) 'D]
                   [else 'F])]
    [(excused? g) 'EX]))
(grade->letter 88)
(grade->letter 59)
(grade->letter (make-excused))
(check-expect (grade->letter 88) 'B)
(check-expect (grade->letter 59) 'F)
(check-expect (grade->letter (make-excused)) 'EX)

;; ------------------------------------------------------------
;; 9. Symbol + structs: Tender
;; ------------------------------------------------------------

(define-struct card (issuer))
(define-struct check (amount))
;; A Tender is one of:
;; - 'cash
;; - (make-card String)     -- credit card; field is the issuer
;; - (make-check Number)    -- bank check; field is the amount in dollars
;;
;; The cash case is asked with (symbol? t), NOT (symbol=? t 'cash):
;; cond questions run in order, and symbol=? would ERROR on a card or
;; check, because it demands two symbols. Order matters!

(define (tender-summary t)
  (cond
    [(symbol? t) "cash"]
    [(card? t) (string-append "card (" (card-issuer t) ")")]
    [(check? t) (string-append "check for $" (number->string (check-amount t)))]))
(tender-summary 'cash)
(tender-summary (make-card "Visa"))
(tender-summary (make-check 50))
(check-expect (tender-summary 'cash) "cash")
(check-expect (tender-summary (make-card "Visa")) "card (Visa)")
(check-expect (tender-summary (make-check 50)) "check for $50")

(define (tender-value t)
  (cond
    [(symbol? t) 20]
    [(card? t) 100]
    [(check? t) (check-amount t)]))
(tender-value 'cash)
(tender-value (make-card "Visa"))
(tender-value (make-check 50))
(check-expect (tender-value 'cash) 20)
(check-expect (tender-value (make-check 50)) 50)

;; ------------------------------------------------------------
;; 10. Union of structs with different fields: Employee
;; ------------------------------------------------------------

(define-struct manager (name department team-size))
(define-struct worker (name hourly-rate))
;; An Employee is one of:
;; - (make-manager String String Natural)
;;     name, department, size of the team they manage
;; - (make-worker String Number)
;;     name, hourly pay in dollars

(define (employee->string e)
  (cond
    [(manager? e) (string-append (manager-name e) " manages "
                                 (manager-department e) " (team of "
                                 (number->string (manager-team-size e)) ")")]
    [(worker? e) (string-append (worker-name e) " earns $"
                                (number->string (worker-hourly-rate e)) " per hour")]))
(employee->string (make-manager "Ava" "Engineering" 4))
(employee->string (make-worker "Ben" 22))
(check-expect (employee->string (make-worker "Ben" 22)) "Ben earns $22 per hour")

(define (weekly-pay e)
  (cond
    [(manager? e) 2000]
    [(worker? e) (* 40 (worker-hourly-rate e))]))
(weekly-pay (make-manager "Ava" "Engineering" 4))
(weekly-pay (make-worker "Ben" 22))
(check-expect (weekly-pay (make-manager "Ava" "Engineering" 4)) 2000)
(check-expect (weekly-pay (make-worker "Ben" 22)) 880)

;; ------------------------------------------------------------
;; 11. Template derivation, worked out: a 3-case struct-or-primitive
;; ------------------------------------------------------------

(define-struct temperature (celsius location))
(define-struct wind (speed direction))
;; A SensorReading is one of:
;; - (make-temperature Number String)  -- degrees C, location
;; - (make-wind Number String)         -- km/h, compass direction
;; - #false                            -- sensor offline
;;
;; Skeleton -- always write this first:
;;   (define (sensor->string r)
;;     (cond
;;       [(temperature? r) ... (temperature-celsius r) (temperature-location r) ...]
;;       [(wind? r) ... (wind-speed r) (wind-direction r) ...]
;;       [else ...]))          ; the #false case

(define (sensor->string r)
  (cond
    [(temperature? r) (string-append (number->string (temperature-celsius r))
                                     " C at " (temperature-location r))]
    [(wind? r) (string-append (number->string (wind-speed r))
                              " km/h from the " (wind-direction r))]
    [else "sensor offline"]))
(sensor->string (make-temperature 22 "Kitchener"))
(sensor->string (make-wind 30 "north"))
(sensor->string #false)
(check-expect (sensor->string (make-temperature 22 "Kitchener")) "22 C at Kitchener")
(check-expect (sensor->string #false) "sensor offline")
