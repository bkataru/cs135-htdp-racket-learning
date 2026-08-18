# Unit 04 — Assignments: Lists and Structural Recursion

Work these in order: **In-class** problems 1–5 warm you up on the file-01 vocabulary and the file-02 template. **Homework** problems 6–14 go from filling the template to inventing new template shapes. No solutions here — check yourself against `answers.md` (prose + traces) and `solutions.rkt` (verified code). Run your answers with `racket your-file.rkt`; the printed values are your proof.

Rules of the game:

- Write the data definition and template *first*, then fill it. You're graded on process, not just the answer.
- Every function needs a signature, a purpose statement, and `check-expect` examples (2–3 each) *before* the `define`.
- Don't redefine BSL built-ins: `length` → `my-length`, `append` → `my-append`, etc.
- When a problem says "(nonempty)", the precondition is part of the contract — decide (and document) what happens on `empty`, even if that's just "unspecified, don't call it that way".

---

## In-class

### 1. Build the same list three ways (warm-up)

Build the list of the first five square numbers, `(1 4 9 16 25)`, three different ways in one file: nested `cons`/`empty`, `(list ...)`, and — if you're running BSL+ — the quote form `'(1 4 9 16 25)`. Give each a name (`squares-cons`, `squares-list`, `squares-quote`) and add `check-expect`s proving all three are equal.

**I/O:** each definition evaluates to the same list; the `check-expect`s pass silently.

### 2. Last element, two ways

Given `(define lst (list 7 14 21 28))`:

- **2a.** Write `last-element : List-of-numbers -> Number` that produces the last element of any nonempty list, using `list-ref` and `length` — do **not** hardcode the index.
- **2b.** Write one bare expression (no function) that grabs the last element of `lst` using only nested `first`/`rest`.

**I/O:** `(last-element '(7 14 21 28))` → `28`; the bare expression also → `28`.

### 3. `my-length`

Reimplement the built-in `length` from the template. Do not call `length`.

**Signature:** `my-length : List-of-numbers -> Number` — "produces how many elements are in lst."

**I/O:** `(my-length empty)` → `0`; `(my-length '(9 8 7 6))` → `4`.

### 4. `product`

Multiply all the numbers in a list. Think hard about the base case *before* you write it — what value multiplies with anything and changes nothing?

**Signature:** `product : List-of-numbers -> Number`.

**I/O:** `(product empty)` → `1`; `(product '(2 3 4))` → `24`.

### 5. `all-positive?`

Is every number in the list strictly greater than 0?

**Signature:** `all-positive? : List-of-numbers -> Boolean`.

**I/O:** `(all-positive? '(1 2 3))` → `#true`; `(all-positive? '(1 -2 3))` → `#false`. (Decide and defend: what does the empty list answer?)

---

## Homework

### 6. `count-evens`

Count how many elements of a list are even.

**Signature:** `count-evens : List-of-numbers -> Number`.

**I/O:** `(count-evens empty)` → `0`; `(count-evens '(1 2 3 4 5 6))` → `3`; `(count-evens '(2 4 6))` → `3`.

*Hint:* the recursive case needs an inner decision — is the first element even or not? You'll use `even?` and a nested `cond` (or `add1`/skip logic).

### 7. `my-max`

Produce the largest number in a (nonempty) list.

**Signature:** `my-max : List-of-numbers -> Number`. Precondition: lst is nonempty; document what happens if it isn't (your choice — unspecified is fine, but say so).

**I/O:** `(my-max '(3 1 4 1 5 9 2 6))` → `9`; `(my-max '(7))` → `7`.

*Hint:* the base case is a one-element list, not the empty list — think about `(empty? (rest lst))`. The recursive case compares the first element against the max of the rest.

### 8. `contains?`

Does a given number appear anywhere in the list?

**Signature:** `contains? : List-of-numbers Number -> Boolean`.

**I/O:** `(contains? '(4 8 15 16 23 42) 16)` → `#true`; `(contains? '(4 8 15 16 23 42) 7)` → `#false`.

*Hint:* this is the `or` mirror of `all-positive?`'s `and`. Bonus question: in the trace, why does the successful search stop early?

### 9. `all-caps`

Produce a new list where every string is uppercased. Use the built-in `string-upcase` on each element.

**Signature:** `all-caps : List-of-strings -> List-of-strings`.

**I/O:** `(all-caps empty)` → `empty`; `(all-caps '("hi" "there"))` → `'("HI" "THERE")`.

*Hint:* output is a list → base case is `empty` → recursive case is a `cons`. It's `double-all` with `string-upcase` instead of `* 2`.

### 10. `my-append`

Reimplement the built-in `append`: `(my-append '(1 2) '(3 4))` → `'(1 2 3 4)`.

**Signature:** `my-append : List-of-numbers List-of-numbers -> List-of-numbers`.

**I/O:** `(my-append empty empty)` → `empty`; `(my-append '(1 2) '(3 4))` → `'(1 2 3 4)`.

*Hint (the hard part):* which list do you recurse on? The answer is *one* of them — and the base case, unusually, returns the *other* list. Trace `(my-append '(1 2) '(3 4))` by hand before you code.

### 11. `my-reverse`

Reimplement the built-in `reverse` without calling it.

**Signature:** `my-reverse : List-of-numbers -> List-of-numbers`.

**I/O:** `(my-reverse empty)` → `empty`; `(my-reverse '(1 2 3 4))` → `'(4 3 2 1)`.

*Hint:* `cons` only adds to the front. To put `(first lst)` at the *end*, you need `append` and a one-element list. Expect your trace to look like `count-up`'s tower of appends.

### 12. `zip-sum` (two-list template)

Pairwise sums of two **same-length** lists: `(zip-sum '(1 2 3) '(10 20 30))` → `'(11 22 33)`.

**Signature:** `zip-sum : List-of-numbers List-of-numbers -> List-of-numbers`. Precondition: both lists have equal length.

**I/O:** `(zip-sum empty empty)` → `empty`; `(zip-sum '(1 2 3) '(10 20 30))` → `'(11 22 33)`.

*Hint:* a new template shape — recurse on *both* lists at once, checking `(empty? lst1)` (which, given the precondition, means both are empty) and combining `(first lst1)` with `(first lst2)`.

### 13. `running-sum` (challenge)

Produce the running totals: `(running-sum '(1 2 3 4))` → `'(1 3 6 10)` — each element is the sum of everything up to and including it.

**Signature:** `running-sum : List-of-numbers -> List-of-numbers`.

**I/O:** `(running-sum empty)` → `empty`; `(running-sum '(1 2 3 4))` → `'(1 3 6 10)`.

*Hint:* each recursive call needs to know the *total so far* — information that isn't in the list. The fix: write a helper `running-sum-acc : List-of-numbers Number -> List-of-numbers` that threads the running total down the recursion, and have `running-sum` call it with an initial total of `0`. This is your first taste of an **accumulator** (formally a unit-07 topic — the helper's first argument still follows the template; the second argument just carries extra state). If you've solved it, trace `(running-sum '(1 2 3))` by hand.

### 14. `longest-string` (challenge)

Produce the longest string in a (nonempty) list of strings. Ties: keep the earlier one.

**Signature:** `longest-string : List-of-strings -> String`. Precondition: lst is nonempty.

**I/O:** `(longest-string '("cat" "hippopotamus" "dog"))` → `"hippopotamus"`; `(longest-string '("a"))` → `"a"`.

*Hint:* like `my-max`, but the comparison uses `string-length` and the result is a *string*, not a number — so the base case and both cond branches return strings. Watch that the recursive call `(longest-string (rest lst))` appears (twice!) inside the comparison — that's the "combine" step doing double duty.

---

## When you're done

- Verify every function with `racket your-file.rkt` and confirm the printed values match the I/O above.
- Read `answers.md` for the reasoning and hand-traces, then compare against `solutions.rkt` (which is the same code, verified).
- Be able to hand-trace, from memory, `(my-length '(5 6 7))` and `(sum '(1 2 3))` — those two traces are the whole unit in miniature.
