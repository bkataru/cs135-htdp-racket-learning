#reader(lib "htdp-intermediate-lambda-reader.ss" "lang")((modname 02-lambda) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =====================================================================
;; 02-lambda.rkt: lambda (functions without names)
;; Language: ISL+ (htdp-intermediate-lambda-reader.ss)
;;
;; WHY ISL+?  lambda is the ONE thing ISL does not have. BSL rejects it,
;; ISL rejects it ("lambda: undefined"), and only ISL+ unlocks it. The
;; language levels are a ladder: BSL -> BSL+ -> ISL -> ISL+.
;; =====================================================================

;; ------------------------------------------------------------
;; 1. The syntax: (lambda (params...) body)
;; ------------------------------------------------------------
;; A lambda IS a function, the same kind of value as one made with define.
;; The only difference: it has no name attached.
;;
;;   (lambda (x) (* x x))      ; one parameter, body squares it
;;   (lambda (x y) (+ x y))    ; two parameters
;; A lambda must have AT LEAST one parameter: (lambda () 42) is
;; rejected by ISL+ ("expected ... but found no variables").

;; ------------------------------------------------------------
;; 2. Immediate invocation: build it, call it, throw it away
;; ------------------------------------------------------------
;; Wrap the lambda in parentheses and hand it arguments:

((lambda (x) (* x x)) 5)

((lambda (x y) (+ x y)) 3 4)

((lambda (x) (cond [(> x 0) "positive"]
                   [(< x 0) "negative"]
                   [else "zero"])) 0)

;; The body can be ANY expression: a cond, a local, or another call.

((lambda (s) (even? (string-length s))) "abcd")

;; ------------------------------------------------------------
;; 3. define via lambda: giving the anonymous function a name
;; ------------------------------------------------------------
;; These two forms are EXACTLY equivalent:
(define (cube x) (* x x x))                ; sugar form
(define cube-lambda (lambda (x) (* x x x))) ; lambda form
(check-expect (cube 3) 27)
(check-expect (cube-lambda 3) 27)
(cube 3)                 ; => 27, sugar form
(cube-lambda 3)          ; => 27, lambda form
;; The lambda form says: "evaluate (lambda (x) (* x x x)), get a
;; function value, and store it in cube-lambda." That is what define
;; always does; the sugar form just hides the mechanics.

(define square (lambda (x) (* x x)))

(define is-teen? (lambda (age) (and (>= age 13) (<= age 19))))

(define hypot (lambda (a b) (sqrt (+ (sqr a) (sqr b)))))

(define celsius-to-kelvin (lambda (c) (+ c 273.15)))

;; ------------------------------------------------------------
;; 4. Lambdas with multiple parameters
;; ------------------------------------------------------------
;; Parameter list is just a list of names; arity must match the call:

((lambda (w h) (* w h)) 5 3)

((lambda (a b c) (* (+ a b) c)) 2 3 4)

;; A lambda body is ONE expression. To do several things, wrap them
;; in a local whose body is the last thing you want:

((lambda (r)
   (local [(define area (* 3.14159 (sqr r)))]
     area)) 2)

;; ------------------------------------------------------------
;; 5. Where lambdas shine: arguments to map / filter / foldr
;; ------------------------------------------------------------
;; The one-off function never needs a name, so write it inline:

(map (lambda (x) (* 2 x)) (list 1 2 3))

(map (lambda (s) (string-append s "!")) (list "hi" "bye"))

(filter (lambda (x) (> x 10)) (list 4 12 7 20))

(filter (lambda (s) (> (string-length s) 3))
        (list "a" "abcd" "ab" "abcde"))

(foldr (lambda (x acc) (+ acc (* x x))) 0 (list 1 2 3))

(foldr (lambda (x acc) (and (positive? x) acc)) #true (list 1 2 3))

;; ------------------------------------------------------------
;; 6. When lambda is the right tool (and when it is not)
;; ------------------------------------------------------------
;; RIGHT: the function is used once, as an argument to a HOF.
;; RIGHT: the function is trivial (one line).
;; WRONG: the same function is needed in several places -> NAME IT.

(define (double-all lst)
  (map (lambda (x) (* 2 x)) lst))

(define (square-evens lst)
  (map (lambda (x) (sqr x)) (filter even? lst)))

;; Reused functions deserve a name at the top level:

(define (add10 x) (+ x 10))

;; ------------------------------------------------------------
;; 7. lambda inside local: a private named function
;; ------------------------------------------------------------
;; If you need the SAME lambda twice inside one function, name it
;; with local instead of duplicating the lambda text:

(define (double-all-local lst)
  (local [(define dbl (lambda (x) (* 2 x)))]
    (map dbl lst)))

;; ------------------------------------------------------------
;; 8. A lambda can produce a lambda (preview of the next file)
;; ------------------------------------------------------------
;; The inner lambda remembers n. That is the whole topic of 03:

(( (lambda (n) (lambda (x) (+ x n))) 5) 10)

;; ------------------------------------------------------------
;; 9. check-expect forms (DrRacket teaching; CLI proof below)
;; ------------------------------------------------------------
(check-expect ((lambda (x) (* x x)) 5) 25)
(check-expect (square 6) 36)
(check-expect (is-teen? 15) #true)
(check-expect (is-teen? 12) #false)
(check-expect (hypot 3 4) 5)
(check-expect (celsius-to-kelvin 0) 273.15)
(check-expect (double-all (list 1 2 3)) (list 2 4 6))
(check-expect (square-evens (list 1 2 3 4 5 6)) (list 4 16 36))
(check-expect (double-all-local (list 1 2 3)) (list 2 4 6))

;; ------------------------------------------------------------
;; 10. CLI proof: top-level expressions print their values
;; ------------------------------------------------------------
((lambda (x) (* x x)) 5)
((lambda (x y) (+ x y)) 3 4)
((lambda (x) (cond [(> x 0) "positive"]
                   [(< x 0) "negative"]
                   [else "zero"])) 0)
((lambda (x) (cond [(> x 0) "positive"]
                   [(< x 0) "negative"]
                   [else "zero"])) 7)
((lambda (x) (cond [(> x 0) "positive"]
                   [(< x 0) "negative"]
                   [else "zero"])) -7)
((lambda (s) (even? (string-length s))) "abcd")
((lambda (s) (even? (string-length s))) "abc")
(square 6)
(square 9)
(is-teen? 15)
(is-teen? 12)
(is-teen? 19)
(hypot 3 4)
(celsius-to-kelvin 0)
(celsius-to-kelvin 100)
((lambda (w h) (* w h)) 5 3)
((lambda (a b c) (* (+ a b) c)) 2 3 4)
((lambda (r) (local [(define area (* 3.14159 (sqr r)))] area)) 2)
(map (lambda (x) (* 2 x)) (list 1 2 3))
(map (lambda (s) (string-append s "!")) (list "hi" "bye"))
(filter (lambda (x) (> x 10)) (list 4 12 7 20))
(filter (lambda (s) (> (string-length s) 3))
        (list "a" "abcd" "ab" "abcde"))
(foldr (lambda (x acc) (+ acc (* x x))) 0 (list 1 2 3))
(foldr (lambda (x acc) (and (positive? x) acc)) #true (list 1 2 3))
(double-all (list 1 2 3))
(square-evens (list 1 2 3 4 5 6))
(add10 5)
(add10 90)
(double-all-local (list 1 2 3))
(( (lambda (n) (lambda (x) (+ x n))) 5) 10)
