#reader(lib "htdp-intermediate-lambda-reader.ss" "lang")((modname history-demo) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; ============================================================
;; 09-history/solutions.rkt
;; Unit 09 (History of Computer Science): verified demo + the
;; code portions of the assignment answers.
;; Language: ISL+ (intermediate student with lambda)
;;
;; Two small "history machines" built entirely from the tools
;; Aaron already owns from Units 01-08 (structs, cond, lambda,
;; and structural recursion):
;;   Part 1: Church numerals and the lambda calculus, live
;;   Part 2: a 2-state busy beaver, a Turing machine, live
;;
;; CLI proof: the printed values at the end ARE the expected
;; outputs. The check-expects are kept for DrRacket only.
;; ============================================================

;; ------------------------------------------------------------
;; PART 1: Church numerals, numbers as functions
;; ------------------------------------------------------------
;; In Alonzo Church's lambda calculus (1936) there are no
;; numbers, no booleans, no structs, no lists. The ONLY things
;; that exist are:
;;     (1) a variable:            x
;;     (2) creating a function:   (lambda (x) body)
;;     (3) applying a function:   (f arg)
;;
;; A number n is encoded as a function that "applies f to x,
;; exactly n times":
;;   zero  = (lambda (f) (lambda (x) x))            ; 0 times
;;   one   = (lambda (f) (lambda (x) (f x)))        ; 1 time
;;   two   = (lambda (f) (lambda (x) (f (f x))))    ; 2 times

(define church-zero (lambda (f) (lambda (x) x)))
(define church-one  (lambda (f) (lambda (x) (f x))))
(define church-two  (lambda (f) (lambda (x) (f (f x)))))

;; The only way to "see" a Church numeral from Racket is to
;; feed it a function and a starting value. (add1, 0) works:
((church-zero add1) 0)   ; expect 0
((church-one add1) 0)    ; expect 1
((church-two add1) 0)    ; expect 2

;; church-to-nat: ChurchNumeral -> Natural
;; converts a Church numeral back into a plain Racket number
(define (church-to-nat n)
  ((n add1) 0))

(church-to-nat church-zero)   ; expect 0
(church-to-nat church-two)    ; expect 2

;; successor: n+1 means "apply f one more time than n does"
;;   succ n = (lambda (f) (lambda (x) (f ((n f) x))))
(define (church-succ n)
  (lambda (f) (lambda (x) (f ((n f) x)))))

(define church-three (church-succ church-two))
(define church-four  (church-succ church-three))

(church-to-nat church-three)  ; expect 3
(church-to-nat church-four)   ; expect 4

;; addition: apply f n times, then m more times
;;   add m n = (lambda (f) (lambda (x) ((m f) ((n f) x))))
(define (church-add m n)
  (lambda (f) (lambda (x) ((m f) ((n f) x)))))

(church-to-nat (church-add church-two church-three))  ; expect 5
(church-to-nat (church-add church-zero church-four))  ; expect 4

;; multiplication: compose f-m with itself n times
;;   mult m n = (lambda (f) (m (n f)))
(define (church-mult m n)
  (lambda (f) (m (n f))))

(church-to-nat (church-mult church-two church-three))  ; expect 6
(church-to-nat (church-mult church-zero church-four))  ; expect 0

;; exponentiation: m^n = (n m). That's it: numbers ARE
;; functions, so "raising to a power" is literally "applying
;; m to itself n times". No special machinery needed.
(define (church-pow m n)
  (n m))

(church-to-nat (church-pow church-two church-three))  ; expect 8
(church-to-nat (church-pow church-three church-two))  ; expect 9

;; check-expects for Part 1 (DrRacket only; CLI proof above)
(check-expect (church-to-nat church-zero) 0)
(check-expect (church-to-nat (church-succ church-three)) 4)
(check-expect (church-to-nat (church-add church-two church-three)) 5)
(check-expect (church-to-nat (church-mult church-two church-three)) 6)
(check-expect (church-to-nat (church-pow church-two church-three)) 8)

;; ------------------------------------------------------------
;; PART 2: A tiny Turing machine (the 2-state busy beaver)
;; ------------------------------------------------------------
;; A Turing machine (Alan Turing, 1936) has:
;;    - a tape of cells, each holding a symbol
;;    - a read/write head over exactly one cell
;;    - a state
;;    - a transition table: given (state, symbol-read) it says
;;      what to write, which way to move, and what state to enter
;;
;; In CS135 terms: the transition table is a cond, and running
;; the machine is structural recursion. "Does it halt?" is the
;; halting problem, and the termination arguments you write in
;; the design recipe are exactly how you answer it for a
;; specific program.

;; A Tape is (make-tape (listof 0-or-1) (listof 0-or-1))
;; (make-tape left right):
;;    left  = cells to the LEFT of the head, stored REVERSED
;;            ((first left) is the cell right next to the head)
;;    right = cells from the head RIGHTWARD, head cell first
;; Cells are 0 (blank) or 1. The tape is conceptually infinite;
;; the lists grow with extra 0s as the head wanders outward.
(define-struct tape (left right))

;; A Move is (make-move Number Symbol Symbol)
;; (make-move written-cell next-state direction)
;; where direction is 'L, 'R, or the special state 'HALT
(define-struct move (write state dir))

;; read-cell: Tape -> Number
;; the symbol under the head (0 if the head is off the edge)
(define (read-cell t)
  (cond
    [(empty? (tape-right t)) 0]
    [else (first (tape-right t))]))

;; write-cell: Tape Number -> Tape
;; replaces the cell under the head with v
(define (write-cell t v)
  (cond
    [(empty? (tape-right t)) (make-tape (tape-left t) (list v))]
    [else (make-tape (tape-left t) (cons v (rest (tape-right t))))]))

;; move-head: Tape Symbol -> Tape
;; moves the head one cell left or right; if the head leaves
;; the stored tape, the fresh cell is blank (0)
(define (move-head t dir)
  (cond
    [(symbol=? dir 'R) (make-tape (cons (read-cell t) (tape-left t))
                                  (if (empty? (tape-right t))
                                      empty
                                      (rest (tape-right t))))]
    [else              (make-tape (if (empty? (tape-left t))
                                      empty
                                      (rest (tape-left t)))
                                  (cons (if (empty? (tape-left t))
                                            0
                                            (first (tape-left t)))
                                        (tape-right t)))]))

;; transition: Symbol Number -> Move
;; The transition table of the champion 2-state, 2-symbol busy
;; beaver (found by Shen Lin in 1963 for Tibor Radó's 1962 game).
;; Started on a blank tape in state A it writes four 1s and halts,
;; the most work ANY 2-state machine can do before halting.
;; The blank cell is 0.
(define (transition state cell)
  (cond
    [(and (symbol=? state 'A) (= cell 0)) (make-move 1 'B 'R)]
    [(and (symbol=? state 'A) (= cell 1)) (make-move 1 'B 'L)]
    [(and (symbol=? state 'B) (= cell 0)) (make-move 1 'A 'L)]
    [else                                 (make-move 1 'HALT 'R)]))

;; snapshot: Tape -> (listof Number)
;; a readable picture of the tape as one flat list
(define (snapshot t)
  (append (reverse (tape-left t)) (tape-right t)))

;; count-ones: (listof Number) -> Number
;; how many 1s are on the tape (cells are only 0 or 1)
(define (count-ones lst)
  (cond
    [(empty? lst) 0]
    [else (+ (first lst) (count-ones (rest lst)))]))

;; machine-trace: (Symbol Number -> Move) Symbol Tape
;;               -> (listof (list Symbol (listof Number)))
;; records (state, tape-snapshot) before each step, and stops
;; as soon as the machine reaches the state 'HALT
(define (machine-trace trans state tape)
  (cond
    [(symbol=? state 'HALT) empty]
    [else (local [(define mv (trans state (read-cell tape)))]
            (cons (list state (snapshot tape))
                  (machine-trace trans
                                 (move-state mv)
                                 (move-head (write-cell tape (move-write mv))
                                       (move-dir mv)))))]))

;; Run the busy beaver from a completely blank tape in state A.
(define bb-start (make-tape empty empty))
(define bb-trace (machine-trace transition 'A bb-start))

(length bb-trace)                     ; expect 6 steps
(count-ones (first (rest (first (reverse bb-trace)))))  ; expect 4 ones left behind

bb-trace  ; the full run: each step's state and tape picture

;; check-expects for Part 2 (DrRacket only; CLI proof above)
(check-expect (read-cell (make-tape empty empty)) 0)
(check-expect (transition 'A 0) (make-move 1 'B 'R))
(check-expect (transition 'B 1) (make-move 1 'HALT 'R))
(check-expect (length bb-trace) 6)
(check-expect (count-ones (first (rest (first (reverse bb-trace))))) 4)

;; ------------------------------------------------------------
;; PART 3: Assignment solutions (H10, H11)
;; ------------------------------------------------------------

;; H10 signatures (assignment spec, verbatim)
;; church-succ : ChurchNumeral -> ChurchNumeral
;; church-add  : ChurchNumeral ChurchNumeral -> ChurchNumeral
;; church-mult : ChurchNumeral ChurchNumeral -> ChurchNumeral
;; church-pow  : ChurchNumeral ChurchNumeral -> ChurchNumeral
;; church-to-nat : ChurchNumeral -> Natural

;; H10: the Church numeral for 5, built by repeated succ
(define church-five
  (church-succ (church-succ (church-succ (church-succ (church-succ church-zero))))))

(church-to-nat church-five)                        ; expect 5
(church-to-nat (church-add church-five church-five))   ; expect 10
(church-to-nat (church-mult church-five church-five))  ; expect 25
(church-to-nat (church-pow church-five church-two))    ; expect 25

;; H10 stretch: 0^0 under Church's encoding. (church-zero church-zero)
;; is the identity function, so feeding it add1 and 0 gives (add1 0) = 1.
;; Meanwhile 0^n (n > 0) is 0 and m^0 (m > 0) is 1, the combinatorial
;; convention, for free.
(church-to-nat (church-pow church-zero church-zero))  ; expect 1
(church-to-nat (church-pow church-zero church-two))   ; expect 0
(church-to-nat (church-pow church-two church-zero))   ; expect 1

;; H11: a 3-state machine that writes exactly three 1s and halts.
;; States P, Q, R each remember "how many 1s have been written":
;;   P: none yet (or checking that writing is done)
;;   Q: one written
;;   R: two written; after writing the third it turns around,
;;      sees a 1 in state P, and halts.
(define (my-transition state cell)
  (cond
    [(and (symbol=? state 'P) (= cell 0)) (make-move 1 'Q 'R)]
    [(and (symbol=? state 'Q) (= cell 0)) (make-move 1 'R 'R)]
    [(and (symbol=? state 'R) (= cell 0)) (make-move 1 'P 'L)]
    [(and (symbol=? state 'P) (= cell 1)) (make-move 1 'HALT 'R)]
    [else                                 (make-move cell 'HALT 'R)]))

(define my-trace (machine-trace my-transition 'P (make-tape empty empty)))

(length my-trace)                                  ; expect 4 steps
(count-ones (first (rest (first (reverse my-trace)))))  ; expect 3 ones

my-trace  ; (list (list 'P '()) (list 'Q (list 1)) (list 'R (list 1 1)) (list 'P (list 1 1 1)))

;; check-expects for Part 3 (DrRacket only; CLI proof above)
(check-expect (church-to-nat church-five) 5)
(check-expect (church-to-nat (church-add church-five church-five)) 10)
(check-expect (church-to-nat (church-mult church-five church-five)) 25)
(check-expect (church-to-nat (church-pow church-five church-two)) 25)
(check-expect (length my-trace) 4)
(check-expect (count-ones (first (rest (first (reverse my-trace))))) 3)

;; ------------------------------------------------------------
;; PART 4: Course-connection demos quoted in the .md files
;; ------------------------------------------------------------

;; The 1890 census card as a struct (from 01-early-computing.md):
;; one card = one record; a stack of cards = a list; "tabulating"
;; = filtering and counting. Hollerith's machine, in three lines.
;; A Person-Card is (make-person-card Natural Symbol Symbol Symbol)
(define-struct person-card (age sex occupation state))
(define deck
  (list (make-person-card 30 'male 'farmer 'NY)
        (make-person-card 30 'female 'teacher 'OH)
        (make-person-card 45 'male 'farmer 'NY)))
;; count the 30-year-olds, like Hollerith's tabulator
(length (filter (lambda (c) (= (person-card-age c) 30)) deck))  ; expect 2

;; Lexical scope: the closure demo (from 03-connections.md). n is
;; captured where the lambda is WRITTEN, not where it is called.
(define (make-adder n)
  (lambda (x) (+ x n)))
(define add5 (make-adder 5))
(add5 10)  ; expect 15
(add5 0)   ; expect 5

;; A mutual-recursion "state machine" (from answers.md H8): state-a
;; and state-b pass the tape back and forth, consuming one cell per
;; step, until the tape is empty, a Turing machine's state table
;; written as two functions.
(define (state-a tape)
  (cond
    [(empty? tape) 'halt]
    [else (state-b (rest tape))]))
(define (state-b tape)
  (cond
    [(empty? tape) 'halt]
    [else (state-a (rest tape))]))
(state-a (list 1 2 3))   ; expect 'halt
(state-b (list 1 2 3))   ; expect 'halt
