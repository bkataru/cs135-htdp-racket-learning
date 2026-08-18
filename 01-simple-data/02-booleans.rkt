#reader(lib "htdp-beginner-reader.ss" "lang")((modname sd-booleans) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =========================================================
;; 02-booleans.rkt: Booleans and Comparisons in BSL
;; Pair with 02-booleans.md. Run:  racket 02-booleans.rkt
;; =========================================================

;; ---------------------------------------------------------
;; Section 1: The two Boolean values
;; ---------------------------------------------------------
;; A Boolean is a value that is either #true or #false.
;; #t and #f are shorthand (they are the SAME values).

#true                 ; the one true value
#false                ; the one false value
#t                    ; shorthand for #true (same value, same printing)
#f                    ; shorthand for #false

;; ---------------------------------------------------------
;; Section 2: Comparisons: < > <= >= =
;; ---------------------------------------------------------

(< 3 5)               ; => #true
(> 3 5)               ; => #false
(<= 5 5)              ; => #true
(>= 5 5)              ; => #true
(= 3 3)               ; => #true    numeric equality ONLY
(= 3 3.0)             ; => #true    3.0 is the exact value 3 in BSL
(= 3 4)               ; => #false

;; = is NOT limited to two arguments; it chains:
(= 4 4 4)             ; => #true    all equal
(< 1 2 3)             ; => #true    chained: 1<2 AND 2<3
(< 1 3 2)             ; => #false

;; ---------------------------------------------------------
;; Section 3: equal? vs =
;; ---------------------------------------------------------
;; =  works on NUMBERS ONLY (and compares by value).
;; equal? works on ANY data (and for numbers, does the same thing).

(equal? 3 3)          ; => #true    same as (= 3 3) for numbers
(equal? 3 3.0)        ; => #true    both are the exact value 3 in BSL
(equal? "cat" "cat")  ; => #true    works on strings
(equal? #true #true)  ; => #true    works on booleans
(equal? 'a 'a)        ; => #true    works on symbols

;; The classic mistake: using = on non-numbers is an ERROR, not #false:
;; (= "cat" "cat")   ; ERROR: = expects numbers!

;; ---------------------------------------------------------
;; Section 4: and / or / not
;; ---------------------------------------------------------
;; and: #true only if EVERY input is #true
;; or : #true if ANY input is #true
;; not: flips the value

(and #true #true)     ; => #true
(and #true #false)    ; => #false
(or #false #true)     ; => #true
(or #false #false)    ; => #false
(not #true)           ; => #false
(not #false)          ; => #true

;; and/or take any number of arguments:
(and (> 5 3) (< 5 10) (even? 4))   ; => #true
(or (= 1 2) (= 1 3) (= 1 1))       ; => #true

;; Substitution traces:
;;   (and (> 5 3) (< 5 10) (even? 4))
;; = (and #true #true #true)
;; = #true
(and (> 5 3) (< 5 10) (even? 4))   ; => #true

;;   (not (and #true #false))
;; = (not #false)
;; = #true
(not (and #true #false))           ; => #true

;; Truth table for and/or (memorize the two-row summary):
;;   (and #true  x)  = x        (and #false x) = #false
;;   (or  #false x)  = x        (or  #true  x) = #true

;; ---------------------------------------------------------
;; Section 5: Predicates (functions that answer yes/no)
;; ---------------------------------------------------------
;; A predicate is a function whose result is a Boolean. Many are built in.
;; Naming convention: predicates end in "?".

(zero? 0)             ; => #true
(zero? 5)             ; => #false
(positive? 5)         ; => #true
(positive? -5)        ; => #false
(negative? -5)        ; => #true
(even? 4)             ; => #true
(even? 7)             ; => #false
(odd? 4)              ; => #false
(odd? 7)              ; => #true

;; Type predicates: the "is this value a ...?" family
(number? 3)           ; => #true
(number? "three")     ; => #false
(boolean? #true)      ; => #true
(boolean? 3)          ; => #false
(string? "hi")        ; => #true
(string? 'hi)         ; => #false
(symbol? 'hi)         ; => #true
(symbol? "hi")        ; => #false

;; ---------------------------------------------------------
;; Section 6: Composing it all (boolean functions)
;; ---------------------------------------------------------

;; in-range? : Number Number Number -> Boolean
;; produces #true if x is between lo and hi, inclusive
;; Examples:    (in-range? 15 10 20) => #true
;;              (in-range? 10 10 20) => #true   (inclusive at lo)
;;              (in-range? 9 10 20)  => #false
;; Template:    simple data: combine the two comparisons with and
(define (in-range? x lo hi)
  (and (<= lo x) (<= x hi)))

;; leap-year? : Number -> Boolean
;; produces #true if y is a leap year: divisible by 4, except centuries,
;; unless also divisible by 400
;; Examples:    (leap-year? 2024) => #true
;;              (leap-year? 2023) => #false
;;              (leap-year? 2000) => #true   (century, but /400)
;;              (leap-year? 1900) => #false  (century, not /400)
(define (leap-year? y)
  (and (= 0 (remainder y 4))
       (or (not (= 0 (remainder y 100)))
           (= 0 (remainder y 400)))))

;; right-triangle? : Number Number Number -> Boolean
;; produces #true if a^2 + b^2 = c^2, given c is the longest side
;; Examples:    (right-triangle? 3 4 5) => #true
;;              (right-triangle? 2 2 3) => #false
(define (right-triangle? a b c)
  (= (+ (sqr a) (sqr b)) (sqr c)))

;; all-same-sign? : Number Number Number -> Boolean
;; produces #true if all three inputs are positive, or all three are negative
;; Examples:    (all-same-sign? 1 2 3) => #true
;;              (all-same-sign? -1 -2 -3) => #true
;;              (all-same-sign? 1 -2 3) => #false
;;              (all-same-sign? 0 1 2) => #false  (zero is neither sign)
(define (all-same-sign? a b c)
  (or (and (positive? a) (positive? b) (positive? c))
      (and (negative? a) (negative? b) (negative? c))))

;; is-close? : Number Number Number -> Boolean
;; produces #true if |a - b| is less than the given tolerance
;; Examples:    (is-close? 3.14 3.14159 0.01) => #true
;;              (is-close? 3.14 3.14159 0.0001) => #false
(define (is-close? a b tol)
  (< (abs (- a b)) tol))

;; xor : Boolean Boolean -> Boolean
;; produces #true if exactly one input is #true
;; Examples:    (xor #true #false) => #true
;;              (xor #true #true) => #false
;;              (xor #false #false) => #false
;; (BSL has no built-in xor; build it from and/or/not)
(define (xor p q)
  (or (and p (not q))
      (and (not p) q)))

;; Substitution trace for in-range?:
;;   (in-range? 15 10 20)
;; = (and (<= 10 15) (<= 15 20))
;; = (and #true #true)
;; = #true

;; Substitution trace for xor:
;;   (xor #true #false)
;; = (or (and #true (not #false)) (and (not #true) #false))
;; = (or (and #true #true) (and #false #false))
;; = (or #true #false)
;; = #true

;; --- tests ---
(check-expect (in-range? 15 10 20) #true)
(check-expect (in-range? 10 10 20) #true)    ; inclusive at lo
(check-expect (in-range? 20 10 20) #true)    ; inclusive at hi
(check-expect (in-range? 9 10 20) #false)
(check-expect (in-range? 21 10 20) #false)
(check-expect (leap-year? 2024) #true)
(check-expect (leap-year? 2023) #false)
(check-expect (leap-year? 2000) #true)       ; century, but divisible by 400
(check-expect (leap-year? 1900) #false)      ; century, not divisible by 400
(check-expect (right-triangle? 3 4 5) #true)
(check-expect (right-triangle? 5 12 13) #true)
(check-expect (right-triangle? 2 2 3) #false)
(check-expect (all-same-sign? 1 2 3) #true)
(check-expect (all-same-sign? -1 -2 -3) #true)
(check-expect (all-same-sign? 1 -2 3) #false)
(check-expect (all-same-sign? 0 1 2) #false) ; zero is neither sign
(check-expect (is-close? 3.14 3.14159 0.01) #true)
(check-expect (is-close? 3.14 3.14159 0.0001) #false)
(check-expect (xor #true #false) #true)
(check-expect (xor #false #true) #true)
(check-expect (xor #true #true) #false)
(check-expect (xor #false #false) #false)

;; ---------------------------------------------------------
;; Section 7: CLI proof
;; ---------------------------------------------------------
(in-range? 15 10 20)            ; expect #true
(in-range? 9 10 20)             ; expect #false
(leap-year? 2024)               ; expect #true
(leap-year? 2000)               ; expect #true
(leap-year? 1900)               ; expect #false
(right-triangle? 3 4 5)         ; expect #true
(right-triangle? 2 2 3)         ; expect #false
(all-same-sign? -1 -2 -3)       ; expect #true
(all-same-sign? 1 -2 3)         ; expect #false
(is-close? 3.14 3.14159 0.01)   ; expect #true
(is-close? 3.14 3.14159 0.0001) ; expect #false
(xor #true #false)              ; expect #true
(xor #true #true)               ; expect #false
