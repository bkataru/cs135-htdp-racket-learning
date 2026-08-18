#reader(lib "htdp-intermediate-lambda-reader.ss" "lang")((modname 03-closures) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =====================================================================
;; 03-closures.rkt — functions that produce functions
;; Language: ISL+ (htdp-intermediate-lambda-reader.ss)
;;
;; A function can RETURN a lambda. The returned lambda remembers the
;; values of the enclosing function's parameters — we say it "captures"
;; or "remembers" its environment. (The technical word is closure;
;; CS135 usually just says the function remembers its environment.)
;; =====================================================================

;; ------------------------------------------------------------
;; 1. make-adder: the canonical example
;; ------------------------------------------------------------
;; make-adder takes n and RETURNS a new function that adds n to x:

(define (make-adder n)
  (lambda (x) (+ x n)))

;; Build two different functions from the same factory:

(define add5 (make-adder 5))
(define add100 (make-adder 100))

;; ------------------------------------------------------------
;; 2. Each call builds a FRESH function with its OWN n
;; ------------------------------------------------------------
;; (make-adder 5) evaluates the lambda with n = 5 and returns that
;; function value. add5 and add100 are different functions that
;; behave differently, because each one captured a different n.

;; ------------------------------------------------------------
;; 3. make-multiplier: same shape, different operation
;; ------------------------------------------------------------
(define (make-multiplier factor)
  (lambda (x) (* x factor)))

(define double (make-multiplier 2))
(define triple (make-multiplier 3))

;; ------------------------------------------------------------
;; 4. make-power: the returned function picks its own recipe
;; ------------------------------------------------------------
(define (make-power n)
  (lambda (x) (expt x n)))

(define square (make-power 2))
(define cube (make-power 3))

;; ------------------------------------------------------------
;; 5. Factories for predicates: make-validator
;; ------------------------------------------------------------
;; The returned function answers "is x inside [min-val, max-val]?"
;; Both bounds are captured when the factory is called:

(define (make-validator min-val max-val)
  (lambda (x) (and (>= x min-val) (<= x max-val))))

(define valid-percentage? (make-validator 0 100))
(define in-teens? (make-validator 13 19))

;; ------------------------------------------------------------
;; 6. make-discounter: business logic as a factory
;; ------------------------------------------------------------
;; One factory, many discount policies — no duplicated code:

(define (make-discounter pct)
  (lambda (price) (- price (* price pct))))

(define twenty-off (make-discounter 0.2))
(define half-off (make-discounter 0.5))

;; ------------------------------------------------------------
;; 7. Currying-flavored: arguments one at a time
;; ------------------------------------------------------------
;; (curried-add 3) returns the function "add 3". Calling the result
;; with 4 gives 7. Total = two calls, one argument each:

(define (curried-add x)
  (lambda (y) (+ x y)))

(define add3 (curried-add 3))

;; Nesting goes deeper: a factory that returns a factory:

(define (add-three-of a)
  (lambda (b)
    (lambda (c) (+ a b c))))

;; ------------------------------------------------------------
;; 8. Factories + HOFs: build a function, hand it to map/filter
;; ------------------------------------------------------------
;; This is the real payoff — make-greater-than is a tiny predicate
;; factory, and filter consumes the result:

(define (make-greater-than n)
  (lambda (x) (> x n)))

;; ------------------------------------------------------------
;; 9. make-counter-from (from the exercise bank)
;; ------------------------------------------------------------
(define (make-counter-from start)
  (lambda (x) (+ start x)))

;; ------------------------------------------------------------
;; 10. make-range-checker: make-validator, rebuilt independently
;; ------------------------------------------------------------
(define (make-range-checker lo hi)
  (lambda (x) (and (>= x lo) (<= x hi))))

(define is-percent? (make-range-checker 0 100))

;; ------------------------------------------------------------
;; 11. check-expect forms (DrRacket teaching; CLI proof below)
;; ------------------------------------------------------------
(check-expect (add5 10) 15)
(check-expect (add5 100) 105)
(check-expect (add100 1) 101)
(check-expect (double 21) 42)
(check-expect (triple 10) 30)
(check-expect (square 5) 25)
(check-expect (cube 2) 8)
(check-expect (valid-percentage? 50) #true)
(check-expect (valid-percentage? 150) #false)
(check-expect (in-teens? 15) #true)
(check-expect (in-teens? 21) #false)
(check-expect (twenty-off 50) 40)
(check-expect (half-off 80) 40)
(check-expect ((curried-add 3) 4) 7)
(check-expect (add3 9) 12)
(check-expect (((add-three-of 1) 2) 3) 6)
(check-expect ((make-greater-than 3) 5) #true)
(check-expect ((make-counter-from 10) 3) 13)
(check-expect (is-percent? 50) #true)
(check-expect (is-percent? 200) #false)

;; ------------------------------------------------------------
;; 12. CLI proof: top-level expressions print their values
;; ------------------------------------------------------------
(add5 10)
(add5 100)
(add100 1)
(double 21)
(double 5)
(triple 10)
(square 5)
(square 9)
(cube 2)
(cube 3)
(valid-percentage? 50)
(valid-percentage? 150)
(valid-percentage? 0)
(valid-percentage? -1)
(in-teens? 15)
(in-teens? 21)
(twenty-off 50)
(twenty-off 100)
(half-off 80)
(half-off 40)
((curried-add 3) 4)
(add3 9)
(add3 1)
(map add3 (list 1 2 3))
(((add-three-of 1) 2) 3)
(filter (make-greater-than 3) (list 1 5 2 8))
(map (make-multiplier 10) (list 1 2 3))
((make-counter-from 10) 3)
((make-counter-from 0) 5)
(is-percent? 50)
(is-percent? 200)
