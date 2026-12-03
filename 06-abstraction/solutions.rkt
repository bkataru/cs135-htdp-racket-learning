#reader(lib "htdp-intermediate-lambda-reader.ss" "lang")((modname solutions) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =====================================================================
;; solutions.rkt: all solutions to 06-abstraction/assignments.md
;; Language: ISL+ (needs both local AND lambda)
;; Each block ends with top-level expressions whose printed values
;; are the CLI proof.
;; =====================================================================

;; =====================================================================
;; IN-CLASS
;; =====================================================================

;; ------------------------------------------------------------
;; 1. hypotenuse : Number Number -> Number
;;    local names the sum of squares before the sqrt.
;; ------------------------------------------------------------
(define (hypotenuse a b)
  (local [(define sum-of-squares (+ (sqr a) (sqr b)))]
    (sqrt sum-of-squares)))

(check-expect (hypotenuse 3 4) 5)
(check-expect (hypotenuse 5 12) 13)

;; ------------------------------------------------------------
;; 2. rect-info : Number Number -> String
;;    local names area and perimeter; one cond branches on them.
;; ------------------------------------------------------------
(define (rect-info w h)
  (local [(define area (* w h))
          (define perimeter (* 2 (+ w h)))]
    (cond
      [(> area perimeter) "spacious"]
      [(= area perimeter) "balanced"]
      [else "compact"])))

(check-expect (rect-info 6 4) "spacious")
(check-expect (rect-info 6 3) "balanced")
(check-expect (rect-info 2 2) "compact")

;; ------------------------------------------------------------
;; 3. power : Number Nat -> Number
;;    local accumulator helper; the helper is private.
;; ------------------------------------------------------------
(define (power base n)
  (local [(define (pow-helper k acc)
            (cond
              [(= k 0) acc]
              [else (pow-helper (- k 1) (* acc base))]))]
    (pow-helper n 1)))

(check-expect (power 2 10) 1024)
(check-expect (power 3 4) 81)
(check-expect (power 7 0) 1)

;; ------------------------------------------------------------
;; 4. list-mean : List-of-Number -> Number   (assume nonempty)
;;    local names the total and the count.
;; ------------------------------------------------------------
(define (list-mean lst)
  (local [(define total (foldr + 0 lst))
          (define n (length lst))]
    (/ total n)))

(check-expect (list-mean (list 10 20 30)) 20)
(check-expect (list-mean (list 2 4 6 8)) 5)

;; ------------------------------------------------------------
;; 5. cube via lambda: (a) immediate invocation, (b) define + call
;; ------------------------------------------------------------
;; (a) build it and call it in one shot:
;; ((lambda (x) (* x x x)) 3)
;; (b) give the lambda a name, then call the name:
(define cube (lambda (x) (* x x x)))

(check-expect ((lambda (x) (* x x x)) 3) 27)
(check-expect (cube 5) 125)

;; ------------------------------------------------------------
;; 6. square-evens : List-of-Number -> List-of-Number
;;    filter evens, then map sqr, both with lambdas.
;; ------------------------------------------------------------
(define (square-evens lst)
  (map (lambda (x) (sqr x)) (filter even? lst)))

(check-expect (square-evens (list 1 2 3 4 5 6)) (list 4 16 36))
(check-expect (square-evens (list 1 3 5)) empty)

;; ------------------------------------------------------------
;; 7. make-scale : Number -> (Number -> Number)
;; ------------------------------------------------------------
(define (make-scale factor)
  (lambda (x) (* x factor)))

(define times-two (make-scale 2))

(check-expect (times-two 21) 42)
(check-expect ((make-scale 10) 7) 70)

;; ------------------------------------------------------------
;; 8. make-budget-check : Number -> (Number -> Boolean)
;;    returns a function that answers "is price <= budget?"
;; ------------------------------------------------------------
(define (make-budget-check budget)
  (lambda (price) (<= price budget)))

(define under-budget? (make-budget-check 50))

(check-expect (under-budget? 30) #true)
(check-expect (under-budget? 60) #false)

;; =====================================================================
;; HOMEWORK
;; =====================================================================

;; ------------------------------------------------------------
;; 9. line-distance : Point Point -> Number
;;    local names dx and dy before the sqrt.
;; ------------------------------------------------------------
(define-struct point (x y))

(define (line-distance p1 p2)
  (local [(define dx (- (point-x p2) (point-x p1)))
          (define dy (- (point-y p2) (point-y p1)))]
    (sqrt (+ (sqr dx) (sqr dy)))))

(check-expect (line-distance (make-point 0 0) (make-point 3 4)) 5)
(check-expect (line-distance (make-point 1 2) (make-point 4 6)) 5)

;; ------------------------------------------------------------
;; 10. describe-triangle : Number Number Number -> String
;;     c is the longest side; local names the three squares.
;; ------------------------------------------------------------
(define (describe-triangle a b c)
  (local [(define a2 (sqr a))
          (define b2 (sqr b))
          (define c2 (sqr c))]
    (cond
      [(= c2 (+ a2 b2)) "right"]
      [(> c2 (+ a2 b2)) "obtuse"]
      [else "acute"])))

(check-expect (describe-triangle 3 4 5) "right")
(check-expect (describe-triangle 2 2 5) "obtuse")
(check-expect (describe-triangle 4 5 6) "acute")

;; ------------------------------------------------------------
;; 11. offset-list : Number List-of-Number -> List-of-Number
;;     build add-n with make-adder, then map it over the list.
;; ------------------------------------------------------------
;; make-adder (the canonical factory from 03-closures.rkt) is the
;; building block this problem reuses:
(define (make-adder n)
  (lambda (x) (+ x n)))

(define (offset-list n lst)
  (local [(define add-n (make-adder n))]
    (map add-n lst)))

(check-expect (offset-list 5 (list 1 2 3)) (list 6 7 8))
(check-expect (offset-list 0 (list 1 2 3)) (list 1 2 3))

;; ------------------------------------------------------------
;; 12. average-of-extremes : List-of-Number -> Number (nonempty)
;;     local names the min and the max.
;; ------------------------------------------------------------
(define (average-of-extremes lst)
  (local [(define mn (foldr min (first lst) lst))
          (define mx (foldr max (first lst) lst))]
    (/ (+ mn mx) 2)))

(check-expect (average-of-extremes (list 4 9 1 7)) 5)
(check-expect (average-of-extremes (list 42)) 42)

;; ------------------------------------------------------------
;; 13. make-power : Number -> (Number -> Number)
;; ------------------------------------------------------------
(define (make-power n)
  (lambda (x) (expt x n)))

(define square (make-power 2))

(check-expect (square 6) 36)
(check-expect ((make-power 3) 2) 8)

;; ------------------------------------------------------------
;; 14. make-discounter : Number -> (Number -> Number)
;; ------------------------------------------------------------
(define (make-discounter pct)
  (lambda (price) (- price (* price pct))))

(define quarter-off (make-discounter 0.25))

(check-expect (quarter-off 80) 60)
(check-expect ((make-discounter 0.5) 40) 20)

;; ------------------------------------------------------------
;; 15. curried-subtract : Number -> (Number -> Number)
;; ------------------------------------------------------------
(define (curried-subtract x)
  (lambda (y) (- x y)))

(define minus3 (curried-subtract 10))

(check-expect ((curried-subtract 10) 4) 6)
(check-expect (minus3 3) 7)

;; ------------------------------------------------------------
;; 16. (Challenge) apply-twice : (X -> X) -> (X -> X)
;;     takes a function, returns a function that applies it twice.
;; ------------------------------------------------------------
(define (apply-twice f)
  (lambda (x) (f (f x))))

(define quadruple (apply-twice (lambda (x) (* 2 x))))
(define add-two (apply-twice (lambda (x) (+ x 1))))

(check-expect (quadruple 5) 20)
(check-expect (add-two 3) 5)

;; Stretch: my-compose does f first, then g (my-compose f g).
;; Notice apply-twice f is exactly (my-compose f f).
;; (Fun fact: ISL+ ships a built-in `compose`, which composes right-to-left:
;; (compose sqr add1) applies add1 first then sqr -> 16, the opposite
;; direction of our left-to-right my-compose -> 10.)
(define (my-compose f g)
  (lambda (x) (g (f x))))

(define inc-then-double (my-compose (lambda (x) (+ x 1))
                                 (lambda (x) (* 2 x))))

(check-expect (inc-then-double 4) 10)
(check-expect ((my-compose sqr add1) 3) 10)

;; =====================================================================
;; CLI PROOF: every solution exercised with sample inputs
;; =====================================================================
;; In-class
(hypotenuse 3 4)
(hypotenuse 5 12)
(rect-info 6 4)
(rect-info 6 3)
(rect-info 2 2)
(power 2 10)
(power 3 4)
(power 7 0)
(list-mean (list 10 20 30))
(list-mean (list 2 4 6 8))
((lambda (x) (* x x x)) 3)
(cube 5)
(square-evens (list 1 2 3 4 5 6))
(square-evens (list 1 3 5))
(times-two 21)
((make-scale 10) 7)
(under-budget? 30)
(under-budget? 60)
;; Homework
(line-distance (make-point 0 0) (make-point 3 4))
(line-distance (make-point 1 2) (make-point 4 6))
(describe-triangle 3 4 5)
(describe-triangle 2 2 5)
(describe-triangle 4 5 6)
(offset-list 5 (list 1 2 3))
(offset-list 0 (list 1 2 3))
(average-of-extremes (list 4 9 1 7))
(average-of-extremes (list 42))
(square 6)
((make-power 3) 2)
(quarter-off 80)
((make-discounter 0.5) 40)
((curried-subtract 10) 4)
(minus3 3)
(quadruple 5)
(add-two 3)
(inc-then-double 4)
((my-compose sqr add1) 3)
