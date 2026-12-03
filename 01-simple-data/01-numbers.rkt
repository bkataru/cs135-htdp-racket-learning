#reader(lib "htdp-beginner-reader.ss" "lang")((modname sd-numbers) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =========================================================
;; 01-numbers.rkt: Numbers in BSL
;; Pair with 01-numbers.md. Run:  racket 01-numbers.rkt
;; Every top-level expression below prints its value;
;; those printed values are the proof the file works.
;; =========================================================

;; ---------------------------------------------------------
;; Section 1: The one syntax rule that explains everything
;; ---------------------------------------------------------
;; Everything in Racket is: (thing thing thing ...)
;;   the first thing = WHAT to do, the rest = the INPUTS.
;; There is no "2 + 3"; it is always (+ 2 3).

(+ 1 2)              ; => 3        (+ is the operator, 1 and 2 are inputs)
(* 3 4)              ; => 12
(sqrt 16)            ; => 4
(sqrt 2)             ; => 1.4142135623730951   (inexact, see Section 2)

;; + * - / all accept several arguments:
(+ 1 2 3 4 5)        ; => 15
(* 2 2 2)            ; => 8
(- 10 3)             ; => 7
(- 10)               ; => -10      (one argument to - = negate)
(/ 10 2)             ; => 5
(/ 1 3)              ; => 1/3      (exact fraction! not 0.333...)

;; ---------------------------------------------------------
;; Section 2: Exact vs inexact numbers
;; ---------------------------------------------------------
;; An EXACT number is stored with perfect precision: 3, 1/2, 22/7.
;; An INEXACT number is a floating-point approximation: #i1.4142...
;; SURPRISE: in BSL, decimal literals like 3.0 and 0.5 are read as
;; EXACT rationals! (3.0 is the exact value 3; 0.5 is 1/2.)
;; The #i prefix marks a genuinely inexact value.

3                     ; exact integer
3.0                   ; BSL reads this as the exact value 3. No rounding!
1/2                   ; exact rational, prints as 0.5 (its decimal form)
-7
3.14159               ; exact too: the rational 157/50

;; Proof that decimal literals are exact in this BSL:
(exact? 3.0)          ; => #true    not floating point!
(exact? 0.5)          ; => #true
(exact? 3.14)         ; => #true
(= 0.1 1/10)          ; => #true    same exact value
(+ 0.1 0.2)           ; => 0.3      EXACTLY 0.3, no float drift

;; Exact arithmetic stays exact forever:
(+ 1/2 1/3)           ; => 5/6      exact stays exact
(* 1/2 1/2)           ; => 0.25    (printed as decimal; exact rational 1/4)
(exact->inexact 1/2)  ; => #i0.5    explicit conversion to float
;; (exact->inexact is how you ASK for floating point in BSL)

;; Inexactness enters through operations that can't be exact
;; (irrational results), and once in, it spreads:
(sqrt 2)              ; => #i1.4142135623730951   genuinely inexact
(+ 1/2 (sqrt 2))      ; => #i1.9142135623730951   exact + inexact => inexact

;; Substitution trace for nested arithmetic:
;;   (+ 2 (* 3 4))
;; = (+ 2 12)      ; evaluate the inner expression first
;; = 14
(+ 2 (* 3 4))        ; => 14

;;   (* (+ 1 1) (+ 2 2))
;; = (* 2 4)
;; = 8
(* (+ 1 1) (+ 2 2))  ; => 8

;; ---------------------------------------------------------
;; Section 3: The power tools (sqr sqrt expt abs min max)
;; ---------------------------------------------------------

(sqr 5)              ; => 25       square
(sqrt 25)            ; => 5        square root (exact when possible)
(sqrt 24)            ; => 4.898979485566356   (inexact otherwise)
(expt 2 10)          ; => 1024     exponentiation: 2^10
(expt 3 4)           ; => 81
(abs -7)             ; => 7        absolute value
(min 3 1 4 1 5)      ; => 1        minimum of any number of args
(max 3 1 4 1 5)      ; => 5        maximum of any number of args
(min 4 -2 9 0)       ; => -2

;; ---------------------------------------------------------
;; Section 4: The division family (quotient remainder modulo)
;; ---------------------------------------------------------
;; quotient  : how many times d fits into n, rounding toward 0
;; remainder : what is left over, WITH the sign of n
;; modulo    : what is left over, WITH the sign of d
;; Invariant: n = d * (quotient n d) + (remainder n d)

(quotient 17 5)      ; => 3        5 goes into 17 three times
(remainder 17 5)     ; => 2        ... with 2 left over
(modulo 17 5)        ; => 2        same as remainder when both positive

;; The negative case is where remainder and modulo DIVERGE:
(quotient -17 5)     ; => -3       -3*5 = -15, then -2 left over
(remainder -17 5)    ; => -2       result keeps the sign of n (-17)
(modulo -17 5)       ; => 3        result keeps the sign of d (5): -17 = -4*5 + 3

;; Check the invariant for a couple of pairs:
(= 17 (+ (* 5 (quotient 17 5)) (remainder 17 5)))   ; => #true
(= -17 (+ (* 5 (quotient -17 5)) (remainder -17 5))) ; => #true

;; quotient/remainder are great for digit extraction:
(quotient 123 100)   ; => 1        hundreds digit of 123
(remainder 123 100)  ; => 23       the rest
(quotient (remainder 123 100) 10)  ; => 2    tens digit
(remainder 123 10)   ; => 3        ones digit

;; ---------------------------------------------------------
;; Section 5: From expressions to functions (preview of 03)
;; ---------------------------------------------------------
;; A function packages a computation so you can run it on many inputs.

;; Data: the input is a Number (the radius), the output is a Number (the area).
;; Signature:   circle-area : Number -> Number
;; Purpose:     produces the area of a circle with the given radius: pi * r^2
;; Examples:    (circle-area 1) => 3.14159,  (circle-area 2) => 12.56636
;; Template:    (define (circle-area r) ...)   ; simple data: nothing to take apart
(define (circle-area r)
  (* 3.14159 r r))

;; Signature:   hypotenuse : Number Number -> Number
;; Purpose:     produces the length of the hypotenuse of a right triangle
;;              with legs a and b (Pythagoras: c^2 = a^2 + b^2)
;; Examples:    (hypotenuse 3 4) => 5,  (hypotenuse 5 12) => 13
;; Template:    two independent inputs, no structure: just combine them
(define (hypotenuse a b)
  (sqrt (+ (sqr a) (sqr b))))

;; Signature:   average3 : Number Number Number -> Number
;; Purpose:     produces the mean of three numbers
;; Examples:    (average3 1 2 3) => 2,  (average3 10 20 30) => 20
;; Trace:
;;   (average3 1 2 3)
;; = (/ (+ 1 2 3) 3)
;; = (/ 6 3)
;; = 2
(define (average3 a b c)
  (/ (+ a b c) 3))

;; Signature:   compound-interest : Number Number Number -> Number
;; Purpose:     produces principal * (1 + rate)^years  (rate as a decimal)
;; Examples:    (compound-interest 1000 0.05 2) => 1102.5
(define (compound-interest p rate years)
  (* p (expt (+ 1 rate) years)))

;; Signature:   distance-1d : Number Number -> Number
;; Purpose:     produces the distance between two points on a number line
;; Examples:    (distance-1d 3 10) => 7,  (distance-1d 10 3) => 7
;;              (distance-1d -2 2) => 4
(define (distance-1d x y)
  (abs (- x y)))

;; Signature:   discriminant : Number Number Number -> Number
;; Purpose:     produces b^2 - 4ac for the quadratic formula
;; Examples:    (discriminant 1 -5 6) => 1,  (discriminant 1 0 -4) => 16
(define (discriminant a b c)
  (- (sqr b) (* 4 a c)))

;; Substitution trace for circle-area:
;;   (circle-area 2)
;; = (* 3.14159 2 2)     ; replace the body, plug in r = 2
;; = (* 3.14159 4)
;; = 12.56636

;; Substitution trace for hypotenuse:
;;   (hypotenuse 3 4)
;; = (sqrt (+ (sqr 3) (sqr 4)))
;; = (sqrt (+ 9 16))
;; = (sqrt 25)
;; = 5

;; --- tests (check-expect / check-within) ---
;; Exact results use check-expect; inexact results use check-within.

(check-expect (hypotenuse 3 4) 5)
(check-within (circle-area 2) 12.56636 0.001)
(check-expect (hypotenuse 5 12) 13)
(check-expect (hypotenuse 0 7) 7)
(check-expect (average3 1 2 3) 2)
(check-expect (average3 10 20 30) 20)
(check-expect (average3 -5 0 5) 0)
(check-expect (distance-1d 3 10) 7)
(check-expect (distance-1d 10 3) 7)
(check-expect (distance-1d -2 2) 4)
(check-expect (discriminant 1 -5 6) 1)
(check-expect (discriminant 1 0 -4) 16)
(check-expect (discriminant 2 4 2) 0)
(check-within (circle-area 1) 3.14159 0.001)
(check-within (compound-interest 1000 0.05 2) 1102.5 0.01)

;; ---------------------------------------------------------
;; Section 6: CLI proof, evaluating each function on samples.
;; Every line below prints; compare with the expected value.
;; ---------------------------------------------------------
(circle-area 2)                 ; expect 12.56636
(circle-area 1)                 ; expect 3.14159
(hypotenuse 3 4)                ; expect 5
(hypotenuse 5 12)               ; expect 13
(average3 1 2 3)                ; expect 2
(average3 10 20 30)             ; expect 20
(compound-interest 1000 0.05 2) ; expect 1102.5
(distance-1d 3 10)              ; expect 7
(distance-1d 10 3)              ; expect 7
(discriminant 1 -5 6)           ; expect 1
(discriminant 1 0 -4)           ; expect 16
