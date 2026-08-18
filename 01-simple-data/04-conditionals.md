# 04 — Conditionals: Making Your Programs Decide

**File:** `04-conditionals.md` · **Code:** `04-conditionals.rkt` (verified: `racket 04-conditionals.rkt`, EXIT:0)

Booleans (lesson 02) let you *ask* questions. Conditionals let your program
*answer* them — pick one computation out of two (`if`) or out of many
(`cond`). This is where programs stop being calculators and start being
*decision-makers*: sign classifiers, grade calculators, BMI categories,
traffic lights. And you'll meet the first data type that's a **tag** rather
than a measurement: symbols like `'positive` and `'red`.

---

## Learning goals

By the end of this lesson you will be able to:

1. Write `if` — exactly one question, exactly two branches.
2. Write `cond` for 3+ cases, with `else` as the catch-all.
3. Explain why **clause order** in `cond` is part of the logic, using
   `bmi-category` as the cautionary tale.
4. Use symbols (`'positive`, `'red`) as data tags, compared with `symbol=?`.
5. Trace `if` and `cond` by substitution, including "first `#true` wins".
6. Choose `if` vs `cond` deliberately — and recognize the redundant-`if`
   anti-pattern.

---

## 1. `if` — exactly two branches

The shape is fixed, and the word *exactly* is doing real work:

> **`(if <question> <answer-if-true> <answer-if-false>)`**
> — one question, two branches, no more, no less.

```racket
(if (> 5 3) "yes" "no")             ; => "yes"
(if (> 3 5) "yes" "no")             ; => "no"
```

```racket
;; The question must be a Boolean-producing expression:
(if (= 2 2) "equal" "not equal")    ; => "equal"
```

The question is evaluated first; then **exactly one** branch is evaluated —
the matching one. The other branch is *never* evaluated. That last sentence
is the whole difference between `if` and arithmetic: `if` is control flow.

### The classic: `abs-val`

```racket
;; abs-val: the classic if function
(define (abs-val x)
  (if (< x 0)
      (- x)
      x))
```

```racket
(abs-val -5)               ; => 5
(abs-val 5)                ; => 5
(abs-val 0)                ; => 0
```

**Trace:**

```racket
;;   (abs-val -5)
;; = (if (< -5 0) (- -5) -5)
;; = (if #true (- -5) -5)   ; question first, then pick ONE branch
;; = (- -5)
;; = 5
```

The parameter substitution is exactly lesson 03's rule; the new wrinkle is
that after substitution the `if` *looks at its question* and discards a whole
branch. Watch the discarded branch vanish in the trace: `(- -5)` survives,
`-5` doesn't even get looked at.

`bigger` is the two-input sibling:

```racket
(define (bigger x y)
  (if (> x y) x y))
(bigger 3 7)               ; => 7
(bigger 7 3)               ; => 7
(bigger 7 7)               ; => 7
```

```racket
;; NOTE: if evaluates ONLY the chosen branch. The other branch is
;; ignored — that's what makes if control flow, not arithmetic.
```

---

## 2. `if` in the wild: clamping and guarding

Two patterns you'll use constantly.

**Clamping** — force a value into a safe range:

```racket
(define (clamp-to-zero x)
  (if (< x 0) 0 x))
(clamp-to-zero -5)         ; => 0
(clamp-to-zero 5)          ; => 5
(clamp-to-zero 0)          ; => 0
```

**Guarding** — check a precondition before doing something dangerous (here,
dividing by zero, which is an error in Racket):

```racket
(define (safe-divide n d)
  (if (= d 0)
      0
      (/ n d)))
(safe-divide 10 2)         ; => 5
(safe-divide 10 0)         ; => 0    no error — guard caught it
```

### The redundant-`if` anti-pattern

Watch for this in your own code and in code you review:

```racket
;; Redundant-if anti-pattern: don't write this
(define (pass? score)
  (if (>= score 50) #true #false))
;; (>= score 50) ALREADY produces #true/#false — the if adds nothing!
(pass? 80)                 ; => #true
(pass? 30)                 ; => #false
;; Correct version is just: (define (pass? score) (>= score 50))
```

`(>= score 50)` *is* a Boolean — wrapping it in `if` to "produce" `#true` or
`#false` is like wrapping `(+ 1 2)` in `(+ ... 0)`. It works, it's noise, and
on an assignment it costs you style marks. The instant you see
`(if <something> #true #false)`, delete the `if`. Spotting redundant `if`s is
a genuine code-review skill — it means the author didn't realize comparisons
already produce Booleans.

---

## 3. `cond` — many branches

Two branches is `if`'s entire world. The real world has more cases: a number
is negative, zero, or positive; a score is an A, B, C, D, or F. For that,
`cond`:

> **`(cond [question answer] [question answer] ... [else answer])`**
> — questions checked top to bottom; the **first `#true` question wins**.

```racket
(define (sign n)
  (cond
    [(< n 0) 'negative]
    [(= n 0) 'zero]
    [else 'positive]))
```

```racket
(sign -5)                  ; => 'negative
(sign 0)                   ; => 'zero
(sign 5)                   ; => 'positive
```

Three details to absorb:

- Each `[question answer]` pair is a **clause**. Square brackets are the
  convention (DrRacket auto-inserts them) — they group one question with its
  answer so you never lose track of which answer goes with which question.
- Evaluation order: check clause 1's question; if `#true`, the whole `cond`
  is that clause's answer. Otherwise check clause 2, and so on.
- `else` is the **catch-all**: it always matches, so it must be the *last*
  clause. It's how you say "and in every other case...".

**Trace** — watch the first-`#true`-wins rule in action:

```racket
;;   (sign 0)
;; = (cond [(< 0 0) 'negative] [(= 0 0) 'zero] [else 'positive])
;; = (cond [#false 'negative] [(= 0 0) 'zero] [else 'positive])
;; = (cond [#false 'negative] [#true 'zero] [else 'positive])
;; = 'zero                  ; first #true question wins
```

Notice that `(sign 0)` *skips* the `'negative` answer even though the first
clause was checked — `#false` questions are just discarded, one by one, until
a `#true` appears. `else` is the guaranteed final `#true`.

### `grade` — the classic ordered-threshold `cond`

```racket
;; else is the catch-all — it ALWAYS matches, so it must be last:
(define (grade score)
  (cond
    [(>= score 90) "A"]
    [(>= score 80) "B"]
    [(>= score 70) "C"]
    [(>= score 60) "D"]
    [else "F"]))
```

```racket
(grade 95)                 ; => "A"
(grade 82)                 ; => "B"
(grade 70)                 ; => "C"
(grade 60)                 ; => "D"
(grade 59)                 ; => "F"
```

```racket
;; Trace for grade — note how the first #true question wins:
;;   (grade 82)
;; = (cond [(>= 82 90) "A"] [(>= 82 80) "B"] ...)
;; = (cond [#false "A"] [#true "B"] ...)
;; = "B"
```

Here's the subtlety that makes this correct: `(grade 82)` fails the `>= 90`
test, then *passes* the `>= 80` test. The clauses are **ordered thresholds** —
each test implicitly means "80–89" because everything ≥ 90 already bailed
out above. That's not an accident; it's the design. Which brings us to...

---

## 4. Clause order is the logic (`bmi-category`)

`grade` works because the clauses are ordered from *most restrictive* to
*least restrictive*. Flip the order and the program is silently, dangerously
wrong. The classic example:

```racket
(define (bmi-category bmi)
  (cond
    [(<= bmi 0) "invalid"]
    [(< bmi 18.5) "underweight"]
    [(< bmi 25) "normal"]
    [(< bmi 30) "overweight"]
    [else "obese"]))
```

```racket
(bmi-category 17)          ; => "underweight"
(bmi-category 22)          ; => "normal"
(bmi-category 27)          ; => "overweight"
(bmi-category 31)          ; => "obese"
(bmi-category 0)           ; => "invalid"   (the guard fires first)
(bmi-category -5)          ; => "invalid"
```

Two design decisions here, both load-bearing:

1. **The invalid guard comes first.** `(<= bmi 0)` runs before any real
   category, so nonsense input gets tagged `"invalid"` instead of
   `"underweight"`. This is the *guard clause* pattern: handle the bad case
   before the real cases.
2. **Ranges are tested smallest-first.** Underweight (< 18.5) before normal
   (< 25) before overweight (< 30) before obese (else). Why? Because each
   clause "claims" everything below its threshold:

```racket
;; What if we'd tested overweight before normal?
;;   [(< bmi 30) "overweight"] would catch EVERYTHING under 30 —
;;   including normal and underweight people. Order is the logic.
```

With `[(< bmi 30) "overweight"]` first, a perfectly normal BMI of 22 would
be called `"overweight"`. The first `#true` wins, so the first clause with a
loose threshold *steals* all the cases below it. Ordered thresholds are a
one-way door: you may go from narrow to wide (as above) or wide to narrow
(as in `grade`), but you must be **consistent** — and the guard case always
goes before the real cases.

---

## 5. Symbols as tags

So far your data has been measured (numbers) or answered (booleans). Symbols
are different: they're **labels**. `'positive`, `'red`, `'winter` — a symbol
is a constant that stands for a *case*. You saw `sign` produce `'negative`,
`'zero`, `'positive`; here's a whole function built on tags:

```racket
(define (traffic-light-action color)
  (cond
    [(symbol=? color 'red) "stop"]
    [(symbol=? color 'yellow) "slow down"]
    [(symbol=? color 'green) "go"]))
```

```racket
(traffic-light-action 'red)     ; => "stop"
(traffic-light-action 'yellow)  ; => "slow down"
(traffic-light-action 'green)   ; => "go"
```

Symbol facts to lock in:

- Written with a leading quote: `'red` (contrast: a string `"red"`).
- Compared with `symbol=?` — never `=`, never `string=?` (those error or
  lie).
- They print with the quote: `'negative` — so the CLI output below shows
  `'negative`, not `negative`.
- A symbol is *not* a string: `'red` and `"red"` are different values with
  different types (`(string? 'red)` is `#false`).

Note that `traffic-light-action` has **no `else`** — and that's correct here:
the data definition says the color is one of those three symbols, so every
legitimate case has a clause.

```racket
;; Tag + no else is OK here: the data definition says color is one of
;; the three symbols, so every case is covered. (If a stray symbol
;; arrives, cond errors — which is a FEATURE: it flags bad data.)
```

When the input *can't* be guaranteed, `else` earns its keep — here with
ranges of month numbers:

```racket
(define (season month)
  (cond
    [(or (= month 12) (= month 1) (= month 2)) "winter"]
    [(or (= month 3) (= month 4) (= month 5)) "spring"]
    [(or (= month 6) (= month 7) (= month 8)) "summer"]
    [(or (= month 9) (= month 10) (= month 11)) "fall"]
    [else "invalid"]))
```

```racket
(season 1)                 ; => "winter"
(season 4)                 ; => "spring"
(season 7)                 ; => "summer"
(season 10)                ; => "fall"
(season 13)                ; => "invalid"
```

This shows the `or`-of-`=` pattern from lesson 02 working inside a `cond`
question: each clause asks "is the month one of these three?" — and the
`else` catches anything outside 1–12.

---

## 6. More thresholds: `ticket-price`

Same ordered-threshold idea as `bmi-category`, one more time for reps:

```racket
(define (ticket-price age)
  (cond
    [(< age 5) "free"]
    [(< age 18) "child"]
    [(< age 65) "adult"]
    [else "senior"]))
```

```racket
(ticket-price 3)           ; => "free"
(ticket-price 17)          ; => "child"
(ticket-price 30)          ; => "adult"
(ticket-price 65)          ; => "senior"
```

By now you should be able to *predict*: 3 is under 5 → "free"; 17 is under
18 → "child"; 30 fails 5, 18, passes 65 → "adult"; 65 fails every `<`
test → `else` → "senior". When you can narrate a `cond` like that without
thinking, you've got it.

---

## 7. `if` vs `cond` — how to choose

| Situation | Use | Why |
|---|---|---|
| Exactly two cases | `if` | The shape *is* the two branches |
| 3+ cases | `cond` | One question per case, flat and readable |
| Two cases but the logic is "otherwise" | `cond` with `else` | `else` reads better than a negation |
| Nested `if` starts forming a staircase | `cond` | The staircase is a bug factory |

The HtDP recommendation, bluntly: **`cond` is the default; `if` is the
special case.** When in doubt, use `cond` — it generalizes cleanly to the
templates you'll derive from structured data later.

Here's the staircase `cond` eliminates — it *works*, and that's the trap:

```racket
;; Nested-if horror show — works, but why?:
(define (sign-with-nested-if n)
  (if (< n 0)
      'negative
      (if (= n 0)
          'zero
          'positive)))
(sign-with-nested-if -5)   ; => 'negative
(sign-with-nested-if 0)    ; => 'zero
(sign-with-nested-if 5)    ; => 'positive
```

```racket
;; Compare readability with the cond version of sign above.
;; The nesting "staircase" is exactly the bug factory cond eliminates.
```

The staircase is the same logic as the `cond` version of `sign` — but every
additional `else`-nested `if` pushes the "rest" of the program one level
deeper in parentheses. At three levels it's already hard to read; at six it's
a debugging nightmare. `cond` flattens the staircase into one list of
clauses. This is the pattern: **as soon as an `else` branch contains another
`if`, reach for `cond`.**

---

## 8. Gotchas

1. **`if` takes exactly three things.** `(if (> x 0) "pos")` — missing the
   false branch — is an error. Two branches, always. If you find yourself
   wanting a third, you want `cond`.
2. **`else` must be last.** Any clause after `else` is unreachable dead
   code — and Racket *rejects* a misplaced `else` with an error. If you get
   "else: not allowed here", it's a clause-order problem.
3. **Clause order is logic.** In `bmi-category`, `[(< bmi 30) "overweight"]`
   placed first would classify BMI 22 as overweight. The first `#true` wins;
   thresholds must be consistently ordered, guards first.
4. **`(if p #true #false)` is noise.** The comparison already produces a
   Boolean. Deleting the `if` is not an optimization, it's a correction.
5. **`'positive` is not `"positive"`.** Symbols and strings are different
   types. `(symbol=? 'a "a")` is an error — don't mix them in `cond`
   questions.
6. **Symbols print with the quote** in the CLI (`'negative`). If you see a
   stray quote in output, you didn't write `"..."` — you wrote `'...`, and
   that's a data-type decision, not a typo.
7. **Missing `else` on untrusted input.** `traffic-light-action` can omit
   `else` because its input is *defined* to be one of three symbols. If your
   function receives arbitrary input (like `season`'s month numbers), the
   missing `else` means an error on bad data — decide deliberately which
   behavior you want.

---

## Why this matters

Conditionals are the first place your programs do something other than
compute — they *react*. Every user-facing feature you've ever used is a
staircase of decisions: form validation, pricing tiers, game rules,
navigation logic. And the skills in this lesson — ordered thresholds, guard
clauses, tags, flat `cond`s over nested `if`s — are exactly the ones that
separate readable decision code from unmaintainable spaghetti. They'll also
reappear verbatim next unit: the "one `cond` clause per case in the data
definition" pattern is *the* template for structured and mixed data, and
symbols-as-tags are how mixed data distinguishes its cases.

## Fun hook

Your `traffic-light-action` function is, essentially, the decision logic
inside a real traffic controller — and the "first `#true` wins" rule is why
real controllers are built with cascades of priority checks rather than
unordered condition lists. Meanwhile, `sign` producing `'positive`/`'zero`/
`'negative` is a miniature version of how a compiler classifies
numbers, symbols, and types before optimizing code. And `bmi-category`'s
guard clause is the same pattern as the "check for null first" rule that
prevents millions of real-world crashes: *handle the broken input before the
real cases, always.* You're not learning toy examples; you're learning the
skeleton of every decision system ever shipped.

---

## Practice pointers

- Re-run `04-conditionals.rkt` and match every printed value. Pay special
  attention to `'negative` vs `"negative"` in the output — that quote is the
  symbol/string difference made visible.
- Hand-trace `(grade 59)` and `(bmi-category 0)` by substitution. For
  `(grade 59)`, watch all five questions get checked; for `(bmi-category 0)`,
  watch the guard claim the case before the ranges even matter.
- Do the exercises in `assignments.md` (problems 4.1–4.6): `sign`-family,
  `season`, `days-in-month`, `fizzbuzz`, rock-paper-scissors. Each one is a
  different flavor of the same `cond` discipline.
