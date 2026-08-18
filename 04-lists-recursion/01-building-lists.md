# 04 — 01: Building and Taking Apart Lists

> **Language level:** BSL. Run everything below with `racket 01-building-lists.rkt`
> (every expression prints; the printed values are the proof).

## Learning goals

By the end of this file you should be able to:

- Explain what a list is and why `empty` + `cons` are the only two things you need to build any list.
- Build lists with nested `cons`, and read them back with `first` / `rest`.
- Ask a list who it is with the predicates `empty?` and `cons?`.
- Use the built-in list functions `length`, `append`, `reverse`, `member?`, and `list-ref` without looking them up.
- Write tiny helper functions that reach into a list (`my-second`, `my-third`) using only `first`/`rest`.
- Recognize the `(list ...)` shorthand as sugar for the same nested-`cons` structure, and know that the even shorter `'(...)` quote form arrives with the BSL+ unlock in file 02.

A list is the first data you've met that can hold **any number** of values — zero, three, or a million. That single fact is what makes lists the engine of almost everything that follows.

---

## 1. The empty list

The simplest list that can exist contains nothing. In BSL it has a name:

```racket
empty                            ; prints '()
(empty? empty)                   ; #true
(cons? empty)                    ; #false
```

`empty` is a *value*, exactly like `3` or `"hi"`. It prints as `'()` — the quote-notation you'll officially unlock later. `empty?` is a question (a predicate) that answers `#true` only for `empty`.

**Pause.** Why do we need a special "nothing" list at all? Because a list is a chain, and every chain has to end somewhere. `empty` is the end of every chain. Without it, you could never stop building.

---

## 2. `cons`: glue one value onto the front

`cons` (short for *construct*) takes **two** arguments — a value and a list — and returns a new list with that value stuck on the front:

```racket
(cons 1 empty)                   ; (list 1)
(cons "milk" empty)              ; (list "milk")
(cons #true empty)               ; (list #true)
```

The first argument can be **any** value: a number, a string, a boolean, even a list (we'll see that in section 8). The second argument **must be a list**. `(cons 1 2)` is an error — you can't glue a number onto a number. This is the first list gotcha: *`cons` always takes (value, list)*.

Think of `cons` as the check-in counter at an airport: you hand it one passenger (the value) and the flight manifest (the list), and it prints a new manifest with the passenger at the front. The passenger never jumps the queue — they go *first*, every time.

---

## 3. Nested cons: longer lists

One `cons` gives you a one-element list. Two nested `cons`es give you two elements. The pattern continues forever:

```racket
(cons 1 (cons 2 empty))          ; (list 1 2)
(cons 1 (cons 2 (cons 3 empty)))
(cons 1 (cons 2 (cons 3 (cons 4 (cons 5 empty)))))
```

Read the second one from the **inside out**: `(cons 3 empty)` is `(list 3)`; glue `2` onto that front and you get `(list 2 3)`; glue `1` onto *that* front and you get `(list 1 2 3)`.

A list is a **chain of cons cells ending in `empty`**. Draw it:

```
(cons 1 (cons 2 (cons 3 empty)))

   +---+        +---+        +---+
   | 1 |  --->  | 2 |  --->  | 3 |  --->  empty
   +---+        +---+        +---+
    first        first        first
```

Each box is one `cons`: it holds **one** value and a **pointer** to the rest of the chain. The `rest` of the last box points at `empty`, the terminator. This picture is not a metaphor — `first` and `rest` literally walk this chain, and the substitution traces in file 02 will follow the arrows.

### Boxes and trains

A list is a train. Each boxcar is a `cons`, each boxcar carries exactly one passenger (the value), and the last boxcar is coupled to `empty` — the caboose that means "no more cars." You can make the train as long as you like, but you can only ever add a car **at the front** of the train. That front-only rule is the single most important mechanical fact about lists, and it explains why `reverse` exists (section 7), why `my-reverse` is a real algorithm (assignments), and why building a list front-to-back is natural while back-to-front requires thought.

---

## 4. Give lists names

Typing long `cons` chains is miserable. Name them with `define`:

```racket
(define ages (cons 18 (cons 19 (cons 21 empty))))
ages
(define days (cons "Mon" (cons "Tue" (cons "Wed" empty))))
days
(define one-two-three (cons 1 (cons 2 (cons 3 empty))))
one-two-three
```

From here on I'll use `one-two-three` as our pet list. Whenever you see it, remember it is *literally* the three-box chain from section 3.

---

## 5. `first`: the front element

`first` takes a nonempty list and returns its **first element**:

```racket
(first one-two-three)            ; 1
(first (cons 42 empty))          ; 42
```

The result is the *value itself*: `(first one-two-three)` is the number `1`, not a list. If you ask for `(first empty)`, BSL signals an error — there is nothing to take. That's not a bug in your program, it's a bug in your *assumption*: you thought the list had an element when it didn't.

---

## 6. `rest`: everything except the front

`rest` takes a nonempty list and returns the list of **everything after the front**:

```racket
(rest one-two-three)             ; (list 2 3)
(rest (rest one-two-three))      ; (list 3)
(rest (rest (rest one-two-three)))  ; '()
```

Watch what happens on the third line: after three `rest`s we've walked off the end of the chain and landed on `empty`. And `(rest empty)` is an error, same rule as `first`. So `first` and `rest` are a matched pair: `first` returns a *value*, `rest` returns a *list*. Every list is exactly one `(cons (first L) (rest L))` for nonempty `L` — the chain and its two accessors are made for each other.

---

## 7. Chaining: reaching deeper elements

`first` gets element 0; `first` of `rest` gets element 1; and so on:

```racket
(first (rest one-two-three))          ; 2
(first (rest (rest one-two-three)))   ; 3
```

Read the second one right-to-left: `(rest (rest L))` is the chain with the first two boxes removed, then `first` grabs the new front. This *is* indexing — you're just doing it by hand.

**Worked example 1 — the design recipe for a tiny function.** *Problem:* stop writing `(first (rest lst))` everywhere. *Signature and purpose:* `my-second : List-of-numbers -> Number` produces the second element. *Code:*

```racket
(define (my-second lst) (first (rest lst)))
(define (my-third lst) (first (rest (rest lst))))
(my-second one-two-three)        ; 2
(my-third one-two-three)         ; 3
```

*Substitution trace of `(my-third (list 10 20 30))`:*

```text
(my-third (list 10 20 30))
= (first (rest (rest (list 10 20 30))))   ; replace the body
= (first (rest (list 20 30)))             ; inner rest
= (first (list 30))                       ; outer rest
= 30
```

*Output:* `2`, `3` (and the trace's final value is `30`). Notice how the trace is nothing but the substitution rule you already know from earlier units — a function call is replaced by its body with the argument substituted in. Nothing new happens in recursion; the same rule just fires over and over.

**Worked example 2 — a function that produces a list.** *Problem:* grab the first two elements. *Code:*

```racket
(define (first-two lst) (list (first lst) (my-second lst)))
(first-two one-two-three)        ; (list 1 2)
```

*Trace of `(first-two (list 7 8 9))`:*

```text
(first-two (list 7 8 9))
= (list (first (list 7 8 9)) (my-second (list 7 8 9)))
= (list 7 (first (rest (list 7 8 9))))
= (list 7 (first (list 8 9)))
= (list 7 8)
```

*Output:* `(cons 1 (cons 2 '()))` — BSL prints that as a cons chain, which is exactly what `(list 1 2)` is. Note the output type: a **list**, because the problem asked for elements, not an element.

---

## 8. Predicates: `empty?` and `cons?`

A predicate is a function that answers a yes/no question. The two list predicates are opposites:

| Expression | Meaning | `one-two-three` | `empty` |
|---|---|---|---|
| `(empty? L)` | "Is L the empty list?" | `#false` | `#true` |
| `(cons? L)` | "Is L a cons pair (nonempty)?" | `#true` | `#false` |

```racket
(empty? one-two-three)                    ; #false
(cons? one-two-three)                     ; #true
(empty? (rest (rest (rest one-two-three))))  ; #true
(cons? (rest (rest (rest one-two-three))))   ; #false
```

Every list is **either** `empty` **or** a `cons`. There is no third kind. That "one of two possibilities" fact is the entire basis for the recursion template in file 02 — memorize it now: *the predicates `empty?`/`cons?` are how a program asks a list which of the two kinds it is.*

---

## 9. `length`

`length` counts the boxes in the chain:

```racket
(length empty)                   ; 0
(length one-two-three)           ; 3
(length days)                    ; 3
```

`(length empty)` is `0`, not an error. Counting nothing gives zero, and the empty list is a perfectly valid list.

---

## 10. `append`: two lists become one

`append` takes **two lists** and returns their concatenation — every element of the first, then every element of the second:

```racket
(append one-two-three (list 4 5))
(define vowels (list "a" "e" "i"))
(define consonants (list "b" "c" "d"))
(append vowels consonants)       ; (list "a" "e" "i" "b" "c" "d")
(append empty one-two-three)     ; (list 1 2 3)
(append one-two-three empty)     ; (list 1 2 3)
```

`append` does **not** modify either input — it builds a brand-new chain. `vowels` is still `(list "a" "e" "i")` after the call; the result is a *third* list. Both inputs can be `empty` (then the result is `empty`), and one-sided empties are fine. Note the difference from `cons`: `(cons 1 L)` puts `1` *in front of* `L`; `(append A B)` puts *every element of* `A` in front of `B`. `cons` takes a value and a list; `append` takes two lists. Mixing them up is one of the most common early list bugs.

---

## 11. `reverse`

`reverse` flips the chain end for end:

```racket
(reverse one-two-three)          ; (list 3 2 1)
(reverse (list "a" "b" "c" "d")) ; (list "d" "c" "b" "a")
```

Why does this function exist when the built-in answer is "build front-to-back"? Because real programs collect data in the order it arrives — timestamps, log lines, queue entries — and often need to present it newest-first. `reverse` is one of those functions you'll re-implement by hand in the assignments, and when you do you'll see it's *not* trivial: you cannot just walk the chain, because you can only add to the front.

---

## 12. `member?`: is a value in the list?

`member?` takes a value and a list and answers `#true` if the value appears anywhere:

```racket
(member? 2 one-two-three)        ; #true
(member? 9 one-two-three)        ; #false
(member? "Mon" days)             ; #true
(member? "Sat" days)             ; #false
```

**Worked example 3 — the membership question in practice.** *Problem:* does this week's grocery list include eggs? *Data:*

```racket
(define days (cons "Mon" (cons "Tue" (cons "Wed" empty))))
```

*Reasoning:* `member?` searches the whole chain, not just the front — so it must be implemented by walking, which is recursion, which is file 02. For now, just use it. *Output:* `#true` for `"Mon"`, `#false` for `"Sat"`.

---

## 13. `list-ref`: indexing, counting from 0

`list-ref` takes a list and a **0-based index** and returns the element at that position:

```racket
(list-ref one-two-three 0)       ; 1
(list-ref one-two-three 2)       ; 3
(define nums (list 4 8 15 16 23 42))
(list-ref nums 0)                ; 4
(list-ref nums 5)                ; 42
```

Index `0` is the first element. This is the same convention as every programming language you'll meet, and the same as `(first lst)`. The maximum valid index is `(- (length lst) 1)` — ask for `6` on `nums` and you get an error, because there are only six boxes, numbered 0 through 5.

**Worked example 4 — the last element, two idioms.** *Problem:* get the final element of a list *without knowing its length*. *First way — compute the index:*

```racket
(define payroll (list 18 19 21 25 30))
(list-ref payroll (- (length payroll) 1))  ; 30
```

*Trace:*

```text
(list-ref payroll (- (length payroll) 1))
= (list-ref payroll (- 5 1))
= (list-ref payroll 4)
= 30
```

*Second way — flip and grab the front:*

```racket
(first (reverse payroll))                   ; 30
```

*Output:* `30` twice. Both work; the second reads beautifully once you trust `reverse`. Notice the design-recipe shape even here: state the problem, give a signature (`list-ref : List Nat -> value`), test the boundary (index `length-1`), then verify by trace.

---

## 14. `(list ...)`: the constructor shorthand

Typing `(cons 1 (cons 2 (cons 3 empty)))` for a hundred-element list is insane. The `(list ...)` form is the same construction in a flat package:

```racket
(list 1 2 3)                     ; (list 1 2 3)
(equal? (list 1 2 3) one-two-three)  ; #true
```

`(list 1 2 3)` **is** `(cons 1 (cons 2 (cons 3 empty)))` — `equal?` confirms they're the same value. `(list ...)` takes any number of arguments and conses them all onto `empty` in order.

**The BSL+ unlock.** There is an even shorter form, `'(1 2 3)` — the quote. It is sugar for the same nested cons. But it requires the **BSL+** reader (which we unlock in file 02, because file 02 needs it for readable examples). From file 02 on, we'll freely mix `(cons 1 (cons 2 (cons 3 empty)))`, `(list 1 2 3)`, and `'(1 2 3)` — they are three spellings of one value, and the CLI proof in 02 shows all three print identically. The pedagogical order matters: you must be able to *see* the chain structure before you're allowed to hide it with sugar.

---

## 15. A list can hold lists

The first argument of `cons` can be any value — including another list:

```racket
(list (list 1 2) (list 3 4 5))   ; (list (list 1 2) (list 3 4 5))
(first (list (list 1 2) (list 3 4 5)))  ; (list 1 2)
(length (list (list 1 2) (list 3 4 5))) ; 2
```

The outer list has **two** elements, and each element is itself a list. This is the seed of trees (unit 05) — data nested inside data, where the shape of the data dictates the shape of the code that processes it. Keep this example in your pocket; you'll meet its formal data definition soon.

**Worked example 5 — what can a list hold?** *Problem:* inventory the element types. *Answer:* numbers (`ages`), strings (`days`), booleans (`(cons #true empty)`), and lists (`(list (list 1 2) (list 3 4 5))`). The only rule: every element of one list has the same type in well-designed programs — a list of numbers or a list of strings, not a tossed salad. That discipline is what lets us write the *data definitions* that drive file 02.

---

## 16. Exercises (solved in the file, check the output)

**Exercise A — build the same list three ways.** Build `(list 1 4 9 16 25)` with nested `cons`/`empty` and with `(list ...)`, and verify they're equal:

```racket
(define squares-a (cons 1 (cons 4 (cons 9 (cons 16 (cons 25 empty))))))
(define squares-b (list 1 4 9 16 25))
squares-a
squares-b
(check-expect squares-a squares-b)
```

*Output:* both print as the same five-box chain `(cons 1 (cons 4 (cons 9 (cons 16 (cons 25 '())))))`, and the `check-expect` passes (silently — remember, `check-expect` only surfaces in DrRacket; the printed values are your CLI proof). The third way, `'(1 4 9 16 25)`, appears in the verified solutions file once BSL+ is unlocked.

**Exercise B — bare expressions.** Given a defined list, answer questions with single expressions:

```racket
(define lst (list 4 8 15 16 23 42))
(first lst)                      ; 4
(my-third lst)                   ; 15
(rest lst)                       ; (list 8 15 16 23 42)
(empty? lst)                     ; #false
(reverse lst)                    ; (list 42 23 16 15 8 4)
(member? 7 lst)                  ; #false
(list-ref lst 3)                 ; 16
```

*Output:* `4`, `15`, `(cons 8 (cons 15 (cons 16 (cons 23 (cons 42 '())))))`, `#false`, the reversed chain, `#false`, `16`. Before running, cover the comments and predict each value — prediction-then-check is the fastest way to build list intuition.

---

## Gotchas

- **`cons` takes (value, list).** `(cons 1 2)` and `(cons (list 1 2) 3)` are errors. The second argument is always a list.
- **`first`/`rest` on `empty` is an error.** Both require a nonempty list. When your program crashes here, the fix is usually upstream: you assumed data you didn't have.
- **`(list ...)` and `'(...)` are sugar, not new kinds of data.** The chain of cons cells ending in `empty` is the only real structure.
- **`append` vs `cons`:** `(cons x L)` prepends one value; `(append A B)` concatenates two lists. If you're trying to `append` a number onto a list, you need `(cons n L)` or `(append L (list n))`.
- **Indexes start at 0.** `(list-ref L 1)` is the *second* element.
- **`second` and `third` are taken.** BSL already defines them, so our helpers are named `my-second`/`my-third`. (You'll see the error message if you try to re-define a built-in — it's a language-level guard, not a typo.)
- **Printing shows the structure.** In plain BSL, lists print as explicit cons chains `(cons 1 (cons 2 '()))` — that's a feature: the output shows you the boxes. From 02 on, BSL+ prints the `(list 1 2 3)` spelling. Same value, different wallpaper.

## Why this matters

Every program that handles more than one value at a time is really handling a list, and every list algorithm in this course — sums, searches, sorting, trees — is built from exactly the five tools in this file: `empty`, `cons`, `first`, `rest`, and the predicates. The built-ins `length`, `append`, `reverse`, `member?`, `list-ref` are the vocabulary you'll re-implement by hand over the next two files; you cannot re-implement what you can't name.

## Fun hook

The front-only rule of `cons` is why Racket lists are like a stack of plates at a buffet: you can only add to the top, and you can only take from the top. The plate *underneath* stays hidden until the one above it is gone. That's why `first` is cheap and instant, and why getting to element 999 of a 1000-element list means walking past 999 plates. In file 02, the recursion template will turn that walk into a one-liner — and you'll never see a list the same way again.

**Next:** `02-structural-recursion.md` — the data definition and the template that turns "walk the chain" into a four-line function.
