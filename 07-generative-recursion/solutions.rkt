#reader(lib "htdp-intermediate-reader.ss" "lang")((modname solutions) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; ============================================================
;; 07 — GENERATIVE RECURSION — ASSIGNMENT SOLUTIONS
;; Companion files: assignments.md, answers.md
;; Language: ISL (Intermediate Student — local helpers needed)
;; Verify:  racket solutions.rkt
;;
;; Problem numbering follows assignments.md:
;;   P1  classify (prose — see answers.md)
;;   P2  power-of-three?
;;   P3  gcd-mine
;;   P4  collatz-steps
;;   P5  accumulator rewrites (sum, length)
;;   P6  count-up
;;   P7  is-power-of?
;;   P8  bsearch
;;   P9  all-subsets
;;   P10 power-fast
;;   P11 termination prose (prose — see answers.md)
;;   P12 merge-sort (challenge)
;; ============================================================

;; ============================================================
;; P2 — POWER-OF-THREE?
;;
;; Same generative shape as power-of-two?: divide by 3 while
;; divisible by 3; 1 means it was a power; anything else means
;; it was not.
;;
;; (power-of-three? 81)
;;   81 = 0? no. 81 = 1? no. 81 mod 3 = 0, divide: (power-of-three? 27)
;;   -> (power-of-three? 9)
;;   -> (power-of-three? 3)
;;   -> (power-of-three? 1)
;;   -> #true
;;
;; Termination argument: measure = n, which is divided by 3 at
;; every recursive call (n >= 3 when we recurse), so n strictly
;; decreases; base cases 0 and 1 catch it.
;; ============================================================

;; power-of-three? : Nat -> Boolean
;; is n a power of 3? (n >= 0; 1 = 3^0 counts)
(define (power-of-three? n)
  (cond
    [(= n 0) #false]
    [(= n 1) #true]
    [(not (= 0 (remainder n 3))) #false]
    [else (power-of-three? (quotient n 3))]))

(check-expect (power-of-three? 0) #false)
(check-expect (power-of-three? 1) #true)
(check-expect (power-of-three? 3) #true)
(check-expect (power-of-three? 9) #true)
(check-expect (power-of-three? 81) #true)
(check-expect (power-of-three? 12) #false)
(check-expect (power-of-three? 27) #true)
(check-expect (power-of-three? 30) #false)

(power-of-three? 81)
(power-of-three? 12)

;; ============================================================
;; P3 — GCD VIA THE EUCLIDEAN ALGORITHM
;;
;; (gcd-mine 24 18)
;;   (remainder 24 18) = 6  -> (gcd-mine 18 6)
;;   (remainder 18 6)  = 0  -> (gcd-mine 6 0)
;;   b = 0 -> 6
;;
;; Termination argument: measure = a + b; when a >= b the sum
;; strictly decreases (b + (a mod b) < 2b <= a + b), and if
;; a < b one step swaps the pair, after which every step
;; strictly decreases the sum; the sum is bounded below by 0.
;; ============================================================

;; gcd-mine : Nat Nat -> Nat
;; greatest common divisor of a and b (b >= 0, not both 0)
(define (gcd-mine a b)
  (cond
    [(= b 0) a]
    [else (gcd-mine b (remainder a b))]))

(check-expect (gcd-mine 24 18) 6)
(check-expect (gcd-mine 1071 462) 21)
(check-expect (gcd-mine 17 5) 1)
(check-expect (gcd-mine 100 0) 100)
(check-expect (gcd-mine 252 105) 21)

(gcd-mine 24 18)

;; ============================================================
;; P4 — COLLATZ-STEPS
;;
;; Collatz sequence: start at n; while n > 1, replace n by
;; n/2 if even, 3n+1 if odd. Count the steps to reach 1.
;;
;; (collatz-steps 3):  3 -> 10 -> 5 -> 16 -> 8 -> 4 -> 2 -> 1
;;                     7 steps
;;
;; TERMINATION — THE HONEST ANSWER: nobody knows. It is an open
;; mathematical problem (the Collatz conjecture) whether every
;; positive integer eventually reaches 1. The function is
;; correct for every input we can actually test — (collatz-steps
;; 27) = 111 — but NO decreasing measure is known, so no
;; termination argument can be given. This is the one function
;; in this unit that gets a free pass: the base case is n = 1,
;; and the recursion stops exactly when (and if) the sequence
;; hits 1.
;; ============================================================

;; collatz-steps : Nat -> Number
;; number of steps for n to reach 1 (n >= 1)
(define (collatz-steps n)
  (cond
    [(= n 1) 0]
    [(even? n) (add1 (collatz-steps (quotient n 2)))]
    [else (add1 (collatz-steps (add1 (* 3 n))))]))

(check-expect (collatz-steps 1) 0)
(check-expect (collatz-steps 2) 1)
(check-expect (collatz-steps 4) 2)
(check-expect (collatz-steps 3) 7)
(check-expect (collatz-steps 6) 8)
(check-expect (collatz-steps 27) 111)

(collatz-steps 27)
(collatz-steps 3)

;; ============================================================
;; P5 — ACCUMULATOR REWRITES OF SUM AND LENGTH
;;
;; Both are the same shape: carry the "answer so far" forward,
;; update it on the way IN, return it at the end. Tail
;; recursive — no pending (+ ...) frames.
;;
;; (sum-acc (list 1 2 3) 0)
;;   -> (sum-acc (list 2 3) 1)
;;   -> (sum-acc (list 3) 3)
;;   -> (sum-acc empty 6)
;;   -> 6
;; ============================================================

;; sum-acc : List-of-numbers Number -> Number
;; total of lst, added onto acc ("total so far")
(define (sum-acc lst acc)
  (cond
    [(empty? lst) acc]
    [else (sum-acc (rest lst) (+ acc (first lst)))]))

;; sum3 : List-of-numbers -> Number
;; total of lst (wrapper; initial accumulator = 0)
(define (sum3 lst) (sum-acc lst 0))

(check-expect (sum3 empty) 0)
(check-expect (sum3 (list 1 2 3)) 6)
(check-expect (sum3 (list 4 5 6)) 15)

(sum3 (list 1 2 3 4 5))

;; my-length-acc : List-of-any Number -> Number
;; length of lst, counted on top of acc ("count so far")
(define (my-length-acc lst acc)
  (cond
    [(empty? lst) acc]
    [else (my-length-acc (rest lst) (add1 acc))]))

;; my-length : List-of-any -> Number
;; length of lst (wrapper)
(define (my-length lst) (my-length-acc lst 0))

(check-expect (my-length empty) 0)
(check-expect (my-length (list "a" "b" "c")) 3)
(check-expect (my-length (list 1 2 3 4 5 6 7)) 7)

(my-length (list "a" "b" "c" "d"))

;; ============================================================
;; P6 — COUNT-UP (accumulator building a list, ascending)
;;
;; cons adds to the FRONT, so to end up with (list 1 2 ... n)
;; the element n must be consed FIRST. Visit n, n-1, ..., 1
;; and cons each onto the accumulator.
;;
;; (count-up 3)
;;   (count-up-acc 2 (cons 3 empty))
;;   (count-up-acc 2 (list 3))
;;   (count-up-acc 1 (cons 2 (list 3)))
;;   (count-up-acc 1 (list 2 3))
;;   (count-up-acc 0 (cons 1 (list 2 3)))
;;   (count-up-acc 0 (list 1 2 3))
;;   (list 1 2 3)
;; ============================================================

;; count-up-acc : Nat List-of-numbers -> List-of-numbers
;; cons n, n-1, ..., 1 onto the front of acc
(define (count-up-acc n acc)
  (cond
    [(= n 0) acc]
    [else (count-up-acc (sub1 n) (cons n acc))]))

;; count-up : Nat -> List-of-numbers
;; (list 1 2 ... n), or empty when n = 0
(define (count-up n) (count-up-acc n empty))

(check-expect (count-up 0) empty)
(check-expect (count-up 1) (list 1))
(check-expect (count-up 3) (list 1 2 3))
(check-expect (count-up 5) (list 1 2 3 4 5))

(count-up 5)

;; ============================================================
;; P7 — IS-POWER-OF? (generalization of power-of-two?)
;;
;; Is n a power of b? Divide by b while divisible; 1 -> yes.
;; Generative: the recursive argument (quotient n b) is
;; computed, not a structural subpiece of n.
;;
;; Termination argument: measure = n, divided by b >= 2 at
;; every recursive call, so n strictly decreases; base cases
;; 0 and 1 catch it.
;; ============================================================

;; is-power-of? : Nat Nat -> Boolean
;; is n a power of b? (n >= 0, b >= 2)
(define (is-power-of? n b)
  (cond
    [(= n 0) #false]
    [(= n 1) #true]
    [(not (= 0 (remainder n b))) #false]
    [else (is-power-of? (quotient n b) b)]))

(check-expect (is-power-of? 1 5) #true)
(check-expect (is-power-of? 81 3) #true)
(check-expect (is-power-of? 64 4) #true)
(check-expect (is-power-of? 128 4) #false)
(check-expect (is-power-of? 12 3) #false)
(check-expect (is-power-of? 1024 2) #true)
(check-expect (is-power-of? 0 2) #false)

(is-power-of? 81 3)
(is-power-of? 128 4)

;; ============================================================
;; P8 — BINARY SEARCH OVER A SORTED LIST
;;
;; Search the middle element; recurse into the left or right
;; half. The halves are GENERATED by splitting — this is the
;; unit's flagship generative example.
;;
;; (bsearch (list 1 3 5 7 9) 7)
;;   length 5, mid-pos 2, mid = 5.  7 > 5 -> right half
;;   (bsearch (drop-n (list 1 3 5 7 9) 3) 7)
;;   (bsearch (list 7 9) 7)
;;   length 2, mid-pos 1, mid = 9.  7 < 9 -> left half
;;   (bsearch (take-n (list 7 9) 1) 7)
;;   (bsearch (list 7) 7)
;;   length 1, mid-pos 0, mid = 7.  = -> #true
;;
;; Termination argument: measure = (length lst); both halves
;; are strictly shorter (left: mid-pos = floor(len/2) < len;
;; right: len - mid-pos - 1 < len), and the empty list is the
;; base case. Each call discards half the list, so the number
;; of calls is O(log2 n).
;; ============================================================

;; take-n : List-of-any Nat -> List-of-any
;; the first n elements of lst (requires n <= (length lst))
(define (take-n lst n)
  (cond
    [(= n 0) empty]
    [else (cons (first lst) (take-n (rest lst) (sub1 n)))]))

;; drop-n : List-of-any Nat -> List-of-any
;; everything after the first n elements of lst
(define (drop-n lst n)
  (cond
    [(= n 0) lst]
    [else (drop-n (rest lst) (sub1 n))]))

;; bsearch : List-of-numbers Number -> Boolean
;; is target in sorted lst? (requires: lst sorted ascending)
(define (bsearch lst target)
  (cond
    [(empty? lst) #false]
    [else
     (local [(define mid-pos (quotient (length lst) 2))
             (define mid (list-ref lst mid-pos))]
       (cond
         [(= mid target) #true]
         [(< target mid) (bsearch (take-n lst mid-pos) target)]
         [else (bsearch (drop-n lst (add1 mid-pos)) target)]))]))

(check-expect (bsearch empty 5) #false)
(check-expect (bsearch (list 1 3 5 7 9) 5) #true)
(check-expect (bsearch (list 1 3 5 7 9) 7) #true)
(check-expect (bsearch (list 1 3 5 7 9) 1) #true)
(check-expect (bsearch (list 1 3 5 7 9) 9) #true)
(check-expect (bsearch (list 1 3 5 7 9) 6) #false)
(check-expect (bsearch (list 1 3 5 7 9) 0) #false)
(check-expect (bsearch (list 5) 5) #true)
(check-expect (bsearch (list 5) 4) #false)

(bsearch (list 1 3 5 7 9) 7)
(bsearch (list 1 3 5 7 9) 6)

;; ============================================================
;; P9 — ALL SUBSETS
;;
;; Choice pattern: for the first element x, every subset either
;; excludes x (a subset of the rest) or includes it (x consed
;; onto a subset of the rest). Explore both branches.
;;
;; Termination argument: measure = (length lst); the recursion
;; is on (rest lst), strictly shorter; empty is the base case.
;; Answer count: 2^n — exponentially many, test on small lists.
;; ============================================================

;; add-x-to-each : Any List-of-lists -> List-of-lists
;; prepend x to every list in lsts
(define (add-x-to-each x lsts)
  (cond
    [(empty? lsts) empty]
    [else (cons (cons x (first lsts)) (add-x-to-each x (rest lsts)))]))

;; all-subsets : List-of-any -> List-of-lists
;; every subset of lst (order of the answers does not matter)
(define (all-subsets lst)
  (cond
    [(empty? lst) (list empty)]
    [else
     (local [(define without-first (all-subsets (rest lst)))]
       (append without-first (add-x-to-each (first lst) without-first)))]))

(check-expect (all-subsets empty) (list empty))
(check-expect (length (all-subsets (list 1 2 3))) 8)
(check-expect (length (all-subsets (list 1 2 3 4))) 16)
(check-expect (length (all-subsets (list 1 2 3 4 5 6))) 64)
(check-expect (member? empty (all-subsets (list 1 2 3))) #true)
(check-expect (member? (list 1 3) (all-subsets (list 1 2 3))) #true)

(length (all-subsets (list 1 2 3 4 5 6)))

;; Trace of (all-subsets (list 1 2)):
;;
;; (all-subsets (list 2))
;;   = append (all-subsets empty) (add-x-to-each 2 (all-subsets empty))
;;   = append (list empty) (list (list 2))
;;   = (list empty (list 2))
;; (all-subsets (list 1 2))
;;   = append (list empty (list 2)) (list (list 1) (list 1 2))
;;   = (list empty (list 2) (list 1) (list 1 2))
;;
;; ============================================================
;; P10 — FAST EXPONENTIATION
;;
;; b^0 = 1; b^n = (b^2)^(n/2) when n is even; b^n = b * b^(n-1)
;; when n is odd. O(log n) calls instead of O(n).
;;
;; (power-fast 2 10)
;;   10 even -> (power-fast 4 5)
;;   5 odd   -> (* 4 (power-fast 4 4))
;;   4 even  -> (power-fast 16 2)
;;   2 even  -> (power-fast 256 1)
;;   1 odd   -> (* 256 (power-fast 256 0))
;;   0       -> 1
;;   (* 256 1) = 256,  (* 4 256) = 1024
;;
;; Termination argument: measure = n; the even case halves it,
;; the odd case decrements it, so n strictly decreases at every
;; call and the base case n = 0 catches it.
;; ============================================================

;; power-fast : Number Nat -> Number
;; b to the n-th power via repeated squaring
(define (power-fast b n)
  (cond
    [(= n 0) 1]
    [(even? n) (power-fast (sqr b) (quotient n 2))]
    [else (* b (power-fast b (sub1 n)))]))

(check-expect (power-fast 2 0) 1)
(check-expect (power-fast 2 10) 1024)
(check-expect (power-fast 3 5) 243)
(check-expect (power-fast 2 20) 1048576)
(check-expect (power-fast 7 2) 49)
(check-expect (power-fast 10 5) 100000)

(power-fast 2 10)

;; ============================================================
;; P12 — MERGE SORT (challenge)
;;
;; Divide and conquer, generative to the core: split the list
;; in half, sort each half, merge the sorted halves. The halves
;; are GENERATED by splitting — not substructures of the list.
;;
;; Trace of (merge (list 1 3) (list 2)):
;;
;; (merge (list 1 3) (list 2))
;;   1 < 2  -> (cons 1 (merge (list 3) (list 2)))
;;   3 < 2? no -> (cons 1 (cons 2 (merge (list 3) empty)))
;;   l2 empty -> (cons 1 (cons 2 (list 3)))
;;   (list 1 2 3)
;;
;; Termination argument: merge-sort — measure (length lst); both
;; halves are strictly shorter whenever (length lst) >= 2
;; (half = floor(len/2) is between 1 and len-1), and lists of
;; length 0 or 1 are the base case. merge — measure
;; (length l1) + (length l2); every recursive call consumes one
;; element from one of the lists, so the sum strictly decreases
;; and the empty-list base cases catch it.
;; ============================================================

;; merge : List-of-numbers List-of-numbers -> List-of-numbers
;; merge two sorted lists into one sorted list
(define (merge l1 l2)
  (cond
    [(empty? l1) l2]
    [(empty? l2) l1]
    [(< (first l1) (first l2)) (cons (first l1) (merge (rest l1) l2))]
    [else (cons (first l2) (merge l1 (rest l2)))]))

(check-expect (merge empty empty) empty)
(check-expect (merge (list 1 3 5) empty) (list 1 3 5))
(check-expect (merge empty (list 2 4)) (list 2 4))
(check-expect (merge (list 1 3 5) (list 2 4 6)) (list 1 2 3 4 5 6))
(check-expect (merge (list 1 2 3) (list 1 2)) (list 1 1 2 2 3))

;; merge-sort : List-of-numbers -> List-of-numbers
;; sort lst ascending via divide-and-conquer
(define (merge-sort lst)
  (cond
    [(or (empty? lst) (empty? (rest lst))) lst]
    [else
     (local [(define half (quotient (length lst) 2))]
       (merge (merge-sort (take-n lst half))
              (merge-sort (drop-n lst half))))]))

(check-expect (merge-sort empty) empty)
(check-expect (merge-sort (list 7)) (list 7))
(check-expect (merge-sort (list 3 1 2)) (list 1 2 3))
(check-expect (merge-sort (list 5 4 3 2 1)) (list 1 2 3 4 5))
(check-expect (merge-sort (list 3 1 4 1 5 9 2 6)) (list 1 1 2 3 4 5 6 9))
(check-expect (merge-sort (list 9 8 7 6 5 4 3 2 1 0)) (list 0 1 2 3 4 5 6 7 8 9))

(merge-sort (list 3 1 4 1 5 9 2 6))
