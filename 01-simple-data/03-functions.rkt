#reader(lib "htdp-beginner-reader.ss" "lang")((modname sd-functions) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =========================================================
;; 03-functions.rkt — define, Function Composition,
;; and the 6-Step Design Recipe (the course's core method)
;; Pair with 03-functions.md. Run:  racket 03-functions.rkt
;; =========================================================

;; ---------------------------------------------------------
;; Section 1 — define: naming a VALUE
;; ---------------------------------------------------------
;; Two expressions that compute the right answer but can't be reused:
;;   (* 3.14159 2 2)
;;   (sqrt (+ (sqr 3) (sqr 4)))
;; Fine as one-off arithmetic; useless as a program. define fixes this.

(define pi-ish 3.14159)     ; bind the name pi-ish to the value 3.14159
(define gravity 9.8)        ; m/s^2 — a constant worth naming

pi-ish                      ; => 3.14159    using a defined name
(* pi-ish 2)                ; => 6.28318    names plug into expressions
(* 2 pi-ish gravity)        ; => 61.575164  multiple names at once

;; Substitution: the name is REPLACED by its value.
;;   (* pi-ish 2)
;; = (* 3.14159 2)
;; = 6.28318

;; ---------------------------------------------------------
;; Section 2 — define: naming a FUNCTION
;; ---------------------------------------------------------
;; Read (define (double x) (* 2 x)) as:
;;   "to compute (double x), compute (* 2 x)"

(define (double x) (* 2 x))

(double 5)                  ; => 10
(double 21)                 ; => 42
(double -3)                 ; => -6

;; Substitution trace — the parameter x is replaced by the argument:
;;   (double 21)
;; = (* 2 21)
;; = 42

(define (add a b) (+ a b))
(add 3 4)                   ; => 7

(define (square x) (* x x))
(square 5)                  ; => 25
(square -4)                 ; => 16

(define (greet name) (string-append "Hello, " name))
(greet "Aaron")             ; => "Hello, Aaron"

;; ---------------------------------------------------------
;; Section 3 — "zero-argument" things: named values
;; ---------------------------------------------------------
;; (define (pi-approx) 3.14159)   ; works in full Racket...
;; GOTCHA: full Racket allows (define (f) 42) — a function with no
;; parameters. BSL does NOT: the empty-parentheses form is a syntax
;; error ("expected at least one variable after the function name").
;; The idiomatic way to make a constant in BSL is a VALUE definition:

(define pi-approx 3.14159)     ; a named value, not a function
(define greeting "welcome")
(define always-42 42)

pi-approx                   ; => 3.14159   use the name directly
greeting                    ; => "welcome"
always-42                   ; => 42

;; IMPORTANT: a named value is NOT a function — no parentheses!
;;   (pi-approx)   ; ERROR: pi-approx is a number, not a procedure
;; If you catch yourself writing empty parens after a constant,
;; that's a BSL signal: make it a value, not a function.

;; ---------------------------------------------------------
;; Section 4 — functions with several parameters
;; ---------------------------------------------------------

(define (avg3 a b c) (/ (+ a b c) 3))
(avg3 1 2 3)                ; => 2

(define (volume-of-box l w h) (* l w h))
(volume-of-box 2 3 4)       ; => 24

(define (full-name first last) (string-append first " " last))
(full-name "Aaron" "Turner") ; => "Aaron Turner"

(define (is-adult? age) (>= age 18))
(is-adult? 18)              ; => #true
(is-adult? 17)              ; => #false

;; ---------------------------------------------------------
;; Section 5 — function composition
;; ---------------------------------------------------------
;; Functions can call OTHER functions you've defined. This is the
;; heart of programming: build small correct pieces, combine them.

(define (cube x) (* x (square x)))       ; cube calls square
(cube 3)                                ; => 27
(cube 5)                                ; => 125

(define (circle-area r) (* pi-ish (sqr r)))  ; uses the value pi-ish
(circle-area 1)                         ; => 3.14159

(define (fall-distance t) (* 0.5 gravity (sqr t)))  ; 3 pieces at once
(fall-distance 2)                       ; => 19.6

;; A 3-level chain: semi-perimeter calls perimeter:
(define (triangle-perimeter a b c) (+ a b c))
(define (triangle-semi-perimeter a b c)
  (/ (triangle-perimeter a b c) 2))

(triangle-perimeter 3 4 5)      ; => 12
(triangle-semi-perimeter 3 4 5) ; => 6

;; Substitution trace through the chain:
;;   (triangle-semi-perimeter 3 4 5)
;; = (/ (triangle-perimeter 3 4 5) 2)
;; = (/ (+ 3 4 5) 2)
;; = (/ 12 2)
;; = 6

;; ---------------------------------------------------------
;; Section 6 — THE 6-STEP DESIGN RECIPE (core methodology)
;; ---------------------------------------------------------
;; This is the method CS135 grades you on. We do it in full on a
;; trivial function so the discipline is cheap to learn. Steps:

;; 1. DATA DEFINITION — what data describes the problem?
;; 2. SIGNATURE — what types go in, what type comes out?
;; 3. PURPOSE — one sentence: what does it produce?
;; 4. EXAMPLES — check-expects written BEFORE the body exists.
;; 5. TEMPLATE — skeletal shape derived from the data definition.
;; 6. BODY — fill in the template; then test.

;; ---------- Full recipe: rect-perimeter (walked through) ----------

;; STEP 1 — Data Definition:
;;   A Number is a Racket number (exact or inexact).
;;   Inputs: width and height of a rectangle, both Numbers.
;;   Output: a Number (the perimeter).
;;   Example values: 2, 5 (a 2-by-5 rectangle).

;; STEP 2 — Signature:
;;   rect-perimeter : Number Number -> Number

;; STEP 3 — Purpose:
;;   produces the perimeter of a rectangle: 2 * (width + height)

;; STEP 4 — Examples (written FIRST, before the body):
;;   (rect-perimeter 2 5) => 14
;;   (rect-perimeter 1 1) => 4
;;   (rect-perimeter 0 3) => 6

;; STEP 5 — Template (simple data: nothing to take apart, just combine):
;;   (define (rect-perimeter w h) ...)

;; STEP 6 — Body + tests:
(define (rect-perimeter w h) (* 2 (+ w h)))
(check-expect (rect-perimeter 2 5) 14)
(check-expect (rect-perimeter 1 1) 4)
(check-expect (rect-perimeter 0 3) 6)

;; ---------- Full recipe 2: fahrenheit->celsius ----------

;; STEP 1 — Data Definition: input is a Number (degrees F).
;;   Output is a Number (degrees C).
;; STEP 2 — Signature: fahrenheit->celsius : Number -> Number
;; STEP 3 — Purpose: produces degrees Celsius from degrees Fahrenheit
;; STEP 4 — Examples: (fahrenheit->celsius 32) => 0
;;                    (fahrenheit->celsius 212) => 100
;; STEP 5 — Template: (define (fahrenheit->celsius f) ...)
;; STEP 6 — Body + tests (inexact arithmetic => check-within):
(define (fahrenheit->celsius f)
  (* (- f 32) 5/9))
(check-expect (fahrenheit->celsius 32) 0)
(check-expect (fahrenheit->celsius 212) 100)
(check-within (fahrenheit->celsius 98.6) 37 0.001)

;; Substitution trace:
;;   (fahrenheit->celsius 212)
;; = (* (- 212 32) 5/9)
;; = (* 180 5/9)
;; = 100

;; ---------- Full recipe 3: kinetic-energy ----------

;; STEP 1 — Data: mass (kg) and velocity (m/s), both Numbers.
;; STEP 2 — Signature: kinetic-energy : Number Number -> Number
;; STEP 3 — Purpose: produces (1/2) * mass * velocity^2
;; STEP 4 — Examples: (kinetic-energy 2 3) => 9
;; STEP 5 — Template: (define (kinetic-energy m v) ...)
;; STEP 6 — Body + tests:
(define (kinetic-energy m v)
  (* 1/2 m (sqr v)))
(check-expect (kinetic-energy 2 3) 9)
(check-expect (kinetic-energy 1 0) 0)
(check-expect (kinetic-energy 4 1) 2)

;; ---------------------------------------------------------
;; Section 7 — check-expect and check-within, in practice
;; ---------------------------------------------------------
;; check-expect  : exact match. Use for exact results.
;; check-within  : within a tolerance. Use for inexact results.

(define (celsius->fahrenheit c) (+ 32 (* c 9/5)))
(check-expect (celsius->fahrenheit 0) 32)
(check-expect (celsius->fahrenheit 100) 212)
(check-within (celsius->fahrenheit 37) 98.6 0.5)

;; Why not check-expect on floats? Try to predict the problem:
;;   (check-expect (sqrt 2) 1.4142135623730951)
;; Floating point can differ in the last digits — check-within is honest
;; about "close enough".

;; ---------------------------------------------------------
;; Section 8 — CLI proof
;; ---------------------------------------------------------
(double 21)                     ; expect 42
(square -4)                     ; expect 16
(add 3 4)                       ; expect 7
(greet "Aaron")                 ; expect "Hello, Aaron"
pi-approx                       ; expect 3.14159
greeting                        ; expect "welcome"
always-42                       ; expect 42
(avg3 1 2 3)                    ; expect 2
(rect-perimeter 2 5)            ; expect 14
(volume-of-box 2 3 4)           ; expect 24
(full-name "Aaron" "Turner")    ; expect "Aaron Turner"
(is-adult? 18)                  ; expect #true
(is-adult? 17)                  ; expect #false
(cube 3)                        ; expect 27
(fall-distance 2)               ; expect 19.6
(triangle-perimeter 3 4 5)      ; expect 12
(triangle-semi-perimeter 3 4 5) ; expect 6
(fahrenheit->celsius 212)       ; expect 100
(kinetic-energy 2 3)            ; expect 9
(celsius->fahrenheit 100)       ; expect 212
