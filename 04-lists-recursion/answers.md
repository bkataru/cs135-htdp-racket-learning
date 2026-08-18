# Unit 04 — Answers and Explanations

Every function below is the verified code from `solutions.rkt` (run `racket solutions.rkt` to see it execute). Each solution shows the reasoning you should be able to reproduce: data definition → template → fill → test. Traces are by hand.

---

## In-class

### 1. Build the same list three ways

All three spellings produce the same five-box chain. `(list ...)` and `'(...)` are reader sugar for the nested cons; `equal?` compares structure, not spelling.

```racket
(define squares-cons (cons 1 (cons 4 (cons 9 (cons 16 (cons 25 empty))))))
(define squares-list (list 1 4 9 16 25))
(define squares-quote '(1 4 9 16 25))
(check-expect squares-cons squares-list)
(check-expect squares-cons squares-quote)
```

**Why it works:** `(list 1 4 9 16 25)` expands, at read time, to exactly `(cons 1 (cons 4 (cons 9 (cons 16 (cons 25 empty)))))` — same value, same boxes, just fewer keystrokes.

### 2. Last element, two ways

**2a.** The maximum valid index is `(length lst) - 1` (indexing starts at 0):

```racket
;; last-element : List-of-numbers -> Number
;; produces the last element of lst (requires: lst is nonempty)
(check-expect (last-element '(7 14 21 28)) 28)
(define (last-element lst)
  (list-ref lst (- (length lst) 1)))
```

**2b.** Walk the chain by hand with nested `first`/`rest` — this is exactly what `list-ref` does internally:

```racket
(define lst4 '(7 14 21 28))
(first (rest (rest (rest lst4))))  ; 28
```

**Trace of the bare expression:**

```text
(first (rest (rest (rest '(7 14 21 28)))))
= (first (rest (rest '(14 21 28))))
= (first (rest '(21 28)))
= (first '(28))
= 28
```

### 3. `my-length`

Template filled: base case `0` (the empty list has zero elements), recursive case `(+ 1 (my-length (rest lst)))` — each element contributes a constant `1`.

```racket
;; my-length : List-of-numbers -> Number
(check-expect (my-length empty) 0)
(check-expect (my-length '(9 8 7 6)) 4)
(define (my-length lst)
  (cond
    [(empty? lst) 0]
    [else (+ 1 (my-length (rest lst)))]))
```

**Trace of `(my-length '(9 8 7 6))`:**

```text
(my-length '(9 8 7 6))
= (+ 1 (my-length '(8 7 6)))
= (+ 1 (+ 1 (my-length '(7 6))))
= (+ 1 (+ 1 (+ 1 (my-length '(6)))))
= (+ 1 (+ 1 (+ 1 (+ 1 (my-length '())))))
= (+ 1 (+ 1 (+ 1 (+ 1 0))))
= 4
```

### 4. `product`

The base case is the **identity for multiplication**: `1`. (For addition it was `0`.) Multiplying "no numbers" by the elements must leave them unchanged: `(* 1 2 3 4) = 24`.

```racket
;; product : List-of-numbers -> Number
;; produces the product of all numbers in lst
(check-expect (product empty) 1)
(check-expect (product '(2 3 4)) 24)
(define (product lst)
  (cond
    [(empty? lst) 1]
    [else (* (first lst) (product (rest lst)))]))
```

**Trace:** `(product '(2 3 4))` = `(* 2 (* 3 (* 4 1)))` = `24`. If you wrote base case `0`, the trace collapses: `(* 2 (* 3 (* 4 0)))` = `0` — the classic identity bug.

### 5. `all-positive?`

Base case `#true`: the empty list is vacuously "all positive" — nothing in it is non-positive, so the claim holds. Recursive case: `and` requires the first element to be positive *and* the rest to be all positive.

```racket
;; all-positive? : List-of-numbers -> Boolean
(check-expect (all-positive? '(1 2 3)) #true)
(check-expect (all-positive? '(1 -2 3)) #false)
(define (all-positive? lst)
  (cond
    [(empty? lst) #true]
    [else (and (positive? (first lst)) (all-positive? (rest lst)))]))
```

**Trace of the failing case:** `(all-positive? '(1 -2 3))` → `(and #true (and #false ...))` → `#false`. The `and` short-circuits at the first `#false` — the recursion never examines the `3`.

---

## Homework

### 6. `count-evens`

Output is a `Number`, so base case is `0`. The recursive case forks on whether the first element is even: count it (`add1`) or skip it (just recurse).

```racket
;; count-evens : List-of-numbers -> Number
;; produces how many elements of lst are even
(check-expect (count-evens empty) 0)
(check-expect (count-evens '(1 2 3 4 5 6)) 3)
(check-expect (count-evens '(2 4 6)) 3)
(define (count-evens lst)
  (cond
    [(empty? lst) 0]
    [else (cond
            [(even? (first lst)) (add1 (count-evens (rest lst)))]
            [else (count-evens (rest lst))])]))
```

**Trace of `(count-evens '(1 2 3 4 5 6))` (compressed):**

```text
(count-evens '(1 2 3 4 5 6))
= (count-evens '(2 3 4 5 6))                    ; 1 odd: skip
= (add1 (count-evens '(3 4 5 6)))               ; 2 even: count
= (add1 (count-evens '(4 5 6)))                 ; 3 odd: skip
= (add1 (add1 (count-evens '(5 6))))            ; 4 even: count
= (add1 (add1 (count-evens '(6))))              ; 5 odd: skip
= (add1 (add1 (add1 (count-evens '()))))        ; 6 even: count
= (add1 (add1 (add1 0)))
= 3
```

### 7. `my-max`

The base case is a **one-element** list — `(empty? (rest lst))` — whose max is that single element. The recursive case compares the first element against the max of the rest. The precondition (nonempty input) is documented in the purpose; on `empty` the behavior is unspecified, which is fine because the contract forbids calling it that way.

```racket
;; my-max : List-of-numbers -> Number
;; produces the largest number in lst (requires: lst is nonempty)
(check-expect (my-max '(3 1 4 1 5 9 2 6)) 9)
(check-expect (my-max '(7)) 7)
(define (my-max lst)
  (cond
    [(empty? (rest lst)) (first lst)]
    [else (max (first lst) (my-max (rest lst)))]))
```

**Trace of `(my-max '(3 1 4))`:**

```text
(my-max '(3 1 4))
= (max 3 (my-max '(1 4)))
= (max 3 (max 1 (my-max '(4))))
= (max 3 (max 1 4))              ; base: one-element list
= (max 3 4)
= 4
```

**Why not base case on `empty`?** The empty list has no first element to return — there is no sensible "max of nothing." One-element base is the smallest input that has an answer. (If you wanted `empty` → some sentinel, you'd be inventing a value the signature doesn't allow.)

### 8. `contains?`

The `or` mirror of `all-positive?`'s `and`: the number is in the list if it *is* the first element or it's in the rest. Base case `#false`: an empty list contains nothing.

```racket
;; contains? : List-of-numbers Number -> Boolean
;; produces #true if n appears in lst
(check-expect (contains? '(4 8 15 16 23 42) 16) #true)
(check-expect (contains? '(4 8 15 16 23 42) 7) #false)
(define (contains? lst n)
  (cond
    [(empty? lst) #false]
    [else (or (= (first lst) n) (contains? (rest lst) n))]))
```

**Trace of the successful search:**

```text
(contains? '(4 8 15 16 23 42) 16)
= (or (= 4 16) (contains? '(8 15 16 23 42) 16))
= (or #false (or (= 8 16) (contains? '(15 16 23 42) 16)))
= (or #false (or #false (or (= 15 16) (contains? '(16 23 42) 16))))
= (or #false (or #false (or #false (or (= 16 16) ...))))
= #true                       ; short-circuit: (or #true ...) stops
```

The bonus question's answer: the `or` short-circuits the moment a `#true` appears, so the search stops digging — but a failed search must examine every element before the base case answers `#false`.

### 9. `all-caps`

`double-all` with `string-upcase` in place of `* 2`. Output is a list → base case is `empty` → recursive case conses the transformed first element onto the transformed rest.

```racket
;; all-caps : List-of-strings -> List-of-strings
;; produces a list with every string uppercased
(check-expect (all-caps empty) empty)
(check-expect (all-caps '("hi" "there")) '("HI" "THERE"))
(define (all-caps lst)
  (cond
    [(empty? lst) empty]
    [else (cons (string-upcase (first lst)) (all-caps (rest lst)))]))
```

**Trace of `(all-caps '("hi" "there"))`:**

```text
(all-caps '("hi" "there"))
= (cons (string-upcase "hi") (all-caps '("there")))
= (cons "HI" (cons (string-upcase "there") (all-caps '())))
= (cons "HI" (cons "THERE" empty))
= '("HI" "THERE")
```

### 10. `my-append`

The hard part (per the hint): recurse on the **first** list. The base case is the interesting one — when the first list is empty, the answer is the *second* list, unchanged. That's why the base case returns `lst2` and not `empty`: the output type is a list, and the correct list for `(my-append empty lst2)` is `lst2`.

```racket
;; my-append : List-of-numbers List-of-numbers -> List-of-numbers
;; produces lst1 followed by lst2
;; recurse on the FIRST list; base case returns the SECOND list
(check-expect (my-append empty empty) empty)
(check-expect (my-append '(1 2) '(3 4)) '(1 2 3 4))
(define (my-append lst1 lst2)
  (cond
    [(empty? lst1) lst2]
    [else (cons (first lst1) (my-append (rest lst1) lst2))]))
```

**Trace of `(my-append '(1 2) '(3 4))` — by hand:**

```text
(my-append '(1 2) '(3 4))
= (cons 1 (my-append '(2) '(3 4)))        ; first element moved to the front
= (cons 1 (cons 2 (my-append '() '(3 4))))
= (cons 1 (cons 2 '(3 4)))                ; base case returns lst2 untouched
= '(1 2 3 4)
```

**Why recurse on the first list and not the second?** The template says: take `first` of the list you recurse on and `cons` it onto the recursive result. If we recursed on `lst2`, the *second* list's elements would end up in front. The rule: the list whose structure drives the function is the one whose elements appear *first* in the output. `lst2` is consumed whole, as a unit, by the base case.

### 11. `my-reverse`

`cons` only adds to the front, so to move `(first lst)` to the *end* we append a one-element list: `(append (my-reverse (rest lst)) (list (first lst)))`. The trace shows the tower of appends building the answer right-to-left — same shape as `count-up` from file 03.

```racket
;; my-reverse : List-of-numbers -> List-of-numbers
;; produces lst with its elements in the opposite order
(check-expect (my-reverse empty) empty)
(check-expect (my-reverse '(1 2 3 4)) '(4 3 2 1))
(define (my-reverse lst)
  (cond
    [(empty? lst) empty]
    [else (append (my-reverse (rest lst)) (list (first lst)))]))
```

**Trace of `(my-reverse '(1 2 3))` — by hand:**

```text
(my-reverse '(1 2 3))
= (append (my-reverse '(2 3)) '(1))
= (append (append (my-reverse '(3)) '(2)) '(1))
= (append (append (append (my-reverse '()) '(3)) '(2)) '(1))
= (append (append (append empty '(3)) '(2)) '(1))
= (append (append '(3) '(2)) '(1))
= (append '(3 2) '(1))
= '(3 2 1)
```

**Cost note:** every recursive case calls `append`, and `append` copies its first argument — so `my-reverse` is quadratic. The built-in `reverse` is linear, using an accumulator internally (a unit-07 technique). Correctness first; optimize when you've measured.

### 12. `zip-sum` (two-list template)

A new template shape: recurse on *both* lists. Because the precondition says equal lengths, checking `(empty? lst1)` is enough — both lists run out together. The recursive case combines the two firsts and recurses on both rests.

```racket
;; zip-sum : List-of-numbers List-of-numbers -> List-of-numbers
;; produces the pairwise sums (requires: both lists have equal length)
(check-expect (zip-sum empty empty) empty)
(check-expect (zip-sum '(1 2 3) '(10 20 30)) '(11 22 33))
(define (zip-sum lst1 lst2)
  (cond
    [(empty? lst1) empty]
    [else (cons (+ (first lst1) (first lst2))
                (zip-sum (rest lst1) (rest lst2)))]))
```

**Trace of `(zip-sum '(1 2 3) '(10 20 30))` — by hand:**

```text
(zip-sum '(1 2 3) '(10 20 30))
= (cons (+ 1 10) (zip-sum '(2 3) '(20 30)))
= (cons 11 (cons (+ 2 20) (zip-sum '(3) '(30))))
= (cons 11 (cons 22 (cons (+ 3 30) (zip-sum '() '()))))
= (cons 11 (cons 22 (cons 33 empty)))
= '(11 22 33)
```

Both lists shrink together, so termination is guaranteed by either one (they're synchronized by the precondition). If the lists had unequal lengths, this function would silently stop at the shorter one — another reason the precondition matters.

### 13. `running-sum` (challenge)

The problem needs "total so far" — information that isn't in the list — so we thread it through a helper's second argument. The helper is still structural on its first argument: `empty` → `empty` (output is a list), else cons `(+ total (first lst))` onto the recursion with the total updated. The wrapper starts the total at `0`.

```racket
;; running-sum : List-of-numbers -> List-of-numbers
;; produces the running totals: (list 1 2 3 4) -> (list 1 3 6 10)
;; the helper threads the running total down the recursion
;; running-sum-acc : List-of-numbers Number -> List-of-numbers
(check-expect (running-sum empty) empty)
(check-expect (running-sum '(1 2 3 4)) '(1 3 6 10))
(define (running-sum-acc lst total)
  (cond
    [(empty? lst) empty]
    [else (cons (+ total (first lst))
                (running-sum-acc (rest lst) (+ total (first lst))))]))
(define (running-sum lst)
  (running-sum-acc lst 0))
```

**Trace of `(running-sum '(1 2 3))` — by hand:**

```text
(running-sum '(1 2 3))
= (running-sum-acc '(1 2 3) 0)
= (cons (+ 0 1) (running-sum-acc '(2 3) (+ 0 1)))
= (cons 1 (running-sum-acc '(2 3) 1))
= (cons 1 (cons (+ 1 2) (running-sum-acc '(3) (+ 1 2))))
= (cons 1 (cons 3 (running-sum-acc '(3) 3)))
= (cons 1 (cons 3 (cons (+ 3 3) (running-sum-acc '() (+ 3 3)))))
= (cons 1 (cons 3 (cons 6 (running-sum-acc '() 6))))
= (cons 1 (cons 3 (cons 6 empty)))
= '(1 3 6)
```

Watch the two roles `total` plays: it's read to produce the current output element, and it's *updated* (`(+ total (first lst))`) for the next call. This "read-then-update" is the accumulator pattern; you'll see it formalized in the generative-recursion unit. Notice also this version is linear — each element costs one `cons`, unlike `my-reverse`'s appends.

### 14. `longest-string` (challenge)

`my-max` re-typed for strings: base case is the one-element list (return that string); the recursive case compares `string-length`s. Both cond branches return *strings* — the output type, consistently. The recursive call `(longest-string (rest lst))` appears twice (once to compare, once to return) — a small inefficiency that's fine at this scale, and a nice thing to notice.

```racket
;; longest-string : List-of-strings -> String
;; produces the longest string in lst (requires: lst is nonempty;
;; ties are broken in favor of the earlier string)
(check-expect (longest-string '("cat" "hippopotamus" "dog")) "hippopotamus")
(check-expect (longest-string '("a")) "a")
(define (longest-string lst)
  (cond
    [(empty? (rest lst)) (first lst)]
    [else (cond
            [(> (string-length (first lst))
                (string-length (longest-string (rest lst))))
             (first lst)]
            [else (longest-string (rest lst))])]))
```

**Trace of `(longest-string '("cat" "hippopotamus" "dog"))` (first steps):**

```text
(longest-string '("cat" "hippopotamus" "dog"))
= (cond [(> (string-length "cat")
            (string-length (longest-string '("hippopotamus" "dog")))) "cat"]
        [else (longest-string '("hippopotamus" "dog"))])
; (longest-string '("hippopotamus" "dog")) = "hippopotamus"   (length 12)
; (> 3 12) is #false, so the else branch wins:
= (longest-string '("hippopotamus" "dog"))
= (cond [(> 12 (string-length (longest-string '("dog")))) "hippopotamus"]
        [else (longest-string '("dog"))])
= "hippopotamus"     ; 12 > 3, and the base case of the inner call is "dog"
```

**Tie-breaking:** `>` (strict) keeps the earlier string on ties — `"cat"` and `"dog"` are both length 3, but the first one encountered wins because the comparison is not `>=`. If you wanted the later tie to win, `>=` would do it; either is a legitimate, documentable contract.

---

## Verification recap

Run `racket solutions.rkt` and confirm the printed values:

```text
(list 1 4 9 16 25)          ; 1. three ways
(list 1 4 9 16 25)
(list 1 4 9 16 25)
28                          ; 2a. last-element
28                          ; 2b. bare expression
0                           ; 3. my-length
4
1                           ; 4. product
24
#true                       ; 5. all-positive?
#false
0                           ; 6. count-evens
3
3
9                           ; 7. my-max
7
#true                       ; 8. contains?
#false
'()                         ; 9. all-caps
(list "HI" "THERE")
'()                         ; 10. my-append
(list 1 2 3 4)
'()                         ; 11. my-reverse
(list 4 3 2 1)
'()                         ; 12. zip-sum
(list 11 22 33)
'()                         ; 13. running-sum
(list 1 3 6 10)
"hippopotamus"              ; 14. longest-string
"a"
```
