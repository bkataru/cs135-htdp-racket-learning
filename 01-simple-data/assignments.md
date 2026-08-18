# 01 — Simple Data: Assignments

**Files:** this sheet · solutions in `answers.md` + `solutions.rkt` (don't peek until done)

**How to work:** every function gets the full 6-step design recipe — data
definition, signature, purpose, examples (`check-expect`/`check-within`
written *before* the body), template, body — then run your file in DrRacket
or from the CLI with `racket YOURFILE.rkt`. The CLI prints every top-level
expression's value, so the printed output *is* your proof.

**Rules of the game:**

- In-class problems: work together with your tutor; narrate the recipe steps
  out loud as you go.
- Homework problems: solo, full recipe in writing, all tests passing. If you
  get stuck for more than ~15 minutes, write down *where* you're stuck and
  move on — the note is part of the homework.
- Never use `if` where `cond` fits better, never write
  `(if p #true #false)`, and always ask: *what data is this?* before writing
  code.

---

## Part A — In-class (guided)

### A1. Bare expressions (warm-up)

Write each of the following as a single Racket expression (no `define`), then
predict the value before running it:

1. The area of a circle with radius 7.
2. The hypotenuse of a right triangle with legs 3 and 4.
3. The mean of 12, 18, and 27.
4. The tens digit of 1234 (hint: `quotient` and `remainder` by 10).

### A2. `circle-circumference`

**Spec:** Given a circle's radius, produce its circumference `2πr`.

- Signature: `circle-circumference : Number -> Number`
- Examples: `(circle-circumference 1)` ≈ 6.28318, `(circle-circumference 2)` ≈ 12.56636
- Requirement: use `3.14159` as π, and write **2 `check-within` tests** with
  tolerance `0.001`. (Inexact results → `check-within`, not `check-expect`.)

### A3. `strictly-between?`

**Spec:** Given `x`, `lo`, `hi`, produce `#true` if `x` is *strictly* between
`lo` and `hi` — i.e., `lo < x < hi` with **both** inequalities exclusive.
This is the exclusive sibling of lesson 02's `in-range?`.

- Signature: `strictly-between? : Number Number Number -> Boolean`
- Examples:
  - `(strictly-between? 15 10 20)` → `#true`
  - `(strictly-between? 10 10 20)` → `#false` (lo is excluded!)
  - `(strictly-between? 20 10 20)` → `#false` (hi is excluded!)
- Requirement: 3 `check-expect`s covering exactly those three cases, written
  before the body.

### A4. `one-or-three-true?`

**Spec:** Given three Booleans, produce `#true` if **exactly one** or
**exactly three** of them are `#true`. (The "odd number of trues" predicate —
the generalization of `xor` from lesson 02.)

- Signature: `one-or-three-true? : Boolean Boolean Boolean -> Boolean`
- Examples:
  - `(one-or-three-true? #true #false #false)` → `#true`
  - `(one-or-three-true? #true #true #true)` → `#true`
  - `(one-or-three-true? #true #true #false)` → `#false` (two trues)
  - `(one-or-three-true? #false #false #false)` → `#false`
- Requirement: build it from `and`, `or`, `not` only; 4 `check-expect`s
  covering exactly the four cases above. Think: "exactly one" is three
  separate cases joined by `or`; "exactly three" is one more case.

### A5. Full recipe: `cube`

**Spec:** Given a number, produce its cube `x³`.

- Signature: `cube : Number -> Number`
- Examples: `(cube 2)` → 8, `(cube 3)` → 27, `(cube -2)` → -8
- Requirement: write **all six recipe steps in comments** (data definition,
  signature, purpose, examples, template, body), implement the body using
  `sqr` (function composition — `cube` calls `sqr`), and finish with 3
  `check-expect`s. This is the recipe-under-supervision drill; the tutor
  will watch you narrate each step.

### A6. `sign` with symbols

**Spec:** Given a number, produce the symbol `'negative`, `'zero`, or
`'positive`.

- Signature: `sign : Number -> Symbol`
- Examples: `(sign -5)` → `'negative`, `(sign 0)` → `'zero`, `(sign 5)` → `'positive`
- Requirement: use `cond` with `else` for the last clause; 3 `check-expect`s.
  Note the answer type is **Symbol**, not String — the `'` is part of the
  value and part of the expected values in your tests.

### A7. `initials` and `shout`

**Spec (a):** Given a first and last name, produce the initials.

- Signature: `initials : String String -> String`
- Examples: `(initials "Aaron" "Turner")` → `"AT"`, `(initials "Grace" "Hopper")` → `"GH"`

**Spec (b):** Given a string, produce it with `"!!!"` appended.

- Signature: `shout : String -> String`
- Examples: `(shout "help")` → `"help!!!"`, `(shout "no")` → `"no!!!"`

- Requirement: 2 `check-expect`s for each; build `initials` from `substring`
  and `string-append`.

---

## Part B — Homework (solo)

### B1. `distance-2d`

**Spec:** Given the coordinates of two points `(x1, y1)` and `(x2, y2)`,
produce the Euclidean distance between them: `√((x1−x2)² + (y1−y2)²)`.

- Signature: `distance-2d : Number Number Number Number -> Number`
- Examples: `(distance-2d 0 0 3 4)` → `5`, `(distance-2d 1 1 1 1)` → `0`,
  `(distance-2d 0 0 5 12)` → `13`
- Requirement: 3 `check-expect`s (use `check-within` for any case where the
  root is irrational — think about which).

### B2. `is-teen?`

**Spec:** Given an age, produce `#true` if it is in the teens — 13 through
19, **inclusive**.

- Signature: `is-teen? : Number -> Boolean`
- Examples: `(is-teen? 13)` → `#true`, `(is-teen? 19)` → `#true`,
  `(is-teen? 12)` → `#false`, `(is-teen? 20)` → `#false`
- Requirement: 4 `check-expect`s, and a one-sentence purpose comment that
  says *inclusive* — the boundaries are the whole point.

### B3. `donut-area` (composition)

**Spec:** Given the outer radius `R` and inner radius `r` of a donut
(annulus), produce the area of the ring: outer circle area minus inner
circle area.

- Signature: `donut-area : Number Number -> Number`
- Examples: `(donut-area 2 1)` → `9.42477`, `(donut-area 3 0)` → `28.27431`
- Requirement: define `circle-area` first (use `3.14159`), then implement
  `donut-area` by **calling `circle-area` twice** — no copying the formula.
  Use `check-within` (tolerance `0.001`) since the values are inexact.

### B4. `days-in-month`

**Spec:** Given a month number 1–12, produce how many days it has (ignore
leap years — February is 28).

- Signature: `days-in-month : Number -> Number`
- Examples: `(days-in-month 1)` → `31`, `(days-in-month 2)` → `28`,
  `(days-in-month 4)` → `30`, `(days-in-month 12)` → `31`
- Requirement: one `cond`, no `if`; use `or`-of-`=` clauses exactly like
  lesson 04's `season`. Decide deliberately what to do for inputs outside
  1–12 (return `0` is a fine choice — state it in the purpose comment). 4
  `check-expect`s.

### B5. `fizzbuzz-word`

**Spec:** The classic FizzBuzz, one number at a time. Given `n`, produce:

- `"fizzbuzz"` if `n` is divisible by both 3 and 5,
- `"fizz"` if `n` is divisible by 3 (but not 5),
- `"buzz"` if `n` is divisible by 5 (but not 3),
- otherwise the number itself **as a string** (`number->string`).

- Signature: `fizzbuzz-word : Number -> String`
- Examples: `(fizzbuzz-word 15)` → `"fizzbuzz"`, `(fizzbuzz-word 9)` →
  `"fizz"`, `(fizzbuzz-word 10)` → `"buzz"`, `(fizzbuzz-word 7)` → `"7"`
- Requirement: 5 `check-expect`s — one per case plus a second non-multiple
  case. **Think hard about clause order**: if the "divisible by 3" clause
  comes first, what happens to 15? Write the purpose comment, then the tests,
  then the body.

### B6. `vowel?`

**Spec:** Given a character, produce `#true` if it is a lowercase vowel
(`a`, `e`, `i`, `o`, `u`).

- Signature: `vowel? : Character -> Boolean`
- Examples: `(vowel? #\a)` → `#true`, `(vowel? #\e)` → `#true`,
  `(vowel? #\b)` → `#false`, `(vowel? #\A)` → `#false` (uppercase is out of
  scope — state that in the purpose comment)
- Requirement: build it with one big `or` of `char=?` comparisons (no
  `cond` needed — it's a single Boolean expression). 4 `check-expect`s.

### B7. `username` (challenge)

**Spec:** Given a first and last name, produce a username: the first
character of the first name (lowercased) followed by the entire last name
(lowercased).

- Signature: `username : String String -> String`
- Examples: `(username "Aaron" "Turner")` → `"aturner"`,
  `(username "Grace" "Hopper")` → `"ghopper"`
- Requirement: combine `substring`, `string-downcase`, and `string-append` —
  one expression, no helper needed. 2 `check-expect`s.

**Stretch (optional):** `initials3 : String String String -> String` — first,
middle, last → three initials: `(initials3 "Alan" "Mathison" "Turing")` →
`"AMT"`.

---

## Before you submit

1. Every file runs clean: `racket YOURFILE.rkt` → EXIT 0, and every printed
   value matches your expectations.
2. Every function has: data definition comment, signature comment, purpose
   comment, `check-expect`/`check-within` tests written before the body.
3. No `(if p #true #false)` anywhere. No `=` on strings or symbols.
4. You can narrate, for any of the 14 problems: *what data is this, what
   does the signature say, what's an example, what's the template, what's
   the body?*
