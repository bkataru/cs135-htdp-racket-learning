#reader(lib "htdp-beginner-reader.ss" "lang")((modname accumulators) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; ============================================================
;; 02 — ACCUMULATORS AND ACCUMULATIVE RECURSION
;; Companion file: 02-accumulators.md
;; Language: BSL (Beginning Student)
;; Verify:  racket 02-accumulators.rkt
;; ============================================================

;; ------------------------------------------------------------
;; 1. THE PROBLEM WITH PLAIN SUM
;;
;; Substitution trace of (sum (list 1 2 3)):
;;
;;   (+ 1 (sum (list 2 3)))
;;   (+ 1 (+ 2 (sum (list 3))))
;;   (+ 1 (+ 2 (+ 3 (sum empty))))
;;   (+ 1 (+ 2 (+ 3 0)))
;;   (+ 1 (+ 2 3))
;;   (+ 1 5)
;;   6
;;
;; The answer is assembled on the WAY BACK OUT. Each call's
;; frame must survive while its recursive call runs — the call
;; stack grows to depth n, and each level is "waiting" for the
;; level below. That waiting is the (+ ... (sum ...)) wrapper.
;;
;;   call stack grows down — every frame waits for the one below
;;
;;   sum (1 2 3):  + 1 (…)         waiting for sum of (2 3)
;;   sum (2 3):    + 2 (…)         waiting for sum of (3)
;;   sum (3):      + 3 (…)         waiting for sum of ()
;;   sum ():       0               base case — no waiting
;;   --------------------------------------------------------
;;   then the additions unwind: 0 -> 3 -> 5 -> 6
;; ------------------------------------------------------------

;; sum : List-of-numbers -> Number
;; total of all numbers in lst (plain, structural)
(define (sum lst)
  (cond
    [(empty? lst) 0]
    [else (+ (first lst) (sum (rest lst)))]))

(check-expect (sum empty) 0)
(check-expect (sum (list 4 5 6)) 15)
(check-expect (sum (list 1 2 3)) 6)

(sum (list 4 5 6))

;; ------------------------------------------------------------
;; 2. ACCUMULATIVE STYLE — THREAD THE ANSWER THROUGH
;;
;; sum-acc carries "the total so far" as an extra parameter.
;; The recursive call is the LAST thing that happens: nothing
;; waits for its result, so no frame needs to survive. That is
;; the definition of a TAIL call — the stack stays flat and the
;; recursion runs in constant space.
;;
;; Trace of (sum-acc (list 1 2 3) 0):
;;
;;   (sum-acc (list 2 3) (+ 0 1))     ; add 1 to the running total
;;   (sum-acc (list 2 3) 1)
;;   (sum-acc (list 3) (+ 1 2))
;;   (sum-acc (list 3) 3)
;;   (sum-acc empty (+ 3 3))
;;   (sum-acc empty 6)
;;   6
;;
;; Compare with the plain-sum trace: no pending (+ ... ) waiting
;; for the recursive call. Each call REPLACES the previous one.
;;
;;   sum-acc (1 2 3) 0      ->   sum-acc (2 3) 1
;;   sum-acc (2 3) 1        ->   sum-acc (3) 3
;;   sum-acc (3) 3          ->   sum-acc empty 6
;;   sum-acc empty 6        ->   6
;;   each call REPLACES the previous one — stack depth stays 1
;; ------------------------------------------------------------

;; sum-acc : List-of-numbers Number -> Number
;; total of lst, adding onto acc ("total so far")
(define (sum-acc lst acc)
  (cond
    [(empty? lst) acc]
    [else (sum-acc (rest lst) (+ acc (first lst)))]))

(check-expect (sum-acc empty 0) 0)
(check-expect (sum-acc (list 1 2 3) 0) 6)
(check-expect (sum-acc (list 10 20) 100) 130)

(sum-acc (list 1 2 3) 0)

;; ------------------------------------------------------------
;; 3. THE WRAPPER PATTERN — HIDE THE INITIAL ACCUMULATOR
;;
;; Callers should not need to know that sum-acc exists. The
;; public interface sum3 supplies the initial accumulator and
;; delegates. The initial value is always the answer for the
;; EMPTY input (0 for sum, 1 for product, empty for reverse...).
;; ------------------------------------------------------------

;; sum3 : List-of-numbers -> Number
;; total of lst (public wrapper; the accumulator stays private)
(define (sum3 lst) (sum-acc lst 0))

(check-expect (sum3 empty) 0)
(check-expect (sum3 (list 1 2 3)) 6)
(check-expect (sum3 (list 1 2 3 4 5)) 15)

(sum3 (list 1 2 3 4 5))

;; ------------------------------------------------------------
;; 4. ACCUMULATOR VERSION OF LENGTH
;;
;; Identical shape: carry the count, increment it on the way
;; in, return it at the end. No pending (+ 1 ...) frames.
;; ------------------------------------------------------------

;; my-length-acc : List-of-any Number -> Number
;; length of lst, counting on top of acc ("count so far")
(define (my-length-acc lst acc)
  (cond
    [(empty? lst) acc]
    [else (my-length-acc (rest lst) (add1 acc))]))

(check-expect (my-length-acc empty 0) 0)
(check-expect (my-length-acc (list "a" "b" "c") 0) 3)
(check-expect (my-length-acc (list 1 2) 10) 12)

;; my-length : List-of-any -> Number
;; length of lst (wrapper)
(define (my-length lst) (my-length-acc lst 0))

(check-expect (my-length empty) 0)
(check-expect (my-length (list "a" "b" "c" "d")) 4)
(check-expect (my-length (list 1 2 3 4 5 6)) 6)

(my-length (list "a" "b" "c" "d"))

;; ------------------------------------------------------------
;; 5. AN ACCUMULATOR THAT BUILDS A LIST — COUNTDOWN
;;
;; Sometimes the accumulator IS the output structure. cons adds
;; to the FRONT, so to produce (list n n-1 ... 1) the element n
;; must be consed LAST. We therefore visit 1, 2, ..., n —
;; counting UP while building DOWN. The recursive calls come
;; from the helper, which threads lo (what to cons next) and
;; acc (the list built so far).
;;
;; Trace of (countdown 3) = (countdown-acc 1 3 empty):
;;
;;   (countdown-acc 2 3 (cons 1 empty))
;;   (countdown-acc 2 3 (list 1))
;;   (countdown-acc 3 3 (cons 2 (list 1)))
;;   (countdown-acc 3 3 (list 2 1))
;;   (countdown-acc 4 3 (cons 3 (list 2 1)))
;;   (countdown-acc 4 3 (list 3 2 1))
;;   (list 3 2 1)
;; ------------------------------------------------------------

;; countdown-acc : Nat Nat List-of-numbers -> List-of-numbers
;; cons lo, lo+1, ..., hi onto the FRONT of acc
(define (countdown-acc lo hi acc)
  (cond
    [(> lo hi) acc]
    [else (countdown-acc (add1 lo) hi (cons lo acc))]))

(check-expect (countdown-acc 1 0 empty) empty)
(check-expect (countdown-acc 1 3 empty) (list 3 2 1))
(check-expect (countdown-acc 2 2 (list 9)) (list 2 9))

;; countdown : Nat -> List-of-numbers
;; (list n n-1 ... 1), or empty when n = 0
(define (countdown n) (countdown-acc 1 n empty))

(check-expect (countdown 0) empty)
(check-expect (countdown 1) (list 1))
(check-expect (countdown 3) (list 3 2 1))
(check-expect (countdown 5) (list 5 4 3 2 1))

(countdown 5)

;; ------------------------------------------------------------
;; 6. AN ACCUMULATOR THAT REVERSES — MY-REVERSE
;;
;; Visit the elements left to right, cons each onto acc. The
;; accumulator ends up holding the elements in REVERSE order.
;; One pass, O(n). The naive structural reverse appends at the
;; END each time, which costs O(n) per element — O(n^2) total.
;;
;; Trace of (my-reverse (list 1 2 3)):
;;
;;   (reverse-acc (list 2 3) (list 1))
;;   (reverse-acc (list 3) (list 2 1))
;;   (reverse-acc empty (list 3 2 1))
;;   (list 3 2 1)
;; ------------------------------------------------------------

;; reverse-acc : List-of-any List-of-any -> List-of-any
;; reverse of lst, prepended onto acc
(define (reverse-acc lst acc)
  (cond
    [(empty? lst) acc]
    [else (reverse-acc (rest lst) (cons (first lst) acc))]))

(check-expect (reverse-acc empty empty) empty)
(check-expect (reverse-acc (list 1 2 3) empty) (list 3 2 1))
(check-expect (reverse-acc (list "a" "b") (list "z")) (list "b" "a" "z"))

;; my-reverse : List-of-any -> List-of-any
;; reverse of lst (wrapper)
(define (my-reverse lst) (reverse-acc lst empty))

(check-expect (my-reverse empty) empty)
(check-expect (my-reverse (list 1 2 3 4)) (list 4 3 2 1))
(check-expect (my-reverse (list "hi" "there")) (list "there" "hi"))

(my-reverse (list 1 2 3 4))

;; --- the naive structural reverse, for contrast ---
;; slow-reverse : List-of-any -> List-of-any
;; reverse of lst the expensive way (append on the way back out)
(define (slow-reverse lst)
  (cond
    [(empty? lst) empty]
    [else (append (slow-reverse (rest lst)) (list (first lst)))]))

(check-expect (slow-reverse empty) empty)
(check-expect (slow-reverse (list 1 2 3)) (list 3 2 1))
(check-expect (slow-reverse (list 1 2 3 4 5)) (list 5 4 3 2 1))

;; ------------------------------------------------------------
;; 7. TAIL-RECURSIVE FACTORIAL
;;
;; Plain factorial: (* n (factorial (sub1 n))) — n pending
;; multiplications. Accumulator version: multiply into acc on
;; the way in, return acc at the end. Same answer, flat stack.
;;
;; Trace of (factorial 5) = (factorial-acc 5 1):
;;
;;   (factorial-acc 4 (* 1 5))   ; 5
;;   (factorial-acc 3 (* 5 4))   ; 20
;;   (factorial-acc 2 (* 20 3))  ; 60
;;   (factorial-acc 1 (* 60 2))  ; 120
;;   (factorial-acc 0 (* 120 1)) ; 120
;;   120
;; ------------------------------------------------------------

;; factorial-acc : Nat Number -> Number
;; n! multiplied by acc ("product so far")
(define (factorial-acc n acc)
  (cond
    [(= n 0) acc]
    [else (factorial-acc (sub1 n) (* acc n))]))

(check-expect (factorial-acc 0 1) 1)
(check-expect (factorial-acc 5 1) 120)
(check-expect (factorial-acc 3 2) 12)

;; factorial : Nat -> Number
;; n! (wrapper; note the initial accumulator is 1, the
;; multiplicative identity — just as 0 was the additive one)
(define (factorial n) (factorial-acc n 1))

(check-expect (factorial 0) 1)
(check-expect (factorial 5) 120)
(check-expect (factorial 6) 720)

(factorial 5)
(factorial 6)

;; ------------------------------------------------------------
;; 8. NUANCE — ACCUMULATORS NEED NOT BE TAIL-RECURSIVE
;;
;; running-sums threads a running total forward, but it also
;; BUILDS an output list, and that list is assembled on the way
;; back out (the cons waits for the recursive call). So it uses
;; an accumulator without being tail-recursive. Accumulators are
;; about CARRIED STATE; tail recursion is about WHERE the
;; answer is assembled. The two ideas overlap but are not the
;; same.
;;
;; Trace of (running-sums (list 1 2 3)):
;;
;;   (cons 1 (running-sums-acc (list 2 3) 1))
;;   (cons 1 (cons 3 (running-sums-acc (list 3) 3)))
;;   (cons 1 (cons 3 (cons 6 (running-sums-acc empty 6))))
;;   (cons 1 (cons 3 (cons 6 empty)))
;;   (list 1 3 6)
;; ------------------------------------------------------------

;; running-sums-acc : List-of-numbers Number -> List-of-numbers
;; running totals of lst, given current total acc
(define (running-sums-acc lst acc)
  (cond
    [(empty? lst) empty]
    [else (cons (+ acc (first lst))
                (running-sums-acc (rest lst) (+ acc (first lst))))]))

(check-expect (running-sums-acc empty 0) empty)
(check-expect (running-sums-acc (list 1 2 3) 0) (list 1 3 6))
(check-expect (running-sums-acc (list 5) 10) (list 15))

;; running-sums : List-of-numbers -> List-of-numbers
;; (list (sum of first 1) (sum of first 2) ... (sum of all))
(define (running-sums lst) (running-sums-acc lst 0))

(check-expect (running-sums empty) empty)
(check-expect (running-sums (list 1 2 3 4)) (list 1 3 6 10))
(check-expect (running-sums (list 10 20 30)) (list 10 30 60))

(running-sums (list 1 2 3 4))
