# Unit 09 - Answers: History of Computer Science

Full model answers. Attempt every problem before reading this file. Code shown here is copied verbatim from the verified `solutions.rkt` (run `racket solutions.rkt` to see it execute). Substitution traces are shown as plain text.

---

## I1. The three separations

1. **Program separated from machine**: achieved by Babbage's Analytical Engine (1837), which took its program from Jacquard punch cards rather than from its own gears. In CS135: the `.rkt` file is the program; Racket (the machine/evaluator) is separate. You can run the same file on any computer, and you can change the program without changing the machine.
2. **Program separated from data**, achieved by Hollerith's punch-card tabulation (1890) and, definitively, by the stored-program concept (von Neumann, 1945): program and data live in the same memory but are distinct entities. In CS135: your function definitions (`define`) and your data (`make-book …`, lists) are different kinds of bindings that meet at a signature; the data definition (`define-struct`) is the interface contract between them.
3. **State separated from procedure**, achieved by ENIAC's reprogrammability being moved out of the wiring (the stored program again) and, more subtly, by the Difference Engine's design keeping "current value + current differences" as *state* while the method of finite differences is the *procedure*. In CS135: a function takes state as arguments and returns new state, `(update-pos p dx)` instead of "the machine is now at position p". Pure functions, no hidden globals.

---

## I2. Difference Engine vs. Analytical Engine

The Difference Engine is a *specialist*: it is built to produce polynomial tables via the method of finite differences; the *table* is its whole reason for existing, and it cannot be told to do anything else. The Analytical Engine is *general*: its operations, their order, and their data sources come from punch cards, so the same physical machine can compute Bernoulli numbers, solve equations, or process census data depending on which *procedure* (card deck) you feed it. In short: the Difference Engine embodies a table; the Analytical Engine embodies a procedure, and a table is just one procedure among many. That's the difference between a calculator and a programmable computer.

---

## I3. Ada's quote

Lovelace means: the machine contributes no *ideas*; it executes, with perfect obedience, whatever procedure a human has already designed. The intelligence is in the program, not the machine. The CS135 echo: when you write `(f 5)` and Racket evaluates it, Racket isn't "understanding" your problem; it's mechanically applying substitution. If you make a design error (e.g., you write `(first lst)` on `lst` that might be `empty`), the machine will faithfully execute your wrong instruction and crash with `first: expects a non-empty list`; it never silently fixes your intent. Every error message you've debugged is Ada's sentence in action: the machine does what you ordered, not what you meant. That's why the design recipe's "examples" step exists; it's how you check the *procedure* before the machine does.

---

## I4. Rewiring vs. stored program

ENIAC's program was its physical wiring: to solve a new problem you spent hours moving cables and setting switches on a 30-ton machine. The program and the machine were the same object, so the program could not be saved, copied, edited, or reasoned about separately from the hardware. The stored-program concept (von Neumann, 1945) said: put the program in memory, as numbers, just like the data. Now "program is data": to change the program you change numbers in memory: you can save it, send it, run it again, even write a program that writes programs. Every `.rkt` file you've ever saved is that idea: the file is data (text on disk), and Racket merely decides to *execute* it. ENIAC couldn't save its program; you can save yours as a file and run it next year.

---

## I5. Gödel's move

Gödel numbering assigns a unique number to every symbol, every statement, and every proof, so statements about *numbers* can secretly be statements about *statements*. That makes self-reference possible: a statement can assert something about the statement that has its own Gödel number. "This statement is false" (the liar paradox) is dangerous because truth is a slippery semantic notion; a sentence can't cleanly talk about its own falsity without paradox. But "This statement is unprovable" is safe because **provability is a mechanical, checkable property**: whether a proof exists is a finitary question you can encode arithmetically. Gödel builds G = "G has no proof" purely with arithmetic, and the argument goes through rigorously: if G were provable, it would be false (it says it's unprovable), so the system would be inconsistent; therefore G is unprovable, hence true, and the system is incomplete. Self-reference about *provability* is constructible; self-reference about *truth* was only a paradox.

---

## I6. The halting problem, calmly

The classmate confuses "no *general* decision procedure" with "no knowledge *ever*." The halting problem says: no single program can decide, for *every* program and *every* input, whether it halts. But CS135's termination arguments are per-program proofs: structural recursion over a list terminates because `(rest lst)` is strictly smaller and the list is finite; generative recursion terminates because a measure like `(sub1 n)` strictly decreases and is bounded below by the base case. These proofs are hand-written for one specific function, using that function's structure; the general algorithm's non-existence doesn't touch them at all. In fact, the design recipe *requires* the termination step precisely because no tool will ever do it for you. The halting problem isn't "we can never know"; it's "you have to think, and thinking about your own program is exactly what the recipe makes you do."

---

## H7. The Entscheidungsproblem in one paragraph

Hilbert and Ackermann formulated the Entscheidungsproblem explicitly in 1928 (*Grundzüge der theoretischen Logik* and Hilbert's Bologna address), asking whether there exists a mechanical procedure that, given any first-order mathematical statement, decides in finite time whether the statement is universally valid. In 1936 it was answered **no**, twice, independently: Church proved undecidability using the lambda calculus, and Turing proved it using his machines (the halting problem), and the two proofs were shown equivalent, which became the Church-Turing thesis. The answer killed Hilbert's program, but the *attempt* created computer science: to even phrase the question rigorously, Church and Turing had to define "mechanical procedure" precisely, and those definitions, the lambda calculus and the Turing machine, are the first universal models of computation. The discipline exists because Hilbert asked a question whose answer was "no" in a way that forced us to invent the subject matter.

---

## H8. `cond` as a Turing machine state

A Turing machine step is a lookup: given (state, symbol), the transition table returns (write, move, next state). A `cond` expression is the same shape: given the current values, the clause list returns a result. The correspondence: **the states are the function names**, **the symbol read is the input**, **the clauses are the transition rows**, and **halting is the base case**.

Concrete example, a tiny two-function "machine" (verbatim from `solutions.rkt` Part 4):

```racket
(define (state-a tape)
  (cond
    [(empty? tape) 'halt]
    [else (state-b (rest tape))]))
(define (state-b tape)
  (cond
    [(empty? tape) 'halt]
    [else (state-a (rest tape))]))
(state-a (list 1 2 3))   ; expect 'halt
(state-b (list 1 2 3))   ; expect 'halt
```

Calling `(state-a (list 1 2 3))` runs A → B → A → B, consuming one element per step, exactly like a machine moving its head one cell per step until the tape (list) is empty; the verified output prints `'halt` for both calls. Each function is a state; each call is a transition; the empty-list test is the halt condition. This is the mutual recursion you met in the trees unit, wearing a Turing machine's hat.

---

## H9. Why does the lambda calculus matter for `map`?

The lambda calculus contains *only* functions: creating them (`lambda`) and applying them. There are no lists, no loops, no built-in operations, yet everything, including list processing, is expressible. `map` is a direct descendant because it treats **functions as values**: it consumes a function and applies it to every element. In the lambda calculus that's not a special feature; function application is the *only* operation there is, so "apply this function to those things" is the native idiom of the entire system. Church's encoding of data (like the Church numerals in `solutions.rkt`) goes further: data structures themselves can be *built out of functions*; a list, like a numeral, is essentially "a function waiting to be applied along its structure," which is precisely what `foldr` exploits. So when you write `(map (lambda (x) (* x x)) lst)`, you're not using "a library function"; you're using the calculus's own fundamental operation, applying a function, promoted to a name. The history is the reason `map` exists as a concept at all.

---

## H10. Church numeral arithmetic

The model solution is `solutions.rkt` Part 3, verified via `racket`:

```racket
(define church-five
  (church-succ (church-succ (church-succ (church-succ (church-succ church-zero))))))

(church-to-nat church-five)                        ; expect 5
(church-to-nat (church-add church-five church-five))   ; expect 10
(church-to-nat (church-mult church-five church-five))  ; expect 25
(church-to-nat (church-pow church-five church-two))    ; expect 25
```

CLI output (verified): `5`, `10`, `25`, `25`. EXIT:0.

**Why `(church-pow church-five church-two)` is 25:** `church-pow m n` is `(n m)`, applying `m` to itself `n` times. `church-two` applied to `church-five` means "compose five with five": for any `f`, `((church-two church-five) f)` = `(church-five (church-five f))` = apply `f` 5 times, then 5 more times? Trace it:

    (church-to-nat (church-pow church-five church-two))
    = (((church-pow church-five church-two) add1) 0)
    = (((church-two church-five) add1) 0)            ; pow m n = (n m)
    = ((((lambda (f) (lambda (x) (f (f x)))) church-five) add1) 0)
    = (((lambda (x) (church-five (church-five x))) add1) 0)
    = ((church-five (church-five add1)) 0)

`(church-five add1)` = "add 1 five times" = `add5`; `(church-five add5)` = "add 5 five times" = `add25`. So the whole expression is `(add25 0)` = **25**. The picture: `church-five` is "add five"; `church-two` applied to it means "do that twice", and composing "add five" with itself twice gives "add twenty-five". That's $5^2$ wearing a function costume.

**Stretch: $0^0$ under Church's encoding.**

```racket
(church-to-nat (church-pow church-zero church-zero))  ; expect 1
(church-to-nat (church-pow church-zero church-two))   ; expect 0
(church-to-nat (church-pow church-two church-zero))   ; expect 1
```

CLI output (verified): `1`, `0`, `1`. The answer: **1**. `(church-pow church-zero church-zero)` = `(church-zero church-zero)`; but `church-zero` is `(lambda (f) (lambda (x) x))`; its body ignores `f` entirely, so applying it to anything yields the **identity function** `(lambda (x) x)`. Feeding the identity `add1` and `0` gives `(add1 0)` = 1. So Church's encoding assigns $0^0 = 1$, matching the combinatorial convention (and the behavior of `expt` in Racket: `(expt 0 0)` is 1). Meanwhile $0^n = 0$ for $n > 0$ (applying "ignore everything" twice is still "ignore everything", yielding 0 when counted) and $m^0 = 1$ for $m > 0$ (zero applications of `m` = identity = 1). The encoding reproduces the standard conventions for free, evidence that "numbers as functions" is not a hack but a faithful model.

---

## H11. Your own tiny machine

The model solution (verbatim from `solutions.rkt`, verified):

```racket
(define (my-transition state cell)
  (cond
    [(and (symbol=? state 'P) (= cell 0)) (make-move 1 'Q 'R)]
    [(and (symbol=? state 'Q) (= cell 0)) (make-move 1 'R 'R)]
    [(and (symbol=? state 'R) (= cell 0)) (make-move 1 'P 'L)]
    [(and (symbol=? state 'P) (= cell 1)) (make-move 1 'HALT 'R)]
    [else                                 (make-move cell 'HALT 'R)]))
```

CLI output (verified): length `4`, ones `3`, trace:

    (list (list 'P '()) (list 'Q (list 1)) (list 'R (list 1 1)) (list 'P (list 1 1 1)))

**How it counts to three:** the state *is* the counter. `P` means "no 1s written yet (or: writing done, check for halt)", `Q` means "one written", `R` means "two written". Each time the machine reads a blank (0) it writes a 1, moves right, and advances the state: P → Q → R. When `R` writes the third 1, the machine turns around (moves L), back into state `P`, and now it reads a 1, which is the halt-check: `P` on 1 halts. Four trace entries because `machine-trace` records each configuration *before* its step: entries 1-3 are the three write steps (with 0, 1, 2 ones visible), and entry 4 is the halt-check (all three ones visible, nothing more written).

**Termination argument:** the machine's states advance in a fixed chain P → Q → R → P(halt check) with no way back: each blank it reads gets a 1 and moves the state forward, and it never revisits a cell (it moves right three times, then left once onto a cell it already wrote). The only loop that could exist, re-entering `P` on a blank, is guarded by the fact that after `R` writes the third 1 and moves left, it lands on a written 1, so `P` takes the halt branch. Every path reaches `'HALT` in at most 4 steps; no infinite descent is possible.

**What goes wrong with the naive design (a teaching note):** the tempting solution is three write-states that each write a 1 and move right, with the third entering `'HALT` directly, no halt-check. Try it: the trace then has length 3, and `(count-ones …)` of the *last snapshot* returns **2**, not 3. That is not a bug in your transition table; it's the snapshot semantics. `machine-trace` records the tape *before* each step, so the third 1 (written by the final step) never appears in any recorded snapshot. The halt-check design is not a flourish; it's the only way the trace itself proves the machine wrote three ones. Noticing this kind of off-by-one between "what the machine did" and "what the trace shows" is exactly the debugging skill the ENIAC women had to invent by hand.

---

## H12. The one-paragraph takeaway

Model answer (a good one, not *the* one):

> **Why CS135 teaches what it teaches.** CS135 teaches substitution because substitution is the actual semantics of the lambda calculus, the 1936 model of computation that all programming languages inherit, and the design recipe's termination step exists because the halting problem proved no general tool will ever check your programs for you. It teaches recursion before loops because recursion is the calculus's native idiom; loops are a machine-model translation of it. It teaches `cond` as the core control structure because a Turing machine is just a transition table, a `cond` over (state, symbol), and mutual recursion is how you write several states at once. And it teaches the stored program by example every time you save a `.rkt` file: your program is data, which is exactly the idea that made the universal Turing machine, and every computer since, possible. Gödel and Church showed what rule systems cannot do; this course is what they can.

(That paragraph uses *substitution, lambda, halting, stored program, recursion, cond, Gödel, Church-Turing thesis*, 8 of the terms, all correctly, in one coherent argument.)
