# 06-Abstraction, Part 1 — `local`: naming, blocks, and encapsulation

> **Language level: ISL** (`htdp-intermediate-reader.ss`)
>
> `local` is the first thing BSL *refuses to run*. Try `(local ...)` in a
> BSL program and DrRacket reports `local: undefined`. Moving up one level
> to ISL unlocks `local` (plus `map`, `filter`, `foldr`). `lambda` needs
> one more level, ISL+, which is the very next file. Think of the levels as
> a ladder you climb as your toolbox grows:
>
> ```
> BSL   numbers, define, cond, structs, cons lists
> BSL+  '(...) abbreviations
> ISL   local, map, filter, foldr   <-- you are here
> ISL+  lambda                      <-- next stop
> ```
>
> The verified executable companion to this file is `01-local.rkt`.

## Learning goals

By the end of this file you can:

1. Explain why an expression full of nested arithmetic is hard to read,
   and what `local` does about it.
2. Write `(local [definitions...] body)` to name intermediate values and
   helper functions.
3. Trace how `local` evaluates — block structure, visibility, and scope.
4. Use `local` for **encapsulation**: hiding helper functions that nobody
   outside the function should call.
5. Predict what happens when a local name shadows a global name (and
   avoid the classic shadowing bug).
6. Say exactly what "binding" means: *a name bound to a value, visible
   only inside a block*.

---

## 1. The problem: arithmetic soup

Without any way to name intermediate results, a formula like the quadratic
must be written as one giant expression:

```racket
;; Without local, the quadratic formula forces you to read a soup
;; of nested arithmetic. It works, but the intermediate terms are
;; invisible:

(define (quadratic-plain a b c x)
  (+ (* a x x) (* b x) c))
```

That's only a *medium* soup. Real programs have formulas where the same
sub-expression appears three or four times — and then you either retype it
(risk of typos, wasted computation) or you wrap the whole thing in helper
functions that pollute your global namespace.

Now the same computation with the intermediate terms **named**:

```racket
;; Same computation, with the intermediate terms named:

(define (quadratic a b c x)
  (local [(define term1 (* a x x))
          (define term2 (* b x))]
    (+ term1 term2 c)))
```

Reading `(+ term1 term2 c)` you instantly know the shape: *two terms plus
a constant*. The definitions sit right next to the formula that uses them.

This is **abstraction** in the CS135 sense: you take a computation, notice
which pieces are *details*, and give them names so the big idea is visible.
`local` is the mechanism.

---

## 2. Block structure: what `local` actually means

The syntax:

```
(local [definition definition ...] body)
```

The brackets hold *definitions* (of values or functions). The body is any
expression. Evaluation rule: define everything in the block, then evaluate
the body with those names in scope. The definitions are **only** visible
inside the body — nothing leaks out, and the names mean nothing outside.

Visualize it as a box — the classic **block structure** diagram:

```
        (define (quadratic a b c x)
   ┌─────┴──────────────────────────────┐
   │  (local [                          │
   │    (define term1 (* a x x))        │   term1 lives ONLY here
   │    (define term2 (* b x))          │   term2 lives ONLY here
   │    ]                               │
   │    (+ term1 term2 c))              │   body can see term1, term2,
   └────────────────────────────────────┘   a, b, c, and the globals
```

A definition made with `local` is called a **local definition**; a name
defined at the top of your file is a **global definition**. The
distinction is exactly the CS135 notion of **binding**: *a name is bound
to a value within some region of the program, and the region where the
name means something is its scope.* `local` shrinks the scope to one
block, on purpose.

---

## 3. Worked example 1 — the quadratic, traced

**Problem.** Evaluate `(quadratic 1 2 3 2)` — that is, $1x^2 + 2x + 3$ at
$x = 2$.

**Design steps.** (1) Recognize the sub-computations: $ax^2$ and $bx$.
(2) Give each a local name. (3) Add the constant. The signature is
`quadratic : Number Number Number Number -> Number`.

**Code** (verified in `01-local.rkt`):

```racket
(define (quadratic a b c x)
  (local [(define term1 (* a x x))
          (define term2 (* b x))]
    (+ term1 term2 c)))
```

**Substitution trace.** To evaluate a `local`, substitute the arguments,
then replace each local name by its definition inside the body:

```
(quadratic 1 2 3 2)
⇒ (local [(define term1 (* 1 2 2))    ; a=1, x=2 substituted in
          (define term2 (* 2 2))]     ; b=2, x=2 substituted in
    (+ term1 term2 3))
⇒ (local [(define term1 4)
          (define term2 4)]
    (+ term1 term2 3))                ; definitions reduced
⇒ (+ 4 4 3)                           ; body with names replaced
⇒ 11
```

**Output** (this is literally what the CLI prints):

```
11
```

**Check the work by hand:** $1\cdot 4 + 2\cdot 2 + 3 = 4 + 4 + 3 = 11$. ✓

---

## 4. Worked example 2 — distance between two points

**Problem.** Write `distance : Point Point -> Number` returning the
Euclidean distance between two points. A point is a struct:

```racket
(define-struct point (x y))

(define p1 (make-point 1 2))
(define p2 (make-point 4 6))
```

**Design steps.** (1) The formula is $\sqrt{(x_2-x_1)^2 + (y_2-y_1)^2}$.
(2) The two differences are the intermediate values — name them `dx` and
`dy`. (3) Combine.

**Code**:

```racket
(define (distance p1 p2)
  (local [(define dx (- (point-x p2) (point-x p1)))
          (define dy (- (point-y p2) (point-y p1)))]
    (sqrt (+ (sqr dx) (sqr dy)))))
```

**Substitution trace** for `(distance p1 p2)`:

```
(distance p1 p2)
⇒ (local [(define dx (- 4 1))
          (define dy (- 6 2))]
    (sqrt (+ (sqr dx) (sqr dy))))
⇒ (local [(define dx 3)
          (define dy 4)]
    (sqrt (+ (sqr dx) (sqr dy))))
⇒ (sqrt (+ (sqr 3) (sqr 4)))
⇒ (sqrt (+ 9 16))
⇒ (sqrt 25)
⇒ 5
```

**Output:** `5` — a 3-4-5 triangle, as Pythagoras promised. Without
`local`, the body would have read
`(sqrt (+ (sqr (- (point-x p2) (point-x p1))) (sqr (- (point-y p2) (point-y p1)))))`.
You would *not* want to debug that.

Bonus, same idea — the midpoint names each average before building the
struct:

```racket
(define (midpoint p1 p2)
  (local [(define mx (/ (+ (point-x p1) (point-x p2)) 2))
          (define my (/ (+ (point-y p1) (point-y p2)) 2))]
    (make-point mx my)))
```

`(midpoint p1 p2)` prints `(make-point 2.5 4)`.

---

## 5. Worked example 3 — Heron's formula

**Problem.** Heron's formula gives the area of a triangle from its three
side lengths: let $s = \frac{a+b+c}{2}$, then
$\text{area} = \sqrt{s(s-a)(s-b)(s-c)}$.

**Design steps.** (1) `s` appears **four** times — compute it once, name
it. (2) Write the product. Signature:
`triangle-area-heron : Number Number Number -> Number`.

**Code**:

```racket
;; Heron's area formula reuses s in four places. Naming it once is
;; clearer AND avoids computing (+ a b c) and (/ ... 2) repeatedly:

(define (triangle-area-heron a b c)
  (local [(define s (/ (+ a b c) 2))]
    (sqrt (* s (- s a) (- s b) (- s c)))))
```

**Substitution trace** for `(triangle-area-heron 3 4 5)`:

```
(triangle-area-heron 3 4 5)
⇒ (local [(define s (/ (+ 3 4 5) 2))]
    (sqrt (* s (- s 3) (- s 4) (- s 5))))
⇒ (local [(define s 6)]
    (sqrt (* s (- s 3) (- s 4) (- s 5))))
⇒ (sqrt (* 6 (- 6 3) (- 6 4) (- 6 5)))
⇒ (sqrt (* 6 3 2 1))
⇒ (sqrt 36)
⇒ 6
```

**Output:** `6`. The 3-4-5 triangle has area 6 — a famous result. And
`(triangle-area-heron 5 5 6)` prints `12`: an isosceles triangle, $s=8$,
$\sqrt{8\cdot 3\cdot 3\cdot 2} = \sqrt{144} = 12$.

**Why the four uses of `s` matter:** imagine `s` were a *long* expression
instead of `(/ (+ a b c) 2)`. Without `local` you would type it four
times — four chances for a typo, and four copies of the computation at
runtime. Naming it once is cheaper **and** safer **and** more readable.
This is the "naming intermediate values" payoff.

---

## 6. Local helper *functions*: encapsulation

So far the local definitions were values. They can also be functions —
and this is where `local` becomes a *privacy* tool.

```racket
;; The helper sq is an implementation detail. It exists only inside
;; sum-of-squares; no other part of the program can call it:

(define (sum-of-squares lst)
  (local [(define (sq x) (* x x))]
    (foldr + 0 (map sq lst))))
```

**Encapsulation** means: the *how* is hidden, only the *what* is exposed.
`sq` is a private detail of `sum-of-squares`. If you later change the
helper, nothing outside the function can break — there is nothing outside
that can even see it.

The classic example is the accumulator pattern. To compute $n!$ you either
write awkward math or use a helper that carries the running product. That
helper should never exist at the top level:

```racket
;; The accumulator pattern: the loop helper would be a public name
;; nobody needs. local hides it:

(define (factorial n)
  (local [(define (fact-helper k acc)
            (cond
              [(= k 0) acc]
              [else (fact-helper (- k 1) (* acc k))]))]
    (fact-helper n 1)))
```

**Substitution trace** for `(factorial 3)`:

```
(factorial 3)
⇒ (local [(define (fact-helper k acc) ...)]
    (fact-helper 3 1))
⇒ (fact-helper 3 1)
⇒ (cond [(= 3 0) 1] [else (fact-helper 2 (* 1 3))])
⇒ (fact-helper 2 3)
⇒ (fact-helper 1 6)
⇒ (fact-helper 0 6)
⇒ 6
```

**Outputs:** `(factorial 5)` → `120`, `(factorial 0)` → `1`.

Notice what encapsulation bought you: `fact-helper`'s *contract*
(`Nat Nat -> Nat`) is an implementation secret. If you ever rewrite
factorial with a different helper, users of `factorial` never notice.

---

## 7. Worked example 4 — one intermediate, several branches

**Problem.** Classify a quadratic's roots from the discriminant
$D = b^2 - 4ac$: two real roots ($D > 0$), one ($D = 0$), or none
($D < 0$).

**Design steps.** (1) The discriminant is computed once but consulted by
every branch — a perfect `local`. (2) Then a `cond` on it.

```racket
;; Compute the discriminant once, then branch on it:

(define (roots-info a b c)
  (local [(define disc (- (sqr b) (* 4 a c)))]
    (cond
      [(> disc 0) "two real roots"]
      [(= disc 0) "one real root"]
      [else "no real roots"])))
```

**Substitution trace** for `(roots-info 1 5 6)` (discriminant $25-24=1$):

```
(roots-info 1 5 6)
⇒ (local [(define disc (- (sqr 5) (* 4 1 6)))]
    (cond [(> disc 0) "two real roots"]
          [(= disc 0) "one real root"]
          [else "no real roots"]))
⇒ (local [(define disc 1)]
    (cond [(> disc 0) "two real roots"]
          [(= disc 0) "one real root"]
          [else "no real roots"]))
⇒ (cond [(> 1 0) "two real roots"] ...)
⇒ "two real roots"
```

**Outputs:** `(roots-info 1 2 3)` → `"no real roots"`,
`(roots-info 1 5 6)` → `"two real roots"`,
`(roots-info 1 2 1)` → `"one real root"`. (Check: $x^2+2x+1 = (x+1)^2$ —
yes, exactly one root.)

The sibling pattern — name the three squared sides, then test the
Pythagorean relation:

```racket
;; Name the three squared sides so the Pythagorean test reads clearly:

(define (right-triangle? a b c)
  (local [(define a2 (sqr a))
          (define b2 (sqr b))
          (define c2 (sqr c))]
    (= c2 (+ a2 b2))))
```

`(right-triangle? 3 4 5)` → `#true`, `(right-triangle? 2 3 4)` → `#false`.

---

## 8. Shadowing: when a local name hides an outer name

What if a local definition uses a name that already exists outside? The
local one wins inside the block — the outer name is **shadowed** (hidden)
for the duration of the block. The global is untouched.

```racket
;; Global x is 100:

(define x 100)

;; A plain function that reads the global x (nothing shadows it here):

(define (add-x n) (+ n x))

;; A local definition with the same name as a global shadows it:
;; inside the body, x means the LOCAL x. The global stays 100.

(define (shadow-global y)
  (local [(define x (* y 2))]
    x))
```

**Outputs:** `(add-x 1)` → `101` (the global `x` was visible and used),
`(shadow-global 5)` → `10` (the local `x` took over), and a bare top-level
`x` still prints `100`. The shadow was local — literally.

**The shadowing trap.** ISL's `local` definitions are *mutually visible*
(letrec-style). So this intuitive-but-broken version does **not** mean
"double the parameter":

```racket
;;   (define (broken x)
;;     (local [(define x (* x 2))]   ; x here = the LOCAL x
;;       x))                         ; -> "local variable used before
;;                                   ;    its definition: x"
```

Inside the local block, `x` already refers to the *local* `x` — which is
not defined yet. ISL rejects it with exactly that message. Rule of thumb:
**the body of a local definition cannot mention the very name it is
defining.** If you want to shadow a parameter, the definition body must
not reference that name.

---

## 9. Nested locals: scope grows inward

You can nest blocks. The inner block can see the outer block's names; the
outer block cannot see the inner block's names.

```racket
;; A local inside a local: the inner block can see the outer block's
;; names, but not the other way around:

(define (quad-nested a b c x)
  (local [(define ax2 (* a x x))]
    (local [(define bx (* b x))]
      (+ ax2 bx c))))
```

```
(quad-nested 1 2 3 2)
⇒ (local [(define ax2 4)]
    (local [(define bx 4)]
      (+ ax2 bx 3)))        ; inner block sees ax2
⇒ (+ 4 4 3)
⇒ 11
```

Nested blocks are occasionally the cleanest spelling, but one `local`
with several definitions is usually better — the flat version says "these
names belong to one block" in a single glance. Both produce `11`.

---

## 10. Local for list processing: name the intermediate results

`local` composes beautifully with `map`, `filter`, `foldr` (which ISL
unlocks). The intermediate results of a pipeline deserve names:

```racket
;; Both total and n are used exactly once each — the point is that
;; the formula's pieces have names:

(define (mean lst)
  (local [(define total (foldr + 0 lst))
          (define n (length lst))]
    (/ total n)))
```

`(mean (list 2 4 6 8))` → `5`; `(mean (list 1 2 3 4))` → `2.5`.

And two intermediates feeding one `cond` — the classic payoff:

```racket
;; Two intermediates, one cond — the classic local payoff:

(define (classify-rect w h)
  (local [(define area (* w h))
          (define perimeter (* 2 (+ w h)))]
    (cond
      [(> area perimeter) "spacious"]
      [(= area perimeter) "balanced"]
      [else "compact"])))
```

**Outputs:**

| Call | area | perimeter | Result |
|---|---|---|---|
| `(classify-rect 6 4)` | 24 | 20 | `"spacious"` |
| `(classify-rect 6 3)` | 18 | 18 | `"balanced"` |
| `(classify-rect 2 2)` | 4 | 8 | `"compact"` |

---

## Gotchas

1. **`local` is not BSL.** Forgetting to switch the language level gives
   `local: undefined`. The reader header in `01-local.rkt` is
   `htdp-intermediate-reader.ss`; copy it from the file, don't retype it.
2. **Definitions don't leak.** A local name used outside the block is an
   unbound-identifier error — *"not visible"*, not a bug in your math.
   That's the feature, not the failure.
3. **Mutual visibility (the shadowing trap).** A local definition's body
   that mentions its own name refers to the *local* name → `local variable
   used before its definition`. Shadow a parameter only when the define
   body doesn't reference it.
4. **`check-expect` does not verify on the CLI.** `racket file.rkt` prints
   top-level expression values; put those at the bottom of every file —
   that's your proof. (DrRacket's green checkmarks are the in-IDE story.)
5. **Don't name things you don't use.** A local define that the body never
   mentions is dead weight — ISL may even complain. Name it because it is
   used, not because you can.
6. **Don't shadow for fun.** If you never need the outer name, give the
   local a *different* name; shadowing is a readability cost.

## Why this matters

Every real program — in Racket, Python, Java, Rust — has the same two
problems `local` solves: expressions get too deep to read, and helper
functions accumulate in the global namespace like clutter in a shared
kitchen. Naming intermediates is the single cheapest readability win in
programming, and encapsulation is the first line of defense in managing
complexity. CS135 puts this block first among the abstraction topics
because *every later idea* — `lambda`, closures, higher-order functions —
builds on "a name bound to a value, with a scope."

## Fun hook

Think of `local` as a locker in a gym. You stash your intermediate values
in it, work with them right there, and close the door — nobody else can
see them, and the locker's contents vanish when you're done. The global
namespace is the lobby: clutter it with every helper and you'll trip over
them; use lockers and the lobby stays clean. (Also, Heron of Alexandria
lived ~1900 years before Racket and still managed to name his
intermediate value `s`. If he could do it in a time without brackets,
you can do it in a language with plenty.)

## Practice pointers

Run `racket 06-abstraction/01-local.rkt` and check the outputs. Then
reproduce each function in DrRacket from memory. When you're comfortable,
try the In-class problems 1–4 in `assignments.md` — they are exactly
these patterns, plus one twist each.
