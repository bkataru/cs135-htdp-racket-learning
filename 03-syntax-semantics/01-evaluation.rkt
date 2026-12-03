#reader(lib "htdp-beginner-reader.ss" "lang")((modname syntax-evaluation) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =====================================================================
;; Unit 03, File 01: Evaluation: prefix notation and substitution
;; Language level: Beginning Student (BSL)
;; Run with: racket 01-evaluation.rkt
;;
;; Every top-level expression below prints its value. Before you run the
;; file, PREDICT each printed value by hand. That prediction habit is
;; the most important skill in this whole course.
;; =====================================================================

;; ---------------------------------------------------------------
;; 1. The one rule: everything is (operator operand operand ...)
;; ---------------------------------------------------------------
;; Infix languages write 2 + 3. BSL writes (+ 2 3): the operator comes
;; FIRST, the operands after, all inside one pair of parentheses.

(+ 1 2)                ; 1 + 2
(* 3 4)                ; 3 * 4
(- 10 3)               ; 10 - 3
(/ 10 2)               ; 10 / 2
(sqrt 16)              ; square root is a function like any other
(sqrt 2)               ; inexact result, which is fine

;; ---------------------------------------------------------------
;; 2. One operator, any number of operands
;; ---------------------------------------------------------------
(+ 1 2 3 4 5)          ; five operands at once
(* 2 2 2)              ; three operands
(- 10)                 ; one operand: negate
(/ 1 3)                ; exact fraction 1/3, NOT 0.333...
(+ 1/2 1/3)            ; exact rational arithmetic stays exact

;; ---------------------------------------------------------------
;; 3. No operator precedence: the parentheses ARE the precedence
;; ---------------------------------------------------------------
;; In infix, "2 + 3 * 4" is ambiguous: (2+3)*4 or 2+(3*4)?
;; In BSL you write the grouping you mean, explicitly. There is no
;; "order of operations" rule to memorize because there is no ambiguity.
(+ 2 (* 3 4))          ; 2 + (3 * 4)
(* (+ 2 3) 4)          ; (2 + 3) * 4
(- (* 5 5) (* 4 4))    ; 25 - 16
(/ (+ 6 2) 2)          ; (6 + 2) / 2
(expt 2 10)            ; 2^10, same shape as everything else

;; ---------------------------------------------------------------
;; 4. Every value is an expression
;; ---------------------------------------------------------------
42                     ; a number
3.14                   ; a decimal (exact rational 157/50 in BSL)
#true                  ; a boolean (shorthand: #t)
#false                 ; (shorthand: #f)
"hello"                ; a string

;; ---------------------------------------------------------------
;; 5. define names a value
;; ---------------------------------------------------------------
(define pi-approx 3.14159)   ; "let pi-approx stand for 3.14159"
pi-approx                    ; now pi-approx IS an expression
(* 2 pi-approx)              ; and it composes like any other expression
(define course "CS135")
course

;; ---------------------------------------------------------------
;; 6. define names a function
;; ---------------------------------------------------------------
;; Read (define (double x) (* 2 x)) as:
;;   "to compute (double x), compute (* 2 x)"
(define (double x) (* 2 x))
(double 5)
(double 21)
(double -3)

(define (avg3 a b c) (/ (+ a b c) 3))
(avg3 1 2 3)
(avg3 10 20 30)

(define (greet name) (string-append "Hello, " name))
(greet "Aaron")

;; ---------------------------------------------------------------
;; 7. Evaluation is substitution
;; ---------------------------------------------------------------
;; This is THE model of how BSL programs run. To evaluate a function
;; call, replace it by the function body, with every parameter replaced
;; by its argument. Then repeat until only primitives remain.
(define (f x) (+ (* x x) 1))
(f 3)
;; trace:
;;   (f 3)
;; = (+ (* 3 3) 1)
;; = (+ 9 1)
;; = 10

(define (g x y) (- (* x x) (* y y)))
(g 5 3)
;; trace:
;;   (g 5 3)
;; = (- (* 5 5) (* 3 3))
;; = (- 25 9)
;; = 16
(g 3 5)
;;   (g 3 5) = (- (* 3 3) (* 5 5)) = (- 9 25) = -16

;; ---------------------------------------------------------------
;; 8. Substitution applies to every call, at any depth
;; ---------------------------------------------------------------
(define (square x) (* x x))
(define (sum-squares a b) (+ (square a) (square b)))
(sum-squares 3 4)
;;   (sum-squares 3 4)
;; = (+ (square 3) (square 4))
;; = (+ (* 3 3) (* 4 4))
;; = (+ 9 16)
;; = 25

(define (hypot a b) (sqrt (+ (sqr a) (sqr b))))
(hypot 3 4)            ; a 3-4-5 right triangle
(hypot 5 12)

(define (discount price pct)
  (- price (* price pct)))
(discount 100 0.1)
;;   (discount 100 0.1)
;; = (- 100 (* 100 0.1))
;; = (- 100 10)
;; = 90

;; ---------------------------------------------------------------
;; 9. if: exactly one condition, exactly two branches
;; ---------------------------------------------------------------
;; Shape: (if <condition> <if-true> <if-false>), no more, no less.
(if (> 5 3) "yes" "no")
(define (abs-val x)
  (if (< x 0)
      (- x)
      x))
(abs-val -5)
(abs-val 5)
(abs-val 0)
;; trace of (abs-val -5):
;;   (if (< -5 0) (- -5) -5)
;; = (if #true (- -5) -5)
;; = (- -5)
;; = 5

;; if is a SPECIAL FORM: only the chosen branch is evaluated.
;; The branch that is NOT chosen never runs, even if running it
;; would crash. No ordinary function could do this for you.
(if #false (/ 1 0) 42)      ; => 42, no "division by zero" error

;; ---------------------------------------------------------------
;; 10. cond: many branches, first #true question wins
;; ---------------------------------------------------------------
(define (sign n)
  (cond
    [(< n 0) "negative"]
    [(= n 0) "zero"]
    [else "positive"]))
(sign -5)
(sign 0)
(sign 5)
;; trace of (sign 0):
;;   (cond [(< 0 0) "negative"] [(= 0 0) "zero"] [else "positive"])
;; = (cond [#false "negative"] [(= 0 0) "zero"] [else "positive"])
;; = (cond [#false "negative"] [#true "zero"] [else "positive"])
;; = "zero"

(define (grade score)
  (cond
    [(>= score 90) "A"]
    [(>= score 80) "B"]
    [(>= score 70) "C"]
    [else "F"]))
(grade 95)
(grade 82)
(grade 50)

;; ---------------------------------------------------------------
;; 11. check-expect: let DrRacket verify your substitution
;; ---------------------------------------------------------------
;; check-expect does not fail the CLI run (racket file.rkt exits 0
;; either way). It is for DrRacket's green/red feedback. The printed
;; values below are your real CLI proof.
(check-expect (double 5) 10)
(check-expect (abs-val -7) 7)
(check-expect (sign 0) "zero")
(check-expect (g 5 3) 16)
(check-expect (sum-squares 3 4) 25)
(check-expect (hypot 3 4) 5)

;; Inexact (floating point) results need a tolerance:
(define (circle-area r) (* 3.14159 r r))
(check-within (circle-area 2) 12.56636 0.001)
(circle-area 2)        ; printed value for CLI proof

;; ---------------------------------------------------------------
;; 12. Parentheses discipline: read from the inside out
;; ---------------------------------------------------------------
;; DrRacket highlights the matching pair when the cursor touches any
;; parenthesis. Nested expressions are read from the innermost pair
;; outward, never "left to right".
(+ (* 2 (+ 3 4)) (/ (- 10 2) 4))
;; = (+ (* 2 7) (/ 8 4))
;; = (+ 14 2)
;; = 16

;; A function body can itself be a big nested expression:
(define (fancy x)
  (+ (* (sqr x) x)     ; x^3
     (- x 1)))         ; + (x - 1)
(fancy 3)
;;   (fancy 3)
;; = (+ (* (sqr 3) 3) (- 3 1))
;; = (+ (* 9 3) 2)
;; = (+ 27 2)
;; = 29
