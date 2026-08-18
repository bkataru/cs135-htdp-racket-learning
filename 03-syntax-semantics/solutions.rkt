#reader(lib "htdp-beginner-abbr-reader.ss" "lang")((modname syntax-solutions) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =====================================================================
;; Unit 03 — Syntax and Semantics: solutions to ALL assignment problems
;; Language level: BSL+ (needed for the '(...) literals in 12/13/15)
;; Run with: racket solutions.rkt
;;
;; Hand-trace problems (2, 3, 4, 5, 9, 17) are solved as comment traces
;; above each printed expression: read the comment, then check the value.
;; =====================================================================

;; ---------------------------------------------------------------------
;; Problem 1 — prefix translation (bare expressions)
;; ---------------------------------------------------------------------
(+ 2 3)                    ; 2 + 3
(- (* 4 5) 2)              ; (4 * 5) - 2
(/ (+ 6 2) 2)              ; (6 + 2) / 2
(+ 2 (* 3 4))              ; 2 + (3 * 4)
(* (+ 2 3) 4)              ; (2 + 3) * 4
(+ (/ 10 2) 3)             ; (10 / 2) + 3

;; ---------------------------------------------------------------------
;; Problem 2 — hand-trace a one-parameter function
;; ---------------------------------------------------------------------
(define (double x) (* 2 x))
;; trace of (double 7):
;;   (double 7)
;; = (* 2 7)
;; = 14
(double 7)
;; trace of (double -4):
;;   (double -4)
;; = (* 2 -4)
;; = -8
(double -4)

;; ---------------------------------------------------------------------
;; Problem 3 — hand-trace a nested expression
;; ---------------------------------------------------------------------
;;   (+ (* 2 3) (- 10 4))
;; = (+ 6 (- 10 4))        ; innermost pairs first: (* 2 3) and (- 10 4)
;; = (+ 6 6)
;; = 12
(+ (* 2 3) (- 10 4))

;; ---------------------------------------------------------------------
;; Problem 4 — hand-trace a two-parameter function
;; ---------------------------------------------------------------------
(define (g x y) (- (* x x) (* y y)))
;;   (g 5 3)
;; = (- (* 5 5) (* 3 3))
;; = (- 25 9)
;; = 16
(g 5 3)
;;   (g 3 5)
;; = (- (* 3 3) (* 5 5))
;; = (- 9 25)
;; = -16
(g 3 5)
;; The sign flips because the roles swap: x² - y² is 16 when x=5,y=3
;; and -16 when x=3,y=5. Substitution is symmetric: every x becomes 3,
;; every y becomes 5.

;; ---------------------------------------------------------------------
;; Problem 5 — hand-trace a cond
;; ---------------------------------------------------------------------
(define (sign n)
  (cond
    [(< n 0) "negative"]
    [(= n 0) "zero"]
    [else "positive"]))
;;   (sign 0)
;; = (cond [(< 0 0) "negative"] [(= 0 0) "zero"] [else "positive"])
;; = (cond [#false "negative"] [(= 0 0) "zero"] [else "positive"])
;; = (cond [#false "negative"] [#true "zero"] [else "positive"])
;; = "zero"
(sign 0)
(sign -2)                  ; "negative" — first question is #true immediately

;; If [else ...] came first, every input would answer the else branch:
;; cond takes the FIRST #true question, and else is always true. The
;; ordering of questions is part of the meaning.

;; ---------------------------------------------------------------------
;; Problem 6 — spot-the-error (round 1), fixed
;; ---------------------------------------------------------------------
;; 1. (f) is an application with NO arguments, but f takes one.
(define (f x) (* x x))
(f 4)                      ; fixed: pass the argument
;; 2. Missing closing paren — the definition was never closed.
(define (h x) (+ x 1))
(h 5)                      ; fixed: balanced parentheses
;; 3. = is numeric equality only; strings need string=?.
(string=? "a" "a")         ; => #true
;; 4. if needs exactly two branches.
(if (> 5 3) "yes" "no")    ; fixed: added the false branch
;; 5. y was never defined — a variable must be bound before use.
(define x 10)
(define y 10)              ; fixed: bind y, then it can evaluate
y                          ; => 10

;; ---------------------------------------------------------------------
;; Problem 7 — area-of-circle
;; ---------------------------------------------------------------------
(define (area-of-circle r) (* 3.14159 r r))
(check-within (area-of-circle 2) 12.56636 0.01)
(check-within (area-of-circle 1) 3.14159 0.01)
(area-of-circle 2)

;; ---------------------------------------------------------------------
;; Problem 8 — hypotenuse
;; ---------------------------------------------------------------------
(define (hypotenuse a b) (sqrt (+ (sqr a) (sqr b))))
(check-expect (hypotenuse 3 4) 5)
(check-expect (hypotenuse 5 12) 13)
(check-expect (hypotenuse 0 0) 0)
(hypotenuse 3 4)
(hypotenuse 5 12)

;; ---------------------------------------------------------------------
;; Problem 9 — full trace of function composition
;; ---------------------------------------------------------------------
(define (square x) (* x x))
(define (sum-squares a b) (+ (square a) (square b)))
;;   (sum-squares 3 4)
;; = (+ (square 3) (square 4))     ; substitute sum-squares
;; = (+ (* 3 3) (* 4 4))           ; substitute square, both calls
;; = (+ 9 16)
;; = 25
(sum-squares 3 4)

(define (discount price pct)
  (- price (* price pct)))
;;   (discount 100 0.1)
;; = (- 100 (* 100 0.1))
;; = (- 100 10)
;; = 90
(discount 100 0.1)

;; ---------------------------------------------------------------------
;; Problem 10 — vocabulary classification
;; ---------------------------------------------------------------------
;; Each line: the token, the bucket, why. One printed list, ten answers.
(list
 "42 -> primitive (a number; evaluates to itself)"
 "x -> variable (a name bound by define)"
 "(+ x 1) -> application (function + applied to x and 1)"
 "(define x 5) -> definition (binds a name; produces no value)"
 "(sqrt 16) -> application (function sqrt applied to 16); sqrt is a variable"
 "(#true) -> primitive (a boolean)"
 "\"hello\" -> primitive (a string)"
 "(first '(1 2 3)) -> application (function first applied to a list)"
 "'apple -> primitive (a symbol — the quote makes it a literal)"
 "(cond [#true 1] [else 2]) -> conditional expression (a special form)")

;; ---------------------------------------------------------------------
;; Problem 11 — grammar (answers are the comments in 02-grammar.rkt)
;; ---------------------------------------------------------------------
;; 1. No: BSL rejects expressions before definitions with a
;;    "define first" style error. Order is part of the grammar.
;; 2. (define x 5) is NOT an expression and produces no value; it only
;;    extends the set of names. That is why the grammar separates
;;    definitions from expressions.
;; 3. if/cond cannot be functions because functions evaluate ALL their
;;    arguments eagerly; conditionals must skip the un-chosen branch:
(if #false (/ 1 0) 42)     ; => 42 — the crash branch never runs

;; ---------------------------------------------------------------------
;; Problem 12 — language levels
;; ---------------------------------------------------------------------
;; BSL -> BSL+ -> ISL -> ISL+ -> ASL.
;; BSL+ unlocks quote literals; this file could not run without it:
'(1 2 3)
(first '(1 2 3))
;; ISL unlocks local/map/filter/foldr; ISL+ unlocks lambda;
;; ASL unlocks set! (mutation). CS135 starts in BSL so errors point
;; at real mistakes and no shortcut construct is available early.

;; ---------------------------------------------------------------------
;; Problem 13 — spot-the-error (round 2), fixed
;; ---------------------------------------------------------------------
;; 1. Zero parameters are illegal in BSL — ignore the parameter instead.
(define (always-42 x) 42)
(always-42 0)              ; => 42
;; 2. (total '(1 2 3)) has NO error — it silently ignores element 3:
(define (total lst) (+ (first lst) (first (rest lst))))
(total '(1 2 3))           ; => 3, not 6 — the bug is invisible to BSL
;; Only the design recipe (write check-expects FIRST) catches this.
;; 3. cond with one question needs an else (or a second pair):
(cond [(> 5 3) "big"] [else "small"])
;; 4. number->string is backwards here; a string stays a string:
(string-append "a" "b")    ; => "ab" — no conversion needed
;; 5. '(1 2 3) is BSL+ only — which is why this file uses BSL+.
;; 6. if needs TWO branches:
(if #true 1 2)

;; ---------------------------------------------------------------------
;; Problem 14 — day-type
;; ---------------------------------------------------------------------
(define (day-type n)
  (cond
    [(or (= n 6) (= n 7)) 'weekend]
    [else 'weekday]))
(check-expect (day-type 7) 'weekend)
(check-expect (day-type 6) 'weekend)
(check-expect (day-type 3) 'weekday)
(check-expect (day-type 1) 'weekday)
(day-type 6)
(day-type 7)
(day-type 3)

;; ---------------------------------------------------------------------
;; Problem 15 — lists with BSL+ literals
;; ---------------------------------------------------------------------
;; 1. The cons chain behind '(1 2 3):
(cons 1 (cons 2 (cons 3 empty)))
;; 2. first/rest evaluations:
(first '(7 8 9))                   ; => 7
(rest '(7 8 9))                    ; => (list 8 9)
(first (rest (rest '(1 2 3))))     ; => 3
;; 3. total-3:
(define (total-3 lst)
  (+ (first lst)
     (first (rest lst))
     (first (rest (rest lst)))))
(total-3 '(5 8 3))                 ; => 16
(total-3 '(1 2 3))                 ; => 6

;; ---------------------------------------------------------------------
;; Problem 16 — the lazy branch
;; ---------------------------------------------------------------------
;; if evaluates only the chosen branch, so the crash branch is never
;; run. If if were a normal function, (/ 1 0) would evaluate first and
;; the program would die before if ever saw its arguments.
(if #false (/ 1 0) "safe")         ; => "safe" — my trap-branch demo
(if #true (sqr 10) (first 42))     ; => 100 — the broken branch never runs

;; ---------------------------------------------------------------------
;; Problem 17 — trace a multi-line body
;; ---------------------------------------------------------------------
(define (fancy x)
  (+ (* (sqr x) x)     ; x^3
     (- x 1)))         ; + (x - 1)
;;   (fancy 3)
;; = (+ (* (sqr 3) 3) (- 3 1))
;; = (+ (* 9 3) 2)
;; = (+ 27 2)
;; = 29
(fancy 3)
;;   (fancy 0)
;; = (+ (* (sqr 0) 0) (- 0 1))
;; = (+ (* 0 0) -1)
;; = (+ 0 -1)
;; = -1
(fancy 0)
;; The whole body is ONE expression: the single (+ ...) pair wraps both
;; lines. The paren tree is (+ (*(sqr x) x) (- x 1)) — one root, two
;; operand subtrees. At x = 0 the x^3 term is 0 and the (- x 1) term is
;; -1; 0 + -1 = -1 (the terms do not cancel).
