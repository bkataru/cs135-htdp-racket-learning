#reader(lib "htdp-beginner-reader.ss" "lang")((modname structs) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; ============================================================
;; Unit 02, Concept 1: Structs -- define-struct and friends
;; ============================================================
;; Run this file with:  racket 01-structs.rkt
;; Every top-level expression below prints its value; the
;; printed lines are the CLI proof that the file works.

;; ------------------------------------------------------------
;; 1. define-struct: one line, four functions
;; ------------------------------------------------------------

(define-struct point (x y))
;; A Point is a (make-point Number Number)
;; interp. an (x, y) location in 2D space
;; Fields: point-x, point-y

(make-point 3 4)            ; constructor
(point-x (make-point 3 4))  ; selector
(point-y (make-point 3 4))  ; selector
(point? (make-point 3 4))   ; predicate
(point? 5)                  ; predicate on the wrong kind of value
(point? "origin")

;; define-struct NAME (f1 f2 ...) auto-creates:
;;   make-NAME   -- constructor  (builds a struct value)
;;   NAME-f1 ... -- selectors    (pull a field back out)
;;   NAME?       -- predicate    (ask "is this a NAME?")

;; ------------------------------------------------------------
;; 2. Naming struct values with define
;; ------------------------------------------------------------

;; The WRONG way -- three loose values, nothing ties them together:
;;   (define book-title-1 "Dune")
;;   (define book-author-1 "Frank Herbert")
;;   (define book-pages-1 412)

(define origin (make-point 0 0))
(define p1 (make-point 3 4))
(define p2 (make-point 5 2))

(point-x p1)
(point-y p2)
(point? origin)
(equal? p1 (make-point 3 4))   ; same fields => equal structs

;; ------------------------------------------------------------
;; 3. Functions on structs: the design recipe in miniature
;; ------------------------------------------------------------

;; distance-from-origin : Point -> Number
;; Distance from p to (0, 0), via Pythagoras.
(define (distance-from-origin p)
  (sqrt (+ (sqr (point-x p)) (sqr (point-y p)))))

(distance-from-origin p1)   ; the classic 3-4-5 triangle: 5
(distance-from-origin origin)
(check-expect (distance-from-origin p1) 5)
(check-expect (distance-from-origin origin) 0)

;; midpoint : Point Point -> Point
;; The point exactly halfway between a and b.
(define (midpoint a b)
  (make-point (/ (+ (point-x a) (point-x b)) 2)
              (/ (+ (point-y a) (point-y b)) 2)))

(midpoint p1 p2)
(check-expect (midpoint p1 p2) (make-point 4 3))

;; translate : Point Number Number -> Point
;; p moved by dx along x and dy along y. Returns a NEW point.
(define (translate p dx dy)
  (make-point (+ (point-x p) dx)
              (+ (point-y p) dy)))

(translate p1 1 1)
(check-expect (translate origin 3 4) p1)

;; ------------------------------------------------------------
;; 4. A second struct: rect
;; ------------------------------------------------------------

(define-struct rect (width height))
;; A Rect is a (make-rect Number Number)
;; interp. an axis-aligned rectangle, width by height

(define r1 (make-rect 2 5))
(rect-width r1)
(rect-height r1)
(rect? r1)
(rect? p1)                  ; a point is not a rect

(define (rect-area r)
  (* (rect-width r) (rect-height r)))
(rect-area r1)
(check-expect (rect-area r1) 10)

(define (rect-perimeter r)
  (* 2 (+ (rect-width r) (rect-height r))))
(rect-perimeter r1)
(check-expect (rect-perimeter r1) 14)

(define (scale-rect r f)
  (make-rect (* (rect-width r) f) (* (rect-height r) f)))
(scale-rect r1 2)
(check-expect (scale-rect r1 2) (make-rect 4 10))

;; ------------------------------------------------------------
;; 5. A struct with string fields: book
;; ------------------------------------------------------------

(define-struct book (title author pages))
;; A Book is a (make-book String String Natural)
;; interp. title, author, and page count of a book

(define b1 (make-book "Dune" "Frank Herbert" 412))
(book-title b1)
(book-author b1)
(book-pages b1)
(book? b1)
(book? 42)

(define (book-summary b)
  (string-append (book-title b) " by " (book-author b)
                 " (" (number->string (book-pages b)) " pages)"))
(book-summary b1)
(check-expect (book-summary b1) "Dune by Frank Herbert (412 pages)")

(define (long-book? b)
  (> (book-pages b) 300))
(long-book? b1)
(check-expect (long-book? b1) #true)
(check-expect (long-book? (make-book "The Wasp Factory" "Iain Banks" 184)) #false)

;; ------------------------------------------------------------
;; 6. Structs holding structs: a segment of two points
;; ------------------------------------------------------------

(define-struct segment (start end))
;; A Segment is a (make-segment Point Point)
;; interp. a straight line from start to end

(define s1 (make-segment origin p1))
;; Picture the nesting -- a box inside a box:
;;   s1:  +------------------------------+
;;        | start:  +---------+           |
;;        |         | x: 0    |           |
;;        |         | y: 0    |           |
;;        |         +---------+           |
;;        | end:    +---------+           |
;;        |         | x: 3    |           |
;;        |         | y: 4    |           |
;;        |         +---------+           |
;;        +------------------------------+
(segment-start s1)
(segment-end s1)
(point-x (segment-start s1))   ; reach through the nesting
(point-y (segment-end s1))
(segment? s1)

(define (segment-length s)
  (sqrt (+ (sqr (- (point-x (segment-end s)) (point-x (segment-start s))))
           (sqr (- (point-y (segment-end s)) (point-y (segment-start s)))))))
(segment-length s1)
(check-expect (segment-length s1) 5)
(check-expect (segment-length (make-segment (make-point 1 1) (make-point 1 1))) 0)

;; Reuse: a segment's midpoint IS the midpoint of its endpoints.
(define (segment-midpoint s)
  (midpoint (segment-start s) (segment-end s)))
(segment-midpoint s1)
(check-expect (segment-midpoint s1) (make-point 1.5 2))

(define (segment-longer? a b)
  (> (segment-length a) (segment-length b)))
(segment-longer? s1 (make-segment origin (make-point 1 1)))
(check-expect (segment-longer? s1 (make-segment origin (make-point 1 1))) #true)

;; ------------------------------------------------------------
;; 7. A struct with one field: circle
;; ------------------------------------------------------------

(define-struct circle (radius))
;; A Circle is a (make-circle Number)
;; interp. a circle whose radius is the field

(define c1 (make-circle 2))
(circle-radius c1)
(circle? c1)

(define (circle-area c)
  (* pi (sqr (circle-radius c))))
(circle-area c1)
(check-within (circle-area c1) 12.566 0.01)

(define (circle-circumference c)
  (* 2 pi (circle-radius c)))
(circle-circumference c1)
(check-within (circle-circumference c1) 12.566 0.01)

;; ------------------------------------------------------------
;; 8. Structs are immutable values: build new ones
;; ------------------------------------------------------------

(define-struct employee (name salary department))
;; An Employee is a (make-employee String Number String)
;; interp. name, yearly salary in dollars, department name

(define e1 (make-employee "Rao" 75000 "Engineering"))
(employee-name e1)
(employee-salary e1)
(employee-department e1)
(employee? e1)
(employee? "Rao")

;; raise-salary : Employee Number -> Employee
;; e with its salary raised by percent (e.g. 10 means +10%).
;; The original e1 is untouched -- we return a NEW employee.
(define (raise-salary e percent)
  (make-employee (employee-name e)
                 (* (employee-salary e) (+ 1 (/ percent 100)))
                 (employee-department e)))
(raise-salary e1 10)
(employee-salary e1)                 ; still 75000
(check-expect (employee-salary (raise-salary e1 10)) 82500)

;; ------------------------------------------------------------
;; 9. The generated names, side by side
;; ------------------------------------------------------------

;; | define-struct       | constructor      | selectors                              | predicate |
;; | point (x y)         | make-point       | point-x point-y                        | point?    |
;; | rect (width height) | make-rect        | rect-width rect-height                 | rect?     |
;; | book (t a p)        | make-book        | book-title book-author book-pages      | book?     |
;; | segment (s e)       | make-segment     | segment-start segment-end              | segment?  |
;; | circle (radius)     | make-circle      | circle-radius                          | circle?   |
;; | employee (n s d)    | make-employee    | employee-name employee-salary          | employee? |
;; |                     |                  |   employee-department                  |           |
