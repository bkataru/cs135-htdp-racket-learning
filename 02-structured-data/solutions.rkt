#reader(lib "htdp-beginner-reader.ss" "lang")((modname solutions) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; ============================================================
;; Unit 02, Structured Data -- Solutions to all assignments
;; ============================================================
;; Run:  racket solutions.rkt
;; Each problem: data definition, solution, then top-level
;; expressions whose printed values are the CLI proof.

;; ============================================================
;; IN-CLASS PROBLEMS
;; ============================================================

;; ------------------------------------------------------------
;; Problem 1 (in-class): movie struct, newer?
;; ------------------------------------------------------------

(define-struct movie (title year rating))
;; A Movie is a (make-movie String Natural Number)
;; interp. title, release year, rating out of 10

(define m1 (make-movie "Arrival" 2016 8))
(define m2 (make-movie "Moon" 2009 9))
;; (movie-title m1) => "Arrival"
;; (movie-year m1) => 2016
;; (movie-rating m1) => 8

;; newer? : Movie Movie -> Boolean
;; Is movie a newer than movie b?
(define (newer? a b)
  (> (movie-year a) (movie-year b)))

(newer? m2 m1)
(newer? m1 m2)
(check-expect (newer? m2 m1) #false)
(check-expect (newer? m1 m2) #true)

;; ------------------------------------------------------------
;; Problem 2 (in-class): vector2, magnitude and add
;; ------------------------------------------------------------

(define-struct vector2 (x y))
;; A Vector2 is a (make-vector2 Number Number)
;; interp. a 2D vector with x and y components

;; vector-magnitude : Vector2 -> Number
;; Length of the vector, via Pythagoras.
(define (vector-magnitude v)
  (sqrt (+ (sqr (vector2-x v)) (sqr (vector2-y v)))))
(vector-magnitude (make-vector2 3 4))
(vector-magnitude (make-vector2 0 0))
(check-expect (vector-magnitude (make-vector2 3 4)) 5)
(check-expect (vector-magnitude (make-vector2 0 0)) 0)

;; vector-add : Vector2 Vector2 -> Vector2
;; Component-wise sum; returns a NEW vector.
(define (vector-add a b)
  (make-vector2 (+ (vector2-x a) (vector2-x b))
                (+ (vector2-y a) (vector2-y b))))
(vector-add (make-vector2 1 2) (make-vector2 3 4))
(check-expect (vector-add (make-vector2 1 2) (make-vector2 3 4)) (make-vector2 4 6))

;; ------------------------------------------------------------
;; Problem 3 (in-class): student, honor-roll?
;; ------------------------------------------------------------

(define-struct student (name gpa credits))
;; A Student is a (make-student String Number Natural)
;; interp. name, GPA (0.0 to 4.0), credits earned so far

;; honor-roll? : Student -> Boolean
;; Is s on the honor roll (GPA at least 3.5)?
(define (honor-roll? s)
  (>= (student-gpa s) 3.5))
(honor-roll? (make-student "Sam" 3.8 60))
(honor-roll? (make-student "Tara" 3.2 45))
(check-expect (honor-roll? (make-student "Sam" 3.8 60)) #true)
(check-expect (honor-roll? (make-student "Tara" 3.2 45)) #false)

;; ------------------------------------------------------------
;; Problem 4 (in-class): temperature-reading, Fahrenheit string
;; ------------------------------------------------------------

(define-struct temperature-reading (celsius location))
;; A TemperatureReading is a (make-temperature-reading Number String)
;; interp. temperature in degrees Celsius at a named location

;; celsius->fahrenheit : Number -> Number
;; Convert a Celsius temperature to Fahrenheit.
(define (celsius->fahrenheit c)
  (+ (* 9/5 c) 32))

;; reading->fahrenheit-string : TemperatureReading -> String
;; e.g. "68 F at Waterloo"
(define (reading->fahrenheit-string r)
  (string-append (number->string (celsius->fahrenheit (temperature-reading-celsius r)))
                 " F at " (temperature-reading-location r)))
(reading->fahrenheit-string (make-temperature-reading 20 "Waterloo"))
(reading->fahrenheit-string (make-temperature-reading 0 "Regina"))
(check-expect (reading->fahrenheit-string (make-temperature-reading 20 "Waterloo")) "68 F at Waterloo")
(check-expect (reading->fahrenheit-string (make-temperature-reading 0 "Regina")) "32 F at Regina")

;; ------------------------------------------------------------
;; Problem 5 (in-class): mixed data -- Shape area, three cases
;; ------------------------------------------------------------

(define-struct circle (radius))
(define-struct rect (width height))
(define-struct triangle (base height))
;; A Shape is one of:
;; - (make-circle Number)          -- radius
;; - (make-rect Number Number)     -- width, height
;; - (make-triangle Number Number) -- base, height
;;
;; skeleton (derived from the data definition):
;;   (define (area s)
;;     (cond
;;       [(circle? s) ... (circle-radius s) ...]
;;       [(rect? s) ... (rect-width s) (rect-height s) ...]
;;       [(triangle? s) ... (triangle-base s) (triangle-height s) ...]))

;; area : Shape -> Number
;; Area of the shape, per case.
(define (area s)
  (cond
    [(circle? s) (* pi (sqr (circle-radius s)))]
    [(rect? s) (* (rect-width s) (rect-height s))]
    [(triangle? s) (/ (* (triangle-base s) (triangle-height s)) 2)]))
(area (make-circle 2))
(area (make-rect 2 5))
(area (make-triangle 3 4))
(check-expect (area (make-rect 2 5)) 10)
(check-expect (area (make-triangle 3 4)) 6)
(check-within (area (make-circle 2)) 12.566 0.01)

;; ============================================================
;; HOMEWORK PROBLEMS
;; ============================================================

;; ------------------------------------------------------------
;; Problem 6 (homework): playing-card, card-name
;; ------------------------------------------------------------

(define-struct playing-card (rank suit))
;; A PlayingCard is a (make-playing-card Natural Symbol)
;; interp. rank 1..13 (1 = ace, 11 = jack, 12 = queen, 13 = king);
;; suit is one of 'spades 'hearts 'diamonds 'clubs

;; rank-name : Natural -> String
;; "Ace", "Jack", ..., or the rank's digits.
(define (rank-name r)
  (cond
    [(= r 1) "Ace"]
    [(= r 11) "Jack"]
    [(= r 12) "Queen"]
    [(= r 13) "King"]
    [else (number->string r)]))

;; card-name : PlayingCard -> String
;; e.g. "Queen of spades"
(define (card-name c)
  (string-append (rank-name (playing-card-rank c))
                 " of " (symbol->string (playing-card-suit c))))
(card-name (make-playing-card 12 'spades))
(card-name (make-playing-card 1 'hearts))
(card-name (make-playing-card 7 'clubs))
(check-expect (card-name (make-playing-card 12 'spades)) "Queen of spades")
(check-expect (card-name (make-playing-card 1 'hearts)) "Ace of hearts")
(check-expect (card-name (make-playing-card 7 'clubs)) "7 of clubs")

;; ------------------------------------------------------------
;; Problem 7 (homework): nested structs -- address inside person
;; ------------------------------------------------------------

(define-struct address (street city))
(define-struct person (name addr))
;; A Person is a (make-person String Address)
;; interp. a person with a name and a mailing address

(define ada (make-person "Ada"
                         (make-address "10 University Ave" "Waterloo")))
;; (person-name ada) => "Ada"
;; (person-addr ada) => (make-address "10 University Ave" "Waterloo")

;; person-city : Person -> String
;; The city from p's address, reaching through the nesting.
(define (person-city p)
  (address-city (person-addr p)))
(person-city ada)
(check-expect (person-city ada) "Waterloo")

;; person->string : Person -> String
;; e.g. "Ada lives at 10 University Ave, Waterloo"
(define (person->string p)
  (string-append (person-name p) " lives at "
                 (address-street (person-addr p)) ", "
                 (address-city (person-addr p))))
(person->string ada)
(check-expect (person->string ada) "Ada lives at 10 University Ave, Waterloo")

;; ------------------------------------------------------------
;; Problem 8 (homework): time, back and forth
;; ------------------------------------------------------------

(define-struct time (hours minutes))
;; A Time is a (make-time Natural Natural)
;; interp. hours 0..23 and minutes 0..59 (24-hour clock)

;; time->minutes : Time -> Natural
;; Minutes since midnight (0..1439).
(define (time->minutes t)
  (+ (* (time-hours t) 60) (time-minutes t)))
(time->minutes (make-time 1 30))
(time->minutes (make-time 23 59))
(time->minutes (make-time 0 0))
(check-expect (time->minutes (make-time 1 30)) 90)
(check-expect (time->minutes (make-time 23 59)) 1439)

;; minutes->time : Natural -> Time
;; Inverse of time->minutes; constructs a NEW time.
(define (minutes->time m)
  (make-time (quotient m 60) (remainder m 60)))
(minutes->time 90)
(minutes->time 1439)
(check-expect (minutes->time 90) (make-time 1 30))
(check-expect (minutes->time 1439) (make-time 23 59))

;; Bonus: how long between two times, as a Time.
;; time-between : Time Time -> Time
;; How long between a and b (assumes b is not before a).
(define (time-between a b)
  (minutes->time (- (time->minutes b) (time->minutes a))))
(time-between (make-time 9 0) (make-time 11 15))
(check-expect (time-between (make-time 9 0) (make-time 11 15)) (make-time 2 15))

;; ------------------------------------------------------------
;; Problem 9 (homework): mixed data -- Grade
;; ------------------------------------------------------------

(define-struct excused ())
;; A Grade is one of:
;; - Number          -- a score out of 100
;; - (make-excused)  -- the student was excused

;; grade->points : Grade -> Number
;; The numeric value of a grade (excused counts as 100).
(define (grade->points g)
  (cond
    [(number? g) g]
    [(excused? g) 100]))
(grade->points 88)
(grade->points (make-excused))
(check-expect (grade->points 88) 88)
(check-expect (grade->points (make-excused)) 100)

;; grade-status : Grade -> String
;; "pass" (>= 50), "fail" (< 50), or "excused".
(define (grade-status g)
  (cond
    [(number? g) (cond
                   [(>= g 50) "pass"]
                   [else "fail"])]
    [(excused? g) "excused"]))
(grade-status 72)
(grade-status 41)
(grade-status (make-excused))
(check-expect (grade-status 72) "pass")
(check-expect (grade-status 41) "fail")
(check-expect (grade-status (make-excused)) "excused")

;; ------------------------------------------------------------
;; Problem 10 (homework): mixed data -- TrafficSignal
;; ------------------------------------------------------------

;; A TrafficSignal is one of:
;; - 'red
;; - 'yellow
;; - 'green

;; safe-to-go? : TrafficSignal -> Boolean
;; Is it legal to drive through right now?
(define (safe-to-go? signal)
  (cond
    [(symbol=? signal 'green) #true]
    [else #false]))
(safe-to-go? 'green)
(safe-to-go? 'red)
(safe-to-go? 'yellow)
(check-expect (safe-to-go? 'green) #true)
(check-expect (safe-to-go? 'red) #false)

;; describe-signal : TrafficSignal -> String
;; What a driver should do at this signal.
(define (describe-signal signal)
  (cond
    [(symbol=? signal 'red) "stop"]
    [(symbol=? signal 'yellow) "slow down and prepare to stop"]
    [(symbol=? signal 'green) "go"]))
(describe-signal 'red)
(describe-signal 'yellow)
(describe-signal 'green)
(check-expect (describe-signal 'red) "stop")
(check-expect (describe-signal 'yellow) "slow down and prepare to stop")
(check-expect (describe-signal 'green) "go")

;; ------------------------------------------------------------
;; Problem 11 (homework): mixed data -- Tender
;; ------------------------------------------------------------

(define-struct card (issuer))
(define-struct check (amount))
;; A Tender is one of:
;; - 'cash
;; - (make-card String)    -- credit card; field is the issuer
;; - (make-check Number)   -- bank check; field is the amount
;;
;; The cash case must be asked with (symbol? t): symbol=? would
;; error on a card or check value (it demands two symbols).

;; tender-summary : Tender -> String
;; Human-readable description of the payment.
(define (tender-summary t)
  (cond
    [(symbol? t) "cash"]
    [(card? t) (string-append "card (" (card-issuer t) ")")]
    [(check? t) (string-append "check for $" (number->string (check-amount t)))]))
(tender-summary 'cash)
(tender-summary (make-card "Visa"))
(tender-summary (make-check 50))
(check-expect (tender-summary 'cash) "cash")
(check-expect (tender-summary (make-card "Visa")) "card (Visa)")
(check-expect (tender-summary (make-check 50)) "check for $50")

;; ------------------------------------------------------------
;; Problem 12 (homework, challenge): Vehicle toll booth
;; ------------------------------------------------------------

(define-struct sedan (make year plate))
(define-struct truck (make year plate axles))
(define-struct bike (make))
;; A Vehicle is one of:
;; - (make-sedan String Natural String)           -- make, year, plate
;; - (make-truck String Natural String Natural)   -- make, year, plate, axles
;; - (make-bike String)                           -- make
;;
;; skeleton (derived from the data definition):
;;   (define (toll-fee v)
;;     (cond
;;       [(sedan? v) ... (sedan-make v) (sedan-year v) (sedan-plate v) ...]
;;       [(truck? v) ... (truck-make v) (truck-year v) (truck-plate v) (truck-axles v) ...]
;;       [(bike? v) ... (bike-make v) ...]))
;;
;; toll-fee : Vehicle -> Number
;; Bridge toll: sedans $5, trucks $5 + $2 per extra axle beyond 2,
;; bicycles free. Assumption (documented): trucks have at least 2
;; axles, so the extra-axle charge is never negative.
(define (toll-fee v)
  (cond
    [(sedan? v) 5]
    [(truck? v) (+ 5 (* 2 (- (truck-axles v) 2)))]
    [(bike? v) 0]))
(toll-fee (make-sedan "Toyota" 2015 "ABC 123"))
(toll-fee (make-truck "Mack" 2012 "XYZ 999" 5))
(toll-fee (make-truck "Ford" 2019 "QRS 111" 2))
(toll-fee (make-bike "Trek"))
(check-expect (toll-fee (make-sedan "Toyota" 2015 "ABC 123")) 5)
(check-expect (toll-fee (make-truck "Mack" 2012 "XYZ 999" 5)) 11)
(check-expect (toll-fee (make-truck "Ford" 2019 "QRS 111" 2)) 5)
(check-expect (toll-fee (make-bike "Trek")) 0)

;; vehicle->string : Vehicle -> String
;; One-line description of the vehicle.
(define (vehicle->string v)
  (cond
    [(sedan? v) (string-append (sedan-make v) " sedan, plate "
                               (sedan-plate v))]
    [(truck? v) (string-append (truck-make v) " truck with "
                               (number->string (truck-axles v)) " axles")]
    [(bike? v) (string-append (bike-make v) " bicycle")]))
(vehicle->string (make-sedan "Toyota" 2015 "ABC 123"))
(vehicle->string (make-truck "Mack" 2012 "XYZ 999" 5))
(vehicle->string (make-bike "Trek"))
(check-expect (vehicle->string (make-bike "Trek")) "Trek bicycle")
