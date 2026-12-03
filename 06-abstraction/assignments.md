# 06-Abstraction: Assignments

**Unit:** Abstraction Through Local Definitions, part 1: `local`, `lambda`,
and functions that produce functions.

**Rules of the road**

- Write every function with the full design recipe: contract (signature),
  purpose, examples, code, tests. The signatures below are given; the
  purpose statements are yours to write.
- Test in DrRacket first (green checkmarks), then finish by running
  `racket solutions.rkt`-style CLI proof for your own file: end with
  top-level expressions that print the expected values.
- All problems are solvable with the material from `01-local.md`,
  `02-lambda.md`, `03-closures.md`. No recursion is required anywhere;
  problem 3 and the challenge are the only ones that *use* recursion,
  tucked inside a `local` helper.

---

## In-class (work together with your tutor)

### 1. `hypotenuse : Number Number -> Number` (easy)

Return the length of the hypotenuse of a right triangle with legs `a`
and `b`: $\sqrt{a^2 + b^2}$. Use `local` to name the sum of squares
before the `sqrt`; don't nest the arithmetic.

| Call | Expected |
|---|---|
| `(hypotenuse 3 4)` | `5` |
| `(hypotenuse 5 12)` | `13` |

### 2. `rect-info : Number Number -> String` (easy)

Given a rectangle's width and height, return `"spacious"` when its area
is greater than its perimeter, `"balanced"` when equal, and `"compact"`
otherwise. Use `local` to name `area` and `perimeter`, then a single
`cond`.

| Call | Expected |
|---|---|
| `(rect-info 6 4)` | `"spacious"` (area 24 > perimeter 20) |
| `(rect-info 6 3)` | `"balanced"` (18 = 18) |
| `(rect-info 2 2)` | `"compact"` (4 < 8) |

### 3. `power : Number Nat -> Number` (medium)

Compute `base` raised to the `n`-th power **without** using `expt`.
Implement it with an accumulator-style helper that is hidden inside a
`local`, so `(power base n)` is the only function visible at the
top level. The helper takes the remaining count and the running product.
`n` is a natural number ($\ge 0$).

| Call | Expected |
|---|---|
| `(power 2 10)` | `1024` |
| `(power 3 4)` | `81` |
| `(power 7 0)` | `1` |

### 4. `list-mean : List-of-Number -> Number` (medium)

Given a **nonempty** list of numbers, return their average. Use `local`
to name the total and the count; compute the total with `foldr`. Empty
list is a contract violation; your purpose statement should say so.

| Call | Expected |
|---|---|
| `(list-mean (list 10 20 30))` | `20` |
| `(list-mean (list 2 4 6 8))` | `5` |

### 5. Cube it, both ways (easy)

Write the anonymous function that cubes its input,
`(lambda (x) (* x x x))`. Then:

- **(a)** call it *immediately* on `3` (no `define` involved), and
- **(b)** bind it to a name with `(define cube ...)` and call `(cube 5)`.

Show both calls in your file with the expected outputs `27` and `125`.

### 6. `square-evens : List-of-Number -> List-of-Number` (medium)

Return a list of the squares of the even numbers in the input, in the
same relative order. Use `filter` to keep the evens and `map` to square
them, both with inline lambdas. No recursion.

| Call | Expected |
|---|---|
| `(square-evens (list 1 2 3 4 5 6))` | `(list 4 16 36)` |
| `(square-evens (list 1 3 5))` | `empty` |

### 7. `make-scale : Number -> (Number -> Number)` (easy)

Write a factory so that `(make-scale 2)` returns a function that
doubles its input, `(make-scale 10)` returns a function that multiplies
by 10, and so on. Bind `(make-scale 2)` to `times-two` and test it.

| Call | Expected |
|---|---|
| `(times-two 21)` | `42` |
| `((make-scale 10) 7)` | `70` |

### 8. `make-budget-check : Number -> (Number -> Boolean)` (easy)

Write a factory that returns a predicate answering "is this price within
my budget?" `(make-budget-check 50)` returns a function that is `#true`
for prices $\le 50$ and `#false` otherwise. Bind the result to
`under-budget?` and test it.

| Call | Expected |
|---|---|
| `(under-budget? 30)` | `#true` |
| `(under-budget? 60)` | `#false` |

---

## Homework

### 9. `line-distance : Point Point -> Number` (easy)

You are given the struct definition:

```racket
(define-struct point (x y))
```

Write `line-distance` returning the Euclidean distance between two
points, using `local` to name `dx` and `dy` before the `sqrt`.

| Call | Expected |
|---|---|
| `(line-distance (make-point 0 0) (make-point 3 4))` | `5` |
| `(line-distance (make-point 1 2) (make-point 4 6))` | `5` |

### 10. `describe-triangle : Number Number Number -> String` (medium)

Given the three side lengths of a triangle, with `c` the **longest**
side, return `"right"`, `"obtuse"`, or `"acute"` by comparing $c^2$ with
$a^2 + b^2$: equal → right; $c^2 > a^2+b^2$ → obtuse; otherwise acute.
Use `local` to name the three squared sides.

| Call | Expected |
|---|---|
| `(describe-triangle 3 4 5)` | `"right"` |
| `(describe-triangle 2 2 5)` | `"obtuse"` |
| `(describe-triangle 4 5 6)` | `"acute"` |

### 11. `offset-list : Number List-of-Number -> List-of-Number` (medium)

Add `n` to every element of the list. **Do it by composing the two
tools from this unit:** first build an adder with `make-adder` (define
`make-adder` yourself in your file), keep it in a `local`, then `map` it
over the list.

| Call | Expected |
|---|---|
| `(offset-list 5 (list 1 2 3))` | `(list 6 7 8)` |
| `(offset-list 0 (list 1 2 3))` | `(list 1 2 3)` |

### 12. `average-of-extremes : List-of-Number -> Number` (medium)

Given a **nonempty** list of numbers, return the average of its smallest
and largest elements, `(min + max) / 2`. Use `local` to name the min
and the max; compute them with `foldr` and the built-in `min`/`max`.

| Call | Expected |
|---|---|
| `(average-of-extremes (list 4 9 1 7))` | `5` |
| `(average-of-extremes (list 42))` | `42` |

### 13. `make-power : Number -> (Number -> Number)` (easy)

Write the factory so that `(make-power 2)` returns a function that
squares its input, `(make-power 3)` cubes, and so on. (Hint: `expt`.)
Bind `(make-power 2)` to `square` and test both.

| Call | Expected |
|---|---|
| `(square 6)` | `36` |
| `((make-power 3) 2)` | `8` |

### 14. `make-discounter : Number -> (Number -> Number)` (easy)

Write the factory so that `(make-discounter 0.25)` returns a function
that reduces a price by 25%, `(make-discounter 0.5)` by 50%, etc.
Bind `(make-discounter 0.25)` to `quarter-off` and test both.

| Call | Expected |
|---|---|
| `(quarter-off 80)` | `60` |
| `((make-discounter 0.5) 40)` | `20` |

### 15. `curried-subtract : Number -> (Number -> Number)` (medium)

Write the currying-flavored subtraction: `(curried-subtract x)` returns
a function that subtracts its argument from `x`. Bind
`(curried-subtract 10)` to `minus3` and test both.

| Call | Expected |
|---|---|
| `((curried-subtract 10) 4)` | `6` |
| `(minus3 3)` | `7` |

### 16. `apply-twice : (X -> X) -> (X -> X)` (challenge)

Write a factory that takes a function `f` and returns a new function
that applies `f` **twice** to its argument. (Signature read: "a function
from functions to functions"; the input and output are both functions
of one argument.) Then bind and test:

| Call | Expected |
|---|---|
| `(quadruple 5)` where `quadruple = (apply-twice (lambda (x) (* 2 x)))` | `20` |
| `(add-two 3)` where `add-two = (apply-twice (lambda (x) (+ x 1)))` | `5` |

**Stretch (if you finish early):** write `my-compose`:
`my-compose : (X -> Y) (Y -> Z) -> (X -> Z)`, where `(my-compose f g)` returns
a function that first applies `f`, then `g`. Compare it with
`apply-twice` (what is `apply-twice f` in terms of `my-compose`?) and note
how ISL+'s built-in `compose` applies its **last** argument first (math
$g \circ f$: `(compose g f)` applies `f` then `g`).
