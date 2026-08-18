#reader(lib "htdp-intermediate-reader.ss" "lang")((modname 01-local) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =====================================================================
;; 01-local.rkt — local definitions: naming, encapsulation, shadowing
;; Language: ISL (htdp-intermediate-reader.ss)
;;
;; WHY ISL?  `local` is NOT part of BSL. Try (local ...) in a BSL program
;; and DrRacket reports "local: undefined". Moving up one level to ISL
;; unlocks local (and map/filter/foldr). lambda needs one more level,
;; ISL+, which is covered in the next file.
;; =====================================================================

;; ------------------------------------------------------------
;; 1. The problem local solves: unreadable expressions
;; ------------------------------------------------------------
;; Without local, the quadratic formula forces you to read a soup
;; of nested arithmetic. It works, but the intermediate terms are
;; invisible:

(define (quadratic-plain a b c x)
  (+ (* a x x) (* b x) c))

;; Same computation, with the intermediate terms named:

(define (quadratic a b c x)
  (local [(define term1 (* a x x))
          (define term2 (* b x))]
    (+ term1 term2 c)))

;; ------------------------------------------------------------
;; 2. Block structure: what local actually means
;; ------------------------------------------------------------
;; Syntax:  (local [definition definition ...] body)
;; The definitions are ONLY visible inside body. Nothing leaks out.
;; A local definition can be a value or a function.

;; ------------------------------------------------------------
;; 3. Naming intermediate values: distance between points
;; ------------------------------------------------------------
(define-struct point (x y))

(define p1 (make-point 1 2))
(define p2 (make-point 4 6))

(define (distance p1 p2)
  (local [(define dx (- (point-x p2) (point-x p1)))
          (define dy (- (point-y p2) (point-y p1)))]
    (sqrt (+ (sqr dx) (sqr dy)))))

(define (midpoint p1 p2)
  (local [(define mx (/ (+ (point-x p1) (point-x p2)) 2))
          (define my (/ (+ (point-y p1) (point-y p2)) 2))]
    (make-point mx my)))

;; ------------------------------------------------------------
;; 4. Heron's formula: one local name used many times
;; ------------------------------------------------------------
;; Heron's area formula reuses s in four places. Naming it once is
;; clearer AND avoids computing (+ a b c) and (/ ... 2) repeatedly:

(define (triangle-area-heron a b c)
  (local [(define s (/ (+ a b c) 2))]
    (sqrt (* s (- s a) (- s b) (- s c)))))

;; ------------------------------------------------------------
;; 5. Local helper FUNCTIONS: encapsulation
;; ------------------------------------------------------------
;; The helper sq is an implementation detail. It exists only inside
;; sum-of-squares; no other part of the program can call it:

(define (sum-of-squares lst)
  (local [(define (sq x) (* x x))]
    (foldr + 0 (map sq lst))))

;; The accumulator pattern: the loop helper would be a public name
;; nobody needs. local hides it:

(define (factorial n)
  (local [(define (fact-helper k acc)
            (cond
              [(= k 0) acc]
              [else (fact-helper (- k 1) (* acc k))]))]
    (fact-helper n 1)))

;; ------------------------------------------------------------
;; 6. local + cond: one intermediate, several branches
;; ------------------------------------------------------------
;; Compute the discriminant once, then branch on it:

(define (roots-info a b c)
  (local [(define disc (- (sqr b) (* 4 a c)))]
    (cond
      [(> disc 0) "two real roots"]
      [(= disc 0) "one real root"]
      [else "no real roots"])))

;; Name the three squared sides so the Pythagorean test reads clearly:

(define (right-triangle? a b c)
  (local [(define a2 (sqr a))
          (define b2 (sqr b))
          (define c2 (sqr c))]
    (= c2 (+ a2 b2))))

;; ------------------------------------------------------------
;; 7. Shadowing: a local name hides an outer name
;; ------------------------------------------------------------
;; Global x is 100:

(define x 100)

;; A plain function that reads the global x (nothing shadows it here):

(define (add-x n) (+ n x))

;; A local definition with the same name as a global shadows it:
;; inside the body, x means the LOCAL x. The global stays 100.

(define (shadow-global y)
  (local [(define x (* y 2))]
    x))

;; GOTCHA: local definitions are mutually visible (letrec-style).
;; So (define x (* x 2)) would NOT mean "double the parameter" —
;; x in the definition body already refers to the LOCAL x, which is
;; not defined yet, and ISL reports:
;;   local variable used before its definition: x
;; Shadowing the parameter works, but the define body must not
;; mention the name it is shadowing:
;;
;;   (define (ok-shadow x)
;;     (local [(define x 42)]   ; body mentions no x -> legal
;;       x))                    ; returns 42, ignoring the parameter
;;
;; For contrast, the intuitive but BROKEN version (never write this —
;; ISL reports: local variable used before its definition: x):
;;
;;   (define (broken x)
;;     (local [(define x (* x 2))]   ; x here = the LOCAL x
;;       x))                         ; -> "local variable used before
;;                                   ;    its definition: x"

;; ------------------------------------------------------------
;; 8. Nested locals: scope grows inward
;; ------------------------------------------------------------
;; A local inside a local: the inner block can see the outer block's
;; names, but not the other way around:

(define (quad-nested a b c x)
  (local [(define ax2 (* a x x))]
    (local [(define bx (* b x))]
      (+ ax2 bx c))))

;; ------------------------------------------------------------
;; 9. Local for list processing: name intermediate results
;; ------------------------------------------------------------
;; Both total and n are used exactly once each — the point is that
;; the formula's pieces have names:

(define (mean lst)
  (local [(define total (foldr + 0 lst))
          (define n (length lst))]
    (/ total n)))

;; Two intermediates, one cond — the classic local payoff:

(define (classify-rect w h)
  (local [(define area (* w h))
          (define perimeter (* 2 (+ w h)))]
    (cond
      [(> area perimeter) "spacious"]
      [(= area perimeter) "balanced"]
      [else "compact"])))

;; ------------------------------------------------------------
;; 10. check-expect forms (kept for DrRacket teaching value;
;;     the CLI proof is the printed output at the bottom)
;; ------------------------------------------------------------
(check-expect (quadratic 1 2 3 2) 11)
(check-expect (distance p1 p2) 5)
(check-expect (triangle-area-heron 3 4 5) 6)
(check-expect (factorial 5) 120)
(check-expect (roots-info 1 2 1) "one real root")
(check-expect (right-triangle? 3 4 5) #true)
(check-expect (shadow-global 5) 10)
(check-expect (mean (list 2 4 6 8)) 5)

;; ------------------------------------------------------------
;; 11. CLI proof: top-level expressions print their values
;; ------------------------------------------------------------
(quadratic-plain 1 2 3 2)
(quadratic 1 2 3 2)
(quadratic 2 3 4 1)
(distance p1 p2)
(midpoint p1 p2)
(triangle-area-heron 3 4 5)
(triangle-area-heron 5 5 6)
(sum-of-squares (list 1 2 3))
(factorial 5)
(factorial 0)
(roots-info 1 2 3)
(roots-info 1 5 6)
(roots-info 1 2 1)
(right-triangle? 3 4 5)
(right-triangle? 2 3 4)
(add-x 1)
(shadow-global 5)
x
(quad-nested 1 2 3 2)
(mean (list 2 4 6 8))
(mean (list 1 2 3 4))
(classify-rect 6 4)
(classify-rect 6 3)
(classify-rect 2 2)
