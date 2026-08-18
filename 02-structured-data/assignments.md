# Unit 02 — Structured Data: Assignments

**Twelve problems: five for in-class work, seven for homework.** Do them in
order — each tier assumes the previous ones. Type your solutions into
DrRacket (language: **Beginning Student**) and test them with `check-expect`
before you look at anything. When you're done (or truly stuck for 15 minutes
on one problem), compare against `answers.md` and run `solutions.rkt`.

Rules of the game:

- Follow the **design recipe**: data definition comment first, then signature,
  purpose, examples, template, body.
- Every function you write gets at least two `check-expect`s.
- Every data definition gets an `interp.` line.
- For mixed-data problems, write the `cond` **skeleton** as a comment before
  the body — the grader (that's me, and eventually the exam) wants to see the
  derivation from the data definition.

---

## In-Class Problems (work these together, then finish solo)

### Problem 1 — `movie` and `newer?` *(easy)*

A movie is a title, a release year, and a rating out of 10.

```racket
(define-struct movie (title year rating))
;; A Movie is a (make-movie String Natural Number)
;; interp. title, release year, rating out of 10

(define m1 (make-movie "Arrival" 2016 8))
(define m2 (make-movie "Moon" 2009 9))
;; (movie-title m1) => "Arrival"
;; (movie-year m1) => 2016
;; (movie-rating m1) => 8
```

**Signature.**

```racket
;; newer? : Movie Movie -> Boolean
;; Is movie a newer than movie b?
```

**Spec.** `newer?` takes two movies and returns `#true` exactly when the first
was released after the second.

**Example I/O.**

```racket
(check-expect (newer? m2 m1) #false)
(check-expect (newer? m1 m2) #true)
```

### Problem 2 — `vector2`: magnitude and addition *(easy)*

A 2D vector has an x and a y component.

```racket
(define-struct vector2 (x y))
;; A Vector2 is a (make-vector2 Number Number)
;; interp. a 2D vector with x and y components
```

**Signatures.**

```racket
;; vector-magnitude : Vector2 -> Number
;; Length of the vector, via Pythagoras.
```

```racket
;; vector-add : Vector2 Vector2 -> Vector2
;; Component-wise sum; returns a NEW vector.
```

**Spec.** `vector-magnitude` returns `(sqrt (+ (sqr x) (sqr y)))`.
`vector-add` adds component-wise and returns a **new** vector — the two inputs
are unchanged (immutability!).

**Example I/O.**

```racket
(check-expect (vector-magnitude (make-vector2 3 4)) 5)
(check-expect (vector-magnitude (make-vector2 0 0)) 0)
```

```racket
(check-expect (vector-add (make-vector2 1 2) (make-vector2 3 4)) (make-vector2 4 6))
```

### Problem 3 — `student` and `honor-roll?` *(easy)*

```racket
(define-struct student (name gpa credits))
;; A Student is a (make-student String Number Natural)
;; interp. name, GPA (0.0 to 4.0), credits earned so far
```

**Signature.**

```racket
;; honor-roll? : Student -> Boolean
;; Is s on the honor roll (GPA at least 3.5)?
```

**Spec.** `honor-roll?` returns `#true` when the student's GPA is at least 3.5.

**Example I/O.**

```racket
(check-expect (honor-roll? (make-student "Sam" 3.8 60)) #true)
(check-expect (honor-roll? (make-student "Tara" 3.2 45)) #false)
```

### Problem 4 — `temperature-reading` to a Fahrenheit string *(medium)*

```racket
(define-struct temperature-reading (celsius location))
;; A TemperatureReading is a (make-temperature-reading Number String)
;; interp. temperature in degrees Celsius at a named location
```

**Signatures.**

```racket
;; celsius->fahrenheit : Number -> Number
;; Convert a Celsius temperature to Fahrenheit.
```

```racket
;; reading->fahrenheit-string : TemperatureReading -> String
;; e.g. "68 F at Waterloo"
```

**Spec.** `celsius->fahrenheit` converts with `F = 9/5 * C + 32` (keep it
exact — use `9/5`). `reading->fahrenheit-string` combines the converted
temperature with the location into one string like `"68 F at Waterloo"`.
You'll need `number->string` and `string-append`.

**Example I/O.**

```racket
(check-expect (reading->fahrenheit-string (make-temperature-reading 20 "Waterloo")) "68 F at Waterloo")
(check-expect (reading->fahrenheit-string (make-temperature-reading 0 "Regina")) "32 F at Regina")
```

### Problem 5 — mixed data: `Shape` area *(medium)*

```racket
(define-struct circle (radius))
(define-struct rect (width height))
(define-struct triangle (base height))
;; A Shape is one of:
;; - (make-circle Number)          -- radius
;; - (make-rect Number Number)     -- width, height
;; - (make-triangle Number Number) -- base, height
```

**Signature.**

```racket
;; area : Shape -> Number
;; Area of the shape, per case.
```

**Spec.** `area` returns the shape's area: circle `pi * r^2`, rect
`width * height`, triangle `(base * height) / 2`. **Show your template
derivation**: first write the `cond` skeleton comment (one clause per case,
predicate as question), then fill it in.

**Example I/O.**

```racket
(check-expect (area (make-rect 2 5)) 10)
(check-expect (area (make-triangle 3 4)) 6)
(check-within (area (make-circle 2)) 12.566 0.01)
```

---

## Homework Problems

### Problem 6 — `playing-card` and `card-name` *(medium)*

```racket
(define-struct playing-card (rank suit))
;; A PlayingCard is a (make-playing-card Natural Symbol)
;; interp. rank 1..13 (1 = ace, 11 = jack, 12 = queen, 13 = king);
;; suit is one of 'spades 'hearts 'diamonds 'clubs
```

**Signatures.**

```racket
;; rank-name : Natural -> String
;; "Ace", "Jack", ..., or the rank's digits.
```

```racket
;; card-name : PlayingCard -> String
;; e.g. "Queen of spades"
```

**Spec.** `rank-name` converts a rank number to its word (`1` → `"Ace"`,
`11` → `"Jack"`, `12` → `"Queen"`, `13` → `"King"`, anything else → the
digits, via `number->string`). `card-name` produces `"Queen of spades"` —
rank word, `" of "`, suit as a string (`symbol->string`). Use a `cond` with
four rank cases and an `else`.

**Example I/O.**

```racket
(check-expect (card-name (make-playing-card 12 'spades)) "Queen of spades")
(check-expect (card-name (make-playing-card 1 'hearts)) "Ace of hearts")
(check-expect (card-name (make-playing-card 7 'clubs)) "7 of clubs")
```

### Problem 7 — nested structs: `address` inside `person` *(medium)*

```racket
(define-struct address (street city))
(define-struct person (name addr))
;; A Person is a (make-person String Address)
;; interp. a person with a name and a mailing address

(define ada (make-person "Ada"
                         (make-address "10 University Ave" "Waterloo")))
;; (person-name ada) => "Ada"
;; (person-addr ada) => (make-address "10 University Ave" "Waterloo")
```

**Signatures.**

```racket
;; person-city : Person -> String
;; The city from p's address, reaching through the nesting.
```

```racket
;; person->string : Person -> String
;; e.g. "Ada lives at 10 University Ave, Waterloo"
```

**Spec.** `person-city` returns just the city — you'll have to use **two**
selectors in a row. `person->string` produces the one-line description; note
it needs both `address` selectors. Watch the selector order: `(person-addr p)`
gives you an `Address`, and *then* you can select from it.

**Example I/O.**

```racket
(check-expect (person-city ada) "Waterloo")
```

```racket
(check-expect (person->string ada) "Ada lives at 10 University Ave, Waterloo")
```

### Problem 8 — `time`, there and back again *(medium-hard)*

```racket
(define-struct time (hours minutes))
;; A Time is a (make-time Natural Natural)
;; interp. hours 0..23 and minutes 0..59 (24-hour clock)
```

**Signatures.**

```racket
;; time->minutes : Time -> Natural
;; Minutes since midnight (0..1439).
```

```racket
;; minutes->time : Natural -> Time
;; Inverse of time->minutes; constructs a NEW time.
```

```racket
;; time-between : Time Time -> Time
;; How long between a and b (assumes b is not before a).
```

**Spec.** `time->minutes` converts a `Time` to minutes since midnight
(`1:30` → `90`, `23:59` → `1439`). `minutes->time` is its exact inverse —
use `quotient` and `remainder` — and returns a **new** `Time`.
`time-between` (bonus, but do it) computes the elapsed time between two
`Time`s: convert both to minutes, subtract, convert back.

**Example I/O.**

```racket
(check-expect (time->minutes (make-time 1 30)) 90)
(check-expect (time->minutes (make-time 23 59)) 1439)
```

```racket
(check-expect (minutes->time 90) (make-time 1 30))
(check-expect (minutes->time 1439) (make-time 23 59))
```

```racket
(check-expect (time-between (make-time 9 0) (make-time 11 15)) (make-time 2 15))
```

### Problem 9 — mixed data: `Grade` *(medium)*

```racket
(define-struct excused ())
;; A Grade is one of:
;; - Number          -- a score out of 100
;; - (make-excused)  -- the student was excused
```

**Signatures.**

```racket
;; grade->points : Grade -> Number
;; The numeric value of a grade (excused counts as 100).
```

```racket
;; grade-status : Grade -> String
;; "pass" (>= 50), "fail" (< 50), or "excused".
```

**Spec.** `grade->points` returns the score, or `100` for `(make-excused)`.
`grade-status` returns `"pass"` for a score of 50 or more, `"fail"` below 50,
and `"excused"` for an excused grade. Note `grade-status` needs a **nested
cond** inside the number case. Zero-field structs are legal and have no
selectors — their clause just returns the answer.

**Example I/O.**

```racket
(check-expect (grade->points 88) 88)
(check-expect (grade->points (make-excused)) 100)
```

```racket
(check-expect (grade-status 72) "pass")
(check-expect (grade-status 41) "fail")
(check-expect (grade-status (make-excused)) "excused")
```

### Problem 10 — mixed data: `TrafficSignal` *(medium)*

```racket
;; A TrafficSignal is one of:
;; - 'red
;; - 'yellow
;; - 'green
```

**Signatures.**

```racket
;; safe-to-go? : TrafficSignal -> Boolean
;; Is it legal to drive through right now?
```

```racket
;; describe-signal : TrafficSignal -> String
;; What a driver should do at this signal.
```

**Spec.** `safe-to-go?` is `#true` only for `'green`. `describe-signal`
returns `"stop"` for red, `"slow down and prepare to stop"` for yellow, and
`"go"` for green. Use `symbol=?` in the questions — and in `safe-to-go?`
notice you can collapse two clauses into one `else`.

**Example I/O.**

```racket
(check-expect (safe-to-go? 'green) #true)
(check-expect (safe-to-go? 'red) #false)
```

```racket
(check-expect (describe-signal 'red) "stop")
(check-expect (describe-signal 'yellow) "slow down and prepare to stop")
(check-expect (describe-signal 'green) "go")
```

### Problem 11 — mixed data: `Tender` *(hard)*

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
```

**Signature.**

```racket
;; tender-summary : Tender -> String
;; Human-readable description of the payment.
```

**Spec.** `tender-summary` produces `"cash"`, `"card (Visa)"`, or
`"check for $50"`. The comment above the data definition records a trap you
*will* hit: ask the cash case with `(symbol? t)`, **not** `(symbol=? t 'cash)`
— the clauses run in order, and `symbol=?` crashes on a struct. Write the
comment in your own words before you code.

**Example I/O.**

```racket
(check-expect (tender-summary 'cash) "cash")
(check-expect (tender-summary (make-card "Visa")) "card (Visa)")
(check-expect (tender-summary (make-check 50)) "check for $50")
```

### Problem 12 — challenge: the toll booth *(hard)*

```racket
(define-struct sedan (make year plate))
(define-struct truck (make year plate axles))
(define-struct bike (make))
;; A Vehicle is one of:
;; - (make-sedan String Natural String)           -- make, year, plate
;; - (make-truck String Natural String Natural)   -- make, year, plate, axles
;; - (make-bike String)                           -- make
```

**Signatures.**

```racket
;; toll-fee : Vehicle -> Number
;; Bridge toll: sedans $5, trucks $5 + $2 per extra axle beyond 2,
;; bicycles free. Assumption (documented): trucks have at least 2
;; axles, so the extra-axle charge is never negative.
```

```racket
;; vehicle->string : Vehicle -> String
;; One-line description of the vehicle.
```

**Spec.** `toll-fee` charges: sedan `5`; truck `5 + 2 * (axles - 2)`;
bike `0`. `vehicle->string` produces e.g. `"Toyota sedan, plate ABC 123"`,
`"Mack truck with 5 axles"`, `"Trek bicycle"`. This is a three-case union
where the cases have **different numbers of fields** — the template handles
it, and each clause uses only its own case's selectors. The
"at least 2 axles" assumption is part of the spec: document it, don't fight it.

**Example I/O.**

```racket
(check-expect (toll-fee (make-sedan "Toyota" 2015 "ABC 123")) 5)
(check-expect (toll-fee (make-truck "Mack" 2012 "XYZ 999" 5)) 11)
(check-expect (toll-fee (make-truck "Ford" 2019 "QRS 111" 2)) 5)
(check-expect (toll-fee (make-bike "Trek")) 0)
```

```racket
(check-expect (vehicle->string (make-bike "Trek")) "Trek bicycle")
```

---

## Before You Look at the Answers

1. Every function has a data definition comment, a signature, a purpose, and
   at least two `check-expect`s.
2. Every mixed-data function shows a template skeleton comment first.
3. You can explain, in words, why the `Tender` cash clause uses `symbol?` and
   why the triangle/perimeter-style problems need a documented assumption.
4. You ran your file and every `check-expect` passed in DrRacket — and the
   top-level expressions printed the values you predicted.

Then: `answers.md` for the reasoning, `solutions.rkt` for the full verified
code (`racket solutions.rkt` prints every expected value).
