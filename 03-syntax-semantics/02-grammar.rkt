#reader(lib "htdp-beginner-abbr-reader.ss" "lang")((modname syntax-grammar) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =====================================================================
;; Unit 03, File 02: Grammar: the BSL vocabulary and the language levels
;; Language level: Beginning Student with List Abbreviations (BSL+)
;; Run with: racket 02-grammar.rkt
;;
;; BSL+ is BSL plus the quote abbreviation: '(1 2 3) instead of
;; (list 1 2 3). This file demonstrates exactly what that unlock adds.
;; =====================================================================

;; ---------------------------------------------------------------
;; 1. The BSL grammar in one line
;; ---------------------------------------------------------------
;; <program>  ::= <definition> ... <expression> ...
;;
;; <expression> ::= <primitive>
;;                | <variable>
;;                | (<expression> <expression> ...)
;;
;; <primitive> ::= a number | #true | #false | a string | a symbol
;;
;; Everything you type falls into one of these buckets. No exceptions.

;; ---------------------------------------------------------------
;; 2. Expression form 1: primitives (values with no name)
;; ---------------------------------------------------------------
42                     ; a number
3.14                   ; a decimal (exact rational 157/50 in BSL)
1/2                    ; an exact rational
-7                     ; a negative number
#true                  ; a boolean
"racket"               ; a string
'apple                 ; a symbol: note the quote mark
'banana                ; another symbol
'carrot

;; ---------------------------------------------------------------
;; 3. Expression form 2: variables (names bound by define)
;; ---------------------------------------------------------------
;; A variable is a name whose value was established by a definition.
(define x 10)
x                      ; variable: evaluates to 10
(* x 2)
(+ x 5)
(define y 20)
y
(* x y)
(quotient y x)         ; variables compose inside applications

;; ---------------------------------------------------------------
;; 4. Expression form 3: function application
;; ---------------------------------------------------------------
;; (function argument argument ...): the function is itself an
;; expression that evaluates to something you can call.
(sqrt 16)
(string-append "ab" "cd")
(symbol=? 'apple 'apple)
(+ x 1)                ; + is a primitive function; x is a variable
(max 3 1 4)
(string-length "syntax")
(number->string 42)    ; convert, don't concatenate
(odd? 5)

;; ---------------------------------------------------------------
;; 5. Definitions: a program is definitions followed by expressions
;; ---------------------------------------------------------------
(define greeting "hello")               ; value definition
greeting
(define (shout s) (string-append s "!")) ; function definition
(shout greeting)
;; BSL gotcha: (define (f) ...) with ZERO parameters is not legal in
;; BSL: the teaching level demands at least one parameter. A
;; "constant function" therefore ignores its argument:
(define (always-42 x) 42)                ; constant function
(always-42 0)                            ; => 42

;; ---------------------------------------------------------------
;; 6. Conditionals are expressions too
;; ---------------------------------------------------------------
;; if and cond both PRODUCE VALUES, so they can appear anywhere an
;; expression can.
(if #true 1 2)
(define (clamp-to-zero x) (if (< x 0) 0 x))
(clamp-to-zero -5)
(clamp-to-zero 3)
(clamp-to-zero 0)
(define (day-type n)
  (cond
    [(or (= n 6) (= n 7)) 'weekend]
    [else 'weekday]))
(day-type 6)
(day-type 3)
(if #false (/ 1 0) 42)      ; => 42, no "division by zero" error

;; ---------------------------------------------------------------
;; 7. Expressions compose: every operand may itself be an expression
;; ---------------------------------------------------------------
(+ (sqr 3) (sqr 4))
(define (area-of-circle r) (* 3.14159 r r))
(area-of-circle 2)
(string-append (number->string (area-of-circle 2)) " cm^2")

;; BSL exactness quirk: a decimal literal like 3.14 is read as the
;; EXACT rational 157/50. Decimals are not floats in BSL: exactness
;; is the default, and only computed roots/logs come out inexact.
(exact? 3.14)              ; => #true (a rational, not a float)
(exact? 2.0)               ; => #true, even "2.0" is exact
(exact? (sqrt 2))          ; => #false, computed roots are inexact
(number->string 12.56636)  ; the rational form: "314159/25000"

;; ---------------------------------------------------------------
;; 8. BSL+ unlock: quote makes list literals
;; ---------------------------------------------------------------
;; '(1 2 3) is read as (list 1 2 3). Same data, less typing.
;; In plain BSL this is a syntax error; in BSL+ it is legal.
'(1 2 3)
'(a b c)
'((1 2) (3 4))         ; lists of lists: nested data, no nesting cost
(empty? '())
(first '(7 8 9))
(rest '(7 8 9))
(first '((1 2) (3 4)))
(cons 1 '(2 3))
(equal? '(1 2) (list 1 2))   ; quote is pure sugar for list
(length '(1 2 3 4))
(list-ref '(10 20 30) 1)
(member? 2 '(1 2 3))

;; ---------------------------------------------------------------
;; 9. A tiny program using everything so far
;; ---------------------------------------------------------------
(define prices '(5 8 3))
(define (total-3 lst)
  (+ (first lst)
     (first (rest lst))
     (first (rest (rest lst)))))
(total-3 prices)
(total-3 '(1 2 3))

;; ---------------------------------------------------------------
;; 10. check-expect works in BSL+ too
;; ---------------------------------------------------------------
(check-expect (day-type 7) 'weekend)
(check-expect (day-type 1) 'weekday)
(check-expect (first '(1 2 3)) 1)
(check-expect (rest '(1 2 3)) (list 2 3))
(check-expect (total-3 '(5 8 3)) 16)
(check-expect (equal? '(1 2) (list 1 2)) #true)

;; ---------------------------------------------------------------
;; 11. Why the levels exist (comment tour)
;; ---------------------------------------------------------------
;; BSL  : numbers, booleans, strings, symbols, define, if/cond,
;;        structs, cons: the whole course until lists get easy
;; BSL+ : adds quote abbreviations '(1 2 3)      <- you are here
;; ISL  : adds local, map, filter, foldr, and first-class functions
;;        in more places
;; ISL+ : adds lambda (anonymous functions)
;; ASL  : adds mutation (set!), almost never reached in CS135
;;
;; Trying (lambda (x) x) or (local ...) in THIS file is a syntax
;; error, deliberately. The teaching levels reject what you have not
;; learned yet, so an error points at your actual mistake instead of
;; a feature you do not know. That is the point of crippled teaching
;; languages: the cage is the teaching.
