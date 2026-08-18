# Unit 02 — Structured Data: Answers

Full solutions to all twelve problems in `assignments.md`, with reasoning and
substitution traces for the tricky ones. The code below is copied verbatim
from `solutions.rkt` — every expression in that file has been run with
`racket solutions.rkt` (exit 0) and the printed values are shown next to each
problem's solution. **Do the problems first** — the reasoning here is worth
nothing if you haven't felt the confusion.

**How to read each solution.** Data definition → signature/purpose → code →
what it prints. For mixed-data problems I show the template derivation the way
you should write it in your own files: the `cond` skeleton comes straight from
the "one of" comment.

---

## Problem 1 — `movie` and `newer?`

```racket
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
```

**Why.** The function consumes two structs, so its body can only see their
fields through selectors. The only field that matters for "newer" is `year`,
so the body is one comparison of two selector calls. Nothing else is touched.
Output: `#false`, `#true`. Note that `(newer? m2 m1)` is `#false` — 2009 is
not after 2016 — which is exactly the trap: get the argument order right, and
test both directions (two `check-expect`s catch the swap).

## Problem 2 — `vector2`: magnitude and addition

```racket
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
```

**Why.** Two distinct shapes of struct function in one problem:

- `vector-magnitude` *consumes* a struct: selectors in, number out. The
  signature tells you the answer is a `Number`, so the body ends in a numeric
  expression, not a constructor.
- `vector-add` *produces* a struct: the signature says the answer is a
  `Vector2`, so the body **must end in `make-vector2`**. The inputs are only
  read via selectors — `a` and `b` are unchanged (immutability). This is the
  same "read the old, build the new" pattern as `translate` and `raise-salary`
  from the lesson.

Output: `5`, `0`, `(make-vector2 4 6)`.

## Problem 3 — `student` and `honor-roll?`

```racket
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
```

**Why.** One selector, one comparison. The interesting choice: `>=` not `>` —
"at least 3.5" includes exactly 3.5. Boundary values are where graders live;
add a `(make-student "X" 3.5 0)` test mentally and confirm `#true` is the
right answer. Output: `#true`, `#false`.

## Problem 4 — `temperature-reading` to a Fahrenheit string

```racket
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
```

**Why.** Two lessons:

1. **Split the pure conversion from the formatting.** `celsius->fahrenheit`
   is a plain number function — easier to test, reusable later. The struct
   function then just *composes*: convert the field, stringify, append.
2. **`9/5` is exact.** Racket keeps fractions exact, so `(* 9/5 20)` is `36`
   exactly, `(+ 36 32)` is `68` — no `67.99999999` in sight. Using `1.8`
   would make the result inexact; the course style (and CS135 marking) prefers
   exact rationals where they exist.

**Trace** of `(reading->fahrenheit-string (make-temperature-reading 20 "Waterloo"))`:

| Step | Expression |
|---|---|
| 1 | `(reading->fahrenheit-string (make-temperature-reading 20 "Waterloo"))` |
| 2 | `(string-append (number->string (celsius->fahrenheit 20)) " F at " "Waterloo")` |
| 3 | `(string-append (number->string 68) " F at " "Waterloo")` |
| 4 | `(string-append "68" " F at " "Waterloo")` |
| 5 | `"68 F at Waterloo"` |

Output: `"68 F at Waterloo"`, `"32 F at Regina"`.

## Problem 5 — mixed data: `Shape` area

**Template derivation first** (this is what the grader wants to see):

```racket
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
```

Three cases → three clauses. Each clause's question is its case's predicate;
each body uses only its case's selectors. Filling the dots:

```racket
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
```

**Trace** of `(area (make-triangle 3 4))` — watch the cond skip the first two
questions:

| Step | Expression |
|---|---|
| 1 | `(area (make-triangle 3 4))` |
| 2 | `(cond [(circle? (make-triangle 3 4)) ...] [(rect? (make-triangle 3 4)) ...] [(triangle? (make-triangle 3 4)) (/ (* (triangle-base (make-triangle 3 4)) (triangle-height (make-triangle 3 4))) 2)])` |
| 3 | `(cond [#false ...] [#false ...] [#true (/ (* 3 4) 2)])` |
| 4 | `(/ (* 3 4) 2)` |
| 5 | `6` |

Output: `#i12.566370614359172` (that's `pi * 4`), `10`, `6`. The circle uses
`check-within` because `pi` is inexact — exact equality would be a coin flip.

## Problem 6 — `playing-card` and `card-name`

```racket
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
```

**Why.** `rank-name` is a mini mixed-data function over *ranges* of a single
type — a `cond` on comparisons with a final `else` catching every rank that
isn't a face card. `card-name` then composes it with `symbol->string` (a
symbol is not a string; you must convert). Output: `"Queen of spades"`,
`"Ace of hearts"`, `"7 of clubs"`.

## Problem 7 — nested structs: `address` inside `person`

```racket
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
```

**Why.** The nesting means one selector isn't enough. `(person-addr p)` opens
the outer struct and hands back an `Address`; `(address-city ...)` then opens
that. Read the chain inside-out: `(address-city (person-addr p))`.

**Trace** of `(person-city ada)`:

| Step | Expression |
|---|---|
| 1 | `(person-city (make-person "Ada" (make-address "10 University Ave" "Waterloo")))` |
| 2 | `(address-city (person-addr (make-person "Ada" (make-address "10 University Ave" "Waterloo"))))` |
| 3 | `(address-city (make-address "10 University Ave" "Waterloo"))` |
| 4 | `"Waterloo"` |

Output: `"Waterloo"`, `"Ada lives at 10 University Ave, Waterloo"`.

## Problem 8 — `time`, there and back again

```racket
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
```

**Why.** The two main functions are exact inverses, and that's the test:
`(minutes->time (time->minutes t))` should equal `t` for every `t`.
`quotient`/`remainder` do the split: `1439 = 23*60 + 59`, so `(quotient 1439 60)`
is `23` and `(remainder 1439 60)` is `59`. `time-between` is composition
(convert → subtract → convert back), the same trick as `segment-midpoint`
reusing `midpoint`. Output: `90`, `1439`, `0`, `(make-time 1 30)`,
`(make-time 23 59)`, `(make-time 2 15)`.

## Problem 9 — mixed data: `Grade`

**Template derivation.** Two cases — `Number`, `(make-excused)` — so the
skeleton is two clauses: `[(number? g) ...]` and `[(excused? g) ...]`. The
`(make-excused)` case has no selectors; its body is just the answer.

```racket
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
```

**Trace** of `(grade->points (make-excused))`:

| Step | Expression |
|---|---|
| 1 | `(grade->points (make-excused))` |
| 2 | `(cond [(number? (make-excused)) (make-excused)] [(excused? (make-excused)) 100])` |
| 3 | `(cond [#false (make-excused)] [#true 100])` |
| 4 | `100` |

**Why the nested cond.** The *outer* cond dispatches on the union. The
*inner* cond (inside the number clause) grades the numeric score. Two levels,
two different jobs — the nesting mirrors the two-level structure of the
question ("is it a number? if so, is it a pass?"). Output: `88`, `100`,
`"pass"`, `"fail"`, `"excused"`.

## Problem 10 — mixed data: `TrafficSignal`

**Template derivation.** Three cases — `'red`, `'yellow`, `'green` — so three
clauses, each asking `(symbol=? signal '...)`.

```racket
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
```

**Why.** `safe-to-go?` is a boolean over a three-value type: only one value
is safe, so after asking for `'green` the remaining cases collapse into
`else #false`. `describe-signal` needs all three clauses because each value
gets its own answer. Same template, different granularity — and both are
correct. (The strict "one clause per case" template would write all three
questions in `safe-to-go?` too; the collapsed `else` version is idiomatic
when the remaining cases all share one answer.) Output: `#true`, `#false`,
`#false`, then the three descriptions.

## Problem 11 — mixed data: `Tender`

**Template derivation.** Three cases: `'cash`, `(make-card String)`,
`(make-check Number)` → three clauses. The cash case's question is
`(symbol? t)` — see below for why.

```racket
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
```

**The trap, explained.** Your first instinct is
`[(symbol=? t 'cash) "cash"]` — it looks symmetric with the other clauses.
It's wrong, and it fails loudly: when `t` is `(make-card "Visa")`, the cond
asks the first question, `(symbol=? (make-card "Visa") 'cash)` — and
`symbol=?` **demands two symbols**, so the program crashes before it ever
reaches the `card?` clause. `cond` questions run in order, and each question
must be safe for every value that can reach it. `(symbol? t)` is safe for
everything (it just answers `#false` for a struct), so it goes first. Struct
predicates and `number?`-style predicates are always safe; `symbol=?`,
`string=?`, and `=` are not. This ordering rule is the single most likely
mixed-data bug you'll hit this term — the lesson file hit it live.

**Trace** of `(tender-summary (make-check 50))`:

| Step | Expression |
|---|---|
| 1 | `(tender-summary (make-check 50))` |
| 2 | `(cond [(symbol? (make-check 50)) "cash"] [(card? (make-check 50)) ...] [(check? (make-check 50)) (string-append "check for $" (number->string (check-amount (make-check 50))))])` |
| 3 | `(cond [#false "cash"] [#false ...] [#true (string-append "check for $" (number->string 50))])` |
| 4 | `(string-append "check for $" "50")` |
| 5 | `"check for $50"` |

Output: `"cash"`, `"card (Visa)"`, `"check for $50"`.

## Problem 12 — challenge: the toll booth

**Template derivation.** Three cases with **different field counts** — that's
fine; each clause only uses its own case's selectors:

```racket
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
```

```racket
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
```

**The design decision.** `toll-fee`'s truck clause computes
`(* 2 (- (truck-axles v) 2))`. For a 5-axle truck that's `6`; for a 2-axle
truck it's `0` — so a 2-axle truck pays the base `5`, which is sensible. But
if a truck had **1** axle, the charge would go *negative*. That's not a bug in
the arithmetic; it's an undocumented assumption in the data ("trucks have at
least 2 axles"). The fix is the comment: **state the assumption in the data
definition**, and the formula becomes correct by construction. This is the
"perimeter of a triangle" lesson from `02-mixed-data.md` again: when the
problem underspecifies, the answer is a *documented decision*, not a silent
one.

**Trace** of `(toll-fee (make-truck "Mack" 2012 "XYZ 999" 5))`:

| Step | Expression |
|---|---|
| 1 | `(toll-fee (make-truck "Mack" 2012 "XYZ 999" 5))` |
| 2 | `(cond [(sedan? ...) 5] [(truck? ...) (+ 5 (* 2 (- 5 2)))] [(bike? ...) 0])` |
| 3 | `(cond [#false 5] [#true (+ 5 (* 2 3))] [#false 0])` |
| 4 | `(+ 5 6)` |
| 5 | `11` |

Output: `5`, `11`, `5`, `0`, then the three vehicle strings.

---

## Afterword

If every one of your `check-expect`s passed and you could explain *why* each
mixed-data `cond` has the clauses it has, you've mastered the unit. The exam
version of these problems will look identical — a "one of" comment and a
function to write. The skill is not memory; it's the habit of letting the data
definition dictate the code. If any solution here surprised you, go back to
the concept file that covers it (`01-structs.md` or `02-mixed-data.md`) and
re-trace the example — then redo the problem from scratch without looking.
