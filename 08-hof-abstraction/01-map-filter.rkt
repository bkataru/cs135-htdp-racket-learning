#reader(lib "htdp-intermediate-lambda-reader.ss" "lang")((modname hof01) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =========================================================
;; 01-map-filter.rkt — map and filter (ISL+)
;; Pair with 01-map-filter.md.  Run:  racket 01-map-filter.rkt
;; Every top-level expression below prints its value when the
;; file runs; those printed values are the CLI proof.  The
;; check-expect lines are kept for DrRacket teaching value only.
;; =========================================================

;; ---------------------------------------------------------
;; Section 1 — Review: hand-written recursion (unit 05)
;; ---------------------------------------------------------

;; double-all : List-of-Number -> List-of-Number
;; produces a new list with every element doubled
(define (double-all lst)
  (cond
    [(empty? lst) empty]
    [else (cons (* 2 (first lst)) (double-all (rest lst)))]))

(check-expect (double-all empty) empty)
(check-expect (double-all (list 1 2 3)) (list 2 4 6))

;; all-caps : List-of-String -> List-of-String
;; produces a new list with every string upper-cased
(define (all-caps lst)
  (cond
    [(empty? lst) empty]
    [else (cons (string-upcase (first lst)) (all-caps (rest lst)))]))

(check-expect (all-caps (list "hi" "yo")) (list "HI" "YO"))

;; count-evens : List-of-Number -> Number
;; produces how many elements of lst are even
(define (count-evens lst)
  (cond
    [(empty? lst) 0]
    [else (if (even? (first lst))
              (+ 1 (count-evens (rest lst)))
              (count-evens (rest lst)))]))

(check-expect (count-evens (list 1 2 3 4 5 6)) 3)

;; keep-positives : List-of-Number -> List-of-Number
;; produces the sublist of lst containing only the positive elements
(define (keep-positives lst)
  (cond
    [(empty? lst) empty]
    [else (if (positive? (first lst))
              (cons (first lst) (keep-positives (rest lst)))
              (keep-positives (rest lst)))]))

(check-expect (keep-positives (list -1 2 -3 4)) (list 2 4))

;; ---------------------------------------------------------
;; Section 2 — The derivation: parameterize what changes
;; ---------------------------------------------------------
;; Question: what if we want to SQUARE every element instead of
;; doubling it?  Copy double-all, change ONE line:

;; square-all : List-of-Number -> List-of-Number
;; produces a new list with every element squared
(define (square-all lst)
  (cond
    [(empty? lst) empty]
    [else (cons (sqr (first lst)) (square-all (rest lst)))]))

(check-expect (square-all (list 1 2 3)) (list 1 4 9))

;; double-all and square-all are IDENTICAL except the operation
;; applied to the first element:  (* 2 ...)  vs  (sqr ...)
;;
;;   double-all:  (cons (* 2 (first lst)) (double-all (rest lst)))
;;   square-all:  (cons (sqr (first lst)) (square-all (rest lst)))
;;
;; THE ONLY THING THAT CHANGES IS THE OPERATION.
;; Abstraction move: make the operation a parameter, so the
;; recursion is written once and reused for every operation:

;; list-transform : (X -> Y) List-of-X -> List-of-Y
;; produces a new list by applying f to every element of lst
(define (list-transform f lst)
  (cond
    [(empty? lst) empty]
    [else (cons (f (first lst)) (list-transform f (rest lst)))]))

(check-expect (list-transform (lambda (x) (* 2 x)) (list 1 2 3)) (list 2 4 6))
(check-expect (list-transform sqr (list 1 2 3)) (list 1 4 9))
(check-expect (list-transform string-upcase (list "hi" "yo")) (list "HI" "YO"))

;; ---------------------------------------------------------
;; Section 3 — map: the built-in version of list-transform
;; ---------------------------------------------------------
;; map is the exact same computation, shipped with the language.
;; From now on, "transform every element" means map, not recursion.

(map sqr (list 1 2 3 4))                     ; => (list 1 4 9 16)
(map (lambda (x) (* 2 x)) (list 1 2 3))      ; => (list 2 4 6)
(map (lambda (x) (+ 10 x)) (list 1 2 3))     ; => (list 11 12 13)

;; The lambda is the anonymous per-element operation.  No define,
;; no recursion — one expression per computation.

;; map works on ANY data type; the elements just have to match the
;; function's input type:

(map string-upcase (list "racket" "bsl" "is" "fun"))
;; => (list "RACKET" "BSL" "IS" "FUN")

(map string-length (list "a" "bb" "ccc"))    ; => (list 1 2 3)
(map number->string (list 1 2 3))            ; => (list "1" "2" "3")

;; struct accessors are functions too, so they plug straight into map:
(define-struct point (x y))
(define pts (list (make-point 3 4) (make-point -1 7) (make-point 0 0)))
(map point-x pts)                            ; => (list 3 -1 0)
(map point-y pts)                            ; => (list 4 7 0)

;; Two invariants worth stating out loud:
;;   - (length (map f lst)) = (length lst)   map never changes the size
;;   - order is preserved: the i-th output is (f (i-th input))
(length (map sqr (list 1 2 3 4 5)))          ; => 5   same size as input

;; ---------------------------------------------------------
;; Section 4 — filter: keep the elements that pass a test
;; ---------------------------------------------------------
;; map transforms EVERY element.  What if we want to KEEP only some?
;; Same story as map: hand-written versions differ only in the TEST.

;; keep-evens : List-of-Number -> List-of-Number
;; produces the sublist containing only the even elements
(define (keep-evens lst)
  (cond
    [(empty? lst) empty]
    [else (if (even? (first lst))
              (cons (first lst) (keep-evens (rest lst)))
              (keep-evens (rest lst)))]))

(check-expect (keep-evens (list 1 2 3 4 5 6)) (list 2 4 6))

;; keep-long-strings : List-of-String -> List-of-String
;; produces the sublist of strings with length > 3
(define (keep-long-strings lst)
  (cond
    [(empty? lst) empty]
    [else (if (> (string-length (first lst)) 3)
              (cons (first lst) (keep-long-strings (rest lst)))
              (keep-long-strings (rest lst)))]))

(check-expect (keep-long-strings (list "a" "abcd" "ab" "abcde"))
              (list "abcd" "abcde"))

;; The only thing that changes is the TEST:
;;   keep-evens:        (even? (first lst))
;;   keep-long-strings: (> (string-length (first lst)) 3)
;; Parameterize the test:

;; list-keep : (X -> Boolean) List-of-X -> List-of-X
;; produces the sublist of lst whose elements pass the keep? test
(define (list-keep keep? lst)
  (cond
    [(empty? lst) empty]
    [else (if (keep? (first lst))
              (cons (first lst) (list-keep keep? (rest lst)))
              (list-keep keep? (rest lst)))]))

(check-expect (list-keep positive? (list -1 2 -3 4)) (list 2 4))
(check-expect (list-keep even? (list 1 2 3 4 5 6)) (list 2 4 6))

;; list-keep IS the built-in filter:

(filter positive? (list -1 2 -3 4))          ; => (list 2 4)
(filter even? (list 1 2 3 4 5 6))            ; => (list 2 4 6)

;; filter with a lambda predicate:
(filter (lambda (s) (> (string-length s) 3))
        (list "a" "abcd" "ab" "abcde"))      ; => (list "abcd" "abcde")

;; The predicate MUST return a boolean; filter keeps exactly the
;; elements for which it is #true.

;; filter + length = counting, in one line, no recursion:
(define (count-evens-v2 lst) (length (filter even? lst)))
(check-expect (count-evens-v2 (list 1 2 3 4 5 6)) 3)

(define (count-long-strings lst)
  (length (filter (lambda (s) (> (string-length s) 3)) lst)))
(check-expect (count-long-strings (list "a" "abcd" "ab" "abcde")) 2)

;; ---------------------------------------------------------
;; Section 5 — chaining: filter then map (and the other order)
;; ---------------------------------------------------------
;; The output of one HOF is a list, so it is the input of the next.
;; The pipeline reads left to right: filter narrows, map transforms.

;; keep only the even numbers, then square each survivor:
(map sqr (filter even? (list 1 2 3 4 5 6)))  ; => (list 4 16 36)

;; upcase only the long words:
(map string-upcase
     (filter (lambda (s) (> (string-length s) 3))
             (list "hi" "hello" "yo" "world")))  ; => (list "HELLO" "WORLD")

;; ORDER MATTERS.  filter-then-map and map-then-filter test different
;; values.  abs "kills" negativity, so the order flips the answer:
(map abs (filter negative? (list -3 -1 2 4)))   ; => (list 3 1)
(filter negative? (map abs (list -3 -1 2 4)))   ; => empty

;; ---------------------------------------------------------
;; Section 6 — gotchas in the wild (these DO error — comments only)
;; ---------------------------------------------------------
;; (1) map/filter take the FUNCTION first, the list second:
;;       (map sqr (list 1 2 3))    correct
;;       (map (list 1 2 3) sqr)    error: a list is not a function
;;
;; (2) map calls (f elem) with ONE argument, so the lambda must have
;;     exactly one parameter:
;;       (map (lambda (x y) (+ x y)) (list 1 2))   error: arity mismatch
;;
;; (3) filter's argument must produce a Boolean:
;;       (filter sqr (list 1 2 3))   error: sqr returns a number
;;
;; (4) map and filter NEVER mutate the original list; they build new
;;     ones.  If you ignore the result, nothing happens.
;;
;; (5) if the shape is "transform every element" -> map;
;;     if the shape is "keep the ones that pass a test" -> filter.
;;     Using recursion for either is now dead weight.

;; check-error keeps the two most common mistakes testable in
;; DrRacket (they raise errors at runtime, so they live here):
(check-error (map (list 1 2 3) sqr))
(check-error (map (lambda (x y) (+ x y)) (list 1 2)))

;; ---------------------------------------------------------
;; Section 7 — CLI proof: these values print when the file runs
;; ---------------------------------------------------------
(double-all (list 1 2 3))                ; expect (list 2 4 6)
(square-all (list 1 2 3))                ; expect (list 1 4 9)
(list-transform (lambda (x) (* 2 x)) (list 1 2 3)) ; expect (list 2 4 6)
(map sqr (list 1 2 3 4))                 ; expect (list 1 4 9 16)
(map (lambda (x) (+ 10 x)) (list 1 2 3)) ; expect (list 11 12 13)
(map string-upcase (list "racket" "bsl" "is" "fun")) ; expect (list "RACKET" "BSL" "IS" "FUN")
(map number->string (list 1 2 3))        ; expect (list "1" "2" "3")
(map point-x pts)                        ; expect (list 3 -1 0)
(length (map sqr (list 1 2 3 4 5)))      ; expect 5
(filter positive? (list -1 2 -3 4))      ; expect (list 2 4)
(filter even? (list 1 2 3 4 5 6))        ; expect (list 2 4 6)
(filter (lambda (s) (> (string-length s) 3))
        (list "a" "abcd" "ab" "abcde"))  ; expect (list "abcd" "abcde")
(count-evens-v2 (list 1 2 3 4 5 6))      ; expect 3
(map sqr (filter even? (list 1 2 3 4 5 6))) ; expect (list 4 16 36)
(map abs (filter negative? (list -3 -1 2 4))) ; expect (list 3 1)
(filter negative? (map abs (list -3 -1 2 4))) ; expect empty
