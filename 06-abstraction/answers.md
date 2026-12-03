# 06-Abstraction: Answers

Full solutions for every problem in `assignments.md`, with explanations
and traces for the hard ones. Every code block here is copied verbatim
from the verified `solutions.rkt` (run `racket solutions.rkt` to see the
printed proofs). The whole file runs under **ISL+**
(`htdp-intermediate-lambda-reader.ss`) because the problems need both
`local` and `lambda`.

---

## In-class

### 1. `hypotenuse : Number Number -> Number`

Name the sum of squares, then take the square root. The `local` keeps
the formula readable and avoids re-computing `(+ (sqr a) (sqr b))`.

```racket
;; ------------------------------------------------------------
;; 1. hypotenuse : Number Number -> Number
;;    local names the sum of squares before the sqrt.
;; ------------------------------------------------------------
(define (hypotenuse a b)
  (local [(define sum-of-squares (+ (sqr a) (sqr b)))]
    (sqrt sum-of-squares)))
```

`(hypotenuse 3 4)` → `5`, `(hypotenuse 5 12)` → `13`. Both are classic
Pythagorean triples; `sqrt` of a perfect square comes out exact.

### 2. `rect-info : Number Number -> String`

One `local` with two named values, one `cond` on their relationship:

```racket
;; ------------------------------------------------------------
;; 2. rect-info : Number Number -> String
;;    local names area and perimeter; one cond branches on them.
;; ------------------------------------------------------------
(define (rect-info w h)
  (local [(define area (* w h))
          (define perimeter (* 2 (+ w h)))]
    (cond
      [(> area perimeter) "spacious"]
      [(= area perimeter) "balanced"]
      [else "compact"])))
```

**Trace** of `(rect-info 6 3)`:

```
(rect-info 6 3)
⇒ (local [(define area (* 6 3))
          (define perimeter (* 2 (+ 6 3)))]
    (cond [(> area perimeter) "spacious"] ...))
⇒ (local [(define area 18)
          (define perimeter 18)]
    (cond [(> 18 18) "spacious"] [(= 18 18) "balanced"] [else "compact"]))
⇒ "balanced"
```

### 3. `power : Number Nat -> Number`

The accumulator pattern from `01-local.md`, reused: the loop helper is
private, and the public function is a one-liner. Each step multiplies
the running product by `base` and decrements the count.

```racket
;; ------------------------------------------------------------
;; 3. power : Number Nat -> Number
;;    local accumulator helper; the helper is private.
;; ------------------------------------------------------------
(define (power base n)
  (local [(define (pow-helper k acc)
            (cond
              [(= k 0) acc]
              [else (pow-helper (- k 1) (* acc base))]))]
    (pow-helper n 1)))
```

**Trace** of `(power 2 5)`:

```
(power 2 5)
⇒ (local [(define (pow-helper k acc) ...)] (pow-helper 5 1))
⇒ (pow-helper 5 1)
⇒ (pow-helper 4 2)      ; 1 * 2
⇒ (pow-helper 3 4)      ; 2 * 2
⇒ (pow-helper 2 8)      ; 4 * 2
⇒ (pow-helper 1 16)     ; 8 * 2
⇒ (pow-helper 0 32)     ; 16 * 2
⇒ 32
```

`(power 2 10)` → `1024`, `(power 3 4)` → `81`, and `(power 7 0)` → `1`
(the base case fires immediately).

### 4. `list-mean : List-of-Number -> Number`

Total via `foldr`, count via `length`, both named, then divide:

```racket
;; ------------------------------------------------------------
;; 4. list-mean : List-of-Number -> Number   (assume nonempty)
;;    local names the total and the count.
;; ------------------------------------------------------------
(define (list-mean lst)
  (local [(define total (foldr + 0 lst))
          (define n (length lst))]
    (/ total n)))
```

`(list-mean (list 10 20 30))` → `60/3` → `20`; `(list-mean (list 2 4 6 8))`
→ `20/4` → `5`.

### 5. Cube it, both ways

Part (a): build and call the lambda in one breath; the function value
never gets a name:

```racket
;; (a) build it and call it in one shot:
;; ((lambda (x) (* x x x)) 3)
```

Part (b): `define` stores the lambda under a name, exactly the
equivalence `(define cube (lambda (x) ...))` ≡ `(define (cube x) ...)`:

```racket
(define cube (lambda (x) (* x x x)))
```

Outputs: `27` and `125`. The insight: in part (b) `cube` *is* the
lambda; calling `cube` is calling the anonymous function by its stored
name.

### 6. `square-evens : List-of-Number -> List-of-Number`

`filter` keeps the evens, `map` squares them. Two inline lambdas, no
recursion, no intermediate names needed:

```racket
;; ------------------------------------------------------------
;; 6. square-evens : List-of-Number -> List-of-Number
;;    filter evens, then map sqr, both with lambdas.
;; ------------------------------------------------------------
(define (square-evens lst)
  (map (lambda (x) (sqr x)) (filter even? lst)))
```

**Trace** of `(square-evens (list 1 2 3 4 5 6))`:

```
(square-evens (list 1 2 3 4 5 6))
⇒ (map (lambda (x) (sqr x)) (filter even? (list 1 2 3 4 5 6)))
⇒ (map (lambda (x) (sqr x)) (list 2 4 6))
⇒ (list (sqr 2) (sqr 4) (sqr 6))
⇒ (list 4 16 36)
```

`(square-evens (list 1 3 5))` → `empty` (nothing survives the filter).

### 7. `make-scale : Number -> (Number -> Number)`

The factory captures `factor`; the returned lambda multiplies by it:

```racket
;; ------------------------------------------------------------
;; 7. make-scale : Number -> (Number -> Number)
;; ------------------------------------------------------------
(define (make-scale factor)
  (lambda (x) (* x factor)))

(define times-two (make-scale 2))
```

`(times-two 21)` → `42`, `((make-scale 10) 7)` → `70`. Same shape as
`make-adder`; only the operation differs.

### 8. `make-budget-check : Number -> (Number -> Boolean)`

A predicate factory: capture the budget, return the test:

```racket
;; ------------------------------------------------------------
;; 8. make-budget-check : Number -> (Number -> Boolean)
;;    returns a function that answers "is price <= budget?"
;; ------------------------------------------------------------
(define (make-budget-check budget)
  (lambda (price) (<= price budget)))

(define under-budget? (make-budget-check 50))
```

`(under-budget? 30)` → `#true`, `(under-budget? 60)` → `#false`. The
budget is frozen at factory time; only the price varies per call.

---

## Homework

### 9. `line-distance : Point Point -> Number`

Struct plus `local`, exactly like `distance` in `01-local.md`:

```racket
;; ------------------------------------------------------------
;; 9. line-distance : Point Point -> Number
;;    local names dx and dy before the sqrt.
;; ------------------------------------------------------------
(define-struct point (x y))

(define (line-distance p1 p2)
  (local [(define dx (- (point-x p2) (point-x p1)))
          (define dy (- (point-y p2) (point-y p1)))]
    (sqrt (+ (sqr dx) (sqr dy)))))
```

**Trace** of `(line-distance (make-point 0 0) (make-point 3 4))`:

```
(line-distance (make-point 0 0) (make-point 3 4))
⇒ (local [(define dx (- 3 0)) (define dy (- 4 0))]
    (sqrt (+ (sqr dx) (sqr dy))))
⇒ (local [(define dx 3) (define dy 4)]
    (sqrt (+ (sqr 3) (sqr 4))))
⇒ (sqrt 25)
⇒ 5
```

Both test cases give `5`; the second is the 3-4-5 triangle again,
shifted to start at `(1 2)`.

### 10. `describe-triangle : Number Number Number -> String`

Name the three squares, compare the longest side's square to the sum:

```racket
;; ------------------------------------------------------------
;; 10. describe-triangle : Number Number Number -> String
;;     c is the longest side; local names the three squares.
;; ------------------------------------------------------------
(define (describe-triangle a b c)
  (local [(define a2 (sqr a))
          (define b2 (sqr b))
          (define c2 (sqr c))]
    (cond
      [(= c2 (+ a2 b2)) "right"]
      [(> c2 (+ a2 b2)) "obtuse"]
      [else "acute"])))
```

`(describe-triangle 3 4 5)` → `"right"` (25 = 9 + 16);
`(describe-triangle 2 2 5)` → `"obtuse"` (25 > 8);
`(describe-triangle 4 5 6)` → `"acute"` (36 < 41). This is the
converse of Pythagoras: the comparison tells you which angle dominates.

### 11. `offset-list : Number List-of-Number -> List-of-Number`

Compose this unit's two ideas: `make-adder` builds the specialized
function, `local` keeps it private, `map` applies it:

```racket
;; ------------------------------------------------------------
;; 11. offset-list : Number List-of-Number -> List-of-Number
;;     build add-n with make-adder, then map it over the list.
;; ------------------------------------------------------------
;; make-adder (the canonical factory from 03-closures.rkt) is the
;; building block this problem reuses:
(define (make-adder n)
  (lambda (x) (+ x n)))

(define (offset-list n lst)
  (local [(define add-n (make-adder n))]
    (map add-n lst)))
```

**Trace** of `(offset-list 5 (list 1 2 3))`:

```
(offset-list 5 (list 1 2 3))
⇒ (local [(define add-n (lambda (x) (+ x 5)))]
    (map add-n (list 1 2 3)))
⇒ (map (lambda (x) (+ x 5)) (list 1 2 3))
⇒ (list 6 7 8)
```

`(offset-list 0 (list 1 2 3))` → `(list 1 2 3)`: adding zero is the
identity.

### 12. `average-of-extremes : List-of-Number -> Number`

`foldr` with `min`/`max` seeded by the first element finds the extremes;
`local` names them; the average is one division:

```racket
;; ------------------------------------------------------------
;; 12. average-of-extremes : List-of-Number -> Number (nonempty)
;;     local names the min and the max.
;; ------------------------------------------------------------
(define (average-of-extremes lst)
  (local [(define mn (foldr min (first lst) lst))
          (define mx (foldr max (first lst) lst))]
    (/ (+ mn mx) 2)))
```

`(average-of-extremes (list 4 9 1 7))`: min is 1, max is 9, average
`(1+9)/2` → `5`. `(average-of-extremes (list 42))`: min = max = 42, so
`42`. **Why seed with `(first lst)`?** The list is nonempty, so its
first element is a valid starting candidate; no arbitrary "big number"
hacks needed.

### 13. `make-power : Number -> (Number -> Number)`

```racket
;; ------------------------------------------------------------
;; 13. make-power : Number -> (Number -> Number)
;; ------------------------------------------------------------
(define (make-power n)
  (lambda (x) (expt x n)))

(define square (make-power 2))
```

`(square 6)` → `36`, `((make-power 3) 2)` → `8`. The exponent is
captured at factory time, exactly like the adder's offset.

### 14. `make-discounter : Number -> (Number -> Number)`

```racket
;; ------------------------------------------------------------
;; 14. make-discounter : Number -> (Number -> Number)
;; ------------------------------------------------------------
(define (make-discounter pct)
  (lambda (price) (- price (* price pct))))

(define quarter-off (make-discounter 0.25))
```

`(quarter-off 80)` → `80 - 20` → `60`; `((make-discounter 0.5) 40)` →
`40 - 20` → `20`. Because Racket's decimals are exact rationals,
`(* 80 0.25)` is exactly `20`, no floating-point surprises.

### 15. `curried-subtract : Number -> (Number -> Number)`

Currying-flavored: `x` comes first (frozen), `y` comes later (live):

```racket
;; ------------------------------------------------------------
;; 15. curried-subtract : Number -> (Number -> Number)
;; ------------------------------------------------------------
(define (curried-subtract x)
  (lambda (y) (- x y)))

(define minus3 (curried-subtract 10))
```

**Trace** of `((curried-subtract 10) 4)`:

```
((curried-subtract 10) 4)
⇒ ((lambda (y) (- 10 y)) 4)
⇒ (- 10 4)
⇒ 6
```

`(minus3 3)` → `7`. **Watch the argument order:** `minus3` subtracts
its argument from 10, so `(minus3 3)` is `(- 10 3)`, not `(- 3 10)`.
Mixing up `(- x y)` vs `(- y x)` is the classic sign-order trap; read
the contract before you assume.

### 16. `apply-twice : (X -> X) -> (X -> X)` (challenge)

The factory takes a function and returns a function that composes it
with itself:

```racket
;; ------------------------------------------------------------
;; 16. (Challenge) apply-twice : (X -> X) -> (X -> X)
;;     takes a function, returns a function that applies it twice.
;; ------------------------------------------------------------
(define (apply-twice f)
  (lambda (x) (f (f x))))

(define quadruple (apply-twice (lambda (x) (* 2 x))))
(define add-two (apply-twice (lambda (x) (+ x 1))))
```

**Trace** of `(quadruple 5)`: note that `f` is applied twice, *inside
out*:

```
(quadruple 5)
⇒ ((apply-twice (lambda (x) (* 2 x))) 5)
⇒ ((lambda (x) ((lambda (x) (* 2 x)) ((lambda (x) (* 2 x)) x))) 5)
⇒ ((lambda (x) (* 2 x)) ((lambda (x) (* 2 x)) 5))
⇒ ((lambda (x) (* 2 x)) 10)
⇒ 20
```

`(add-two 3)` → `5`. **Stretch answer:** "apply `f`, then `f` again" is
composition of `f` with itself. Since ISL+ already ships a built-in
`compose` (which applies right-to-left, so `(compose sqr add1)` increments
first and squares second → `16`), our left-to-right version gets the
`my-` prefix:

```racket
;; Stretch: my-compose does f first, then g (my-compose f g).
;; Notice apply-twice f is exactly (my-compose f f).
;; (Fun fact: ISL+ ships a built-in `compose`, which composes right-to-left:
;; (compose sqr add1) applies add1 first then sqr -> 16, the opposite
;; direction of our left-to-right my-compose -> 10.)
(define (my-compose f g)
  (lambda (x) (g (f x))))
```

`apply-twice f` is exactly `(my-compose f f)`. Verified outputs:
`(inc-then-double 4)` → `10` (add 1, then double) and
`((my-compose sqr add1) 3)` → `10` (square, then add 1).

---

## Closing note

Every solution above ends with top-level expressions in `solutions.rkt`
that print the expected values; that's the CLI proof. When you write
your own solutions, adopt the same habit: `check-expect` for DrRacket,
top-level prints for `racket file.rkt`.
