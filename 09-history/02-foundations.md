# 02 - Foundations: Hilbert, Gödel, Church, and Turing

**Reading time:** ~35 min. **Companion demo:** `solutions.rkt` Part 1 (Church numerals) and Part 2 (busy beaver). The code blocks below are copied verbatim from that verified file.

## Learning goals

By the end of this file you should be able to:

1. State Hilbert's program and the Entscheidungsproblem in one sentence each.
2. Explain Gödel's incompleteness result well enough to describe its shape (numbering + self-reference).
3. Explain what a Church numeral is and why the lambda calculus "has nothing but functions".
4. Describe a Turing machine in four sentences and connect it to a `cond`.
5. State the halting problem and sketch why it is undecidable.
6. Say what the Church-Turing thesis claims and why it's a *thesis*, not a theorem.

---

## 1. The question that started it all

By 1900, mathematics was on a winning streak. Calculus was 200 years old, and physics was being *invented* by writing equations. The German mathematician **David Hilbert** wanted to finish the job: put the whole of mathematics on a **solid, mechanical foundation**. His vision (the "Hilbert program", outlined around 1900-1920) had three demands:

1. **Complete**: every true statement should be provable.
2. **Consistent**: no statement and its negation should both be provable.
3. **Decidable**: there should be a *mechanical procedure* that, given any statement, answers "true" or "false" in finite time.

The third demand has a famous name: the **Entscheidungsproblem** (German for "decision problem"). Hilbert believed all three were achievable. To decide whether he was right, mathematicians first had to say what a "mechanical procedure" even *is*. In 1936, three people did, from three directions, almost simultaneously.

---

## 2. Gödel's incompleteness (1931): the first crack

Kurt Gödel, 25 years old and virtually unknown, published his incompleteness theorems in 1931. He showed that **Hilbert's demands 1 and 2 cannot both hold for any system strong enough to do arithmetic.** The proof is one of the most beautiful arguments in intellectual history, and its engine is *self-reference*.

### 2.1 Gödel numbering: turning statements into numbers

The trick: assign every symbol of mathematics a number, so every statement becomes a number, and every *sequence* of statements (a proof) becomes a (bigger) number. This is just the stored-program idea from file 01, applied to math itself: **a statement is data.**

    statement:   ∀x (x + 0 = x)
    becomes:     a number so large it needs its own zip code

Now a statement can talk about numbers, and therefore about *statements*, because statements *are* numbers. That's the loophole.

### 2.2 The liar paradox, formalized

Consider the sentence: **"This statement cannot be proven."** Call it G.

- If G is provable, then what it says is true, so it cannot be proven. Contradiction.
- If G is *not* provable, then what it says is true, so there is a true statement that mathematics cannot prove.

Either way, mathematics is incomplete (there's a true statement you can't prove) or inconsistent (you proved a falsehood). Since inconsistency is unacceptable, the conclusion is: **any consistent system that can do arithmetic contains statements that are true but unprovable.** That's Gödel's first incompleteness theorem. (The second one: such a system can't even prove its own consistency. No "final fix" is possible.)

The move from "This statement is a lie" to "This statement cannot be proven" is subtle and important: *provability* is a mechanical, checkable property, whereas "truth" had to be smuggled in carefully. Gödel built G by arithmetic alone. The self-reference is real, not a trick of language.

    The shape of Gödel's argument:

        statements ──numbered──► numbers
        numbers ──talk about──► statements
        ∴ a statement can assert something about itself
        G := "G has no proof"
        ⇒ either math is incomplete, or math is inconsistent

### 2.3 What this does NOT mean

- ❌ "Math is broken." Arithmetic still works; your `(+ 2 2)` still returns `4`.
- ❌ "Some truths are unknowable, so proof is pointless." Gödel's unprovable statements are *constructed*, engineered corner cases, not everyday theorems.
- ✅ "There is a hard limit on what any fixed rule system can prove." And that limit is about *fixed systems*: we humans routinely step outside any one system by inventing a bigger one. The result is about the *system*, not about truth.

**Worked example 1: Gödel's numbering is your `define`.**

Problem: connect Gödel numbering to something you've done this semester.

- When Racket reads `(f 5)`, the text is converted to a data structure (a parse tree); that structure is then *evaluated*. The same bytes can be data or code depending on what the reader does with them.
- Gödel's numbering is the same dual-use idea: a statement is a number, and a number can be a statement. Code-as-data, statement-as-number: identical philosophy, 1931 vs. your `solutions.rkt`.
- Takeaway: you've been doing Gödel's trick all semester without the name. The reason it felt natural is that the stored-program idea made code-as-data *normal*.

---

## 3. Church's lambda calculus (1936): computation as pure function application

Alonzo Church, at Princeton, attacked the Entscheidungsproblem from the *functions* direction. He invented a tiny formal system with **exactly three rules** and showed it can express *all* of computation. It's called the **lambda calculus**, and the name is the reason your course's anonymous functions are called `lambda`.

The whole system:

1. A **variable**: `x`
2. **Create** a function: `(lambda (x) body)`, "the function that takes x and returns body"
3. **Apply** a function: `(f arg)`, "feed arg to f"

That's it. No numbers, no booleans, no lists, no structs, no `cond`. Everything else (numbers, arithmetic, booleans, conditionals, lists, recursion, *everything*) must be *built* out of functions.

### 3.1 Church numerals: numbers as functions

Here is the encoding, in the exact ISL+ you already know (this is a verbatim copy from `solutions.rkt`):

```racket
(define church-zero (lambda (f) (lambda (x) x)))
(define church-one  (lambda (f) (lambda (x) (f x))))
(define church-two  (lambda (f) (lambda (x) (f (f x)))))

;; The only way to "see" a Church numeral from Racket is to
;; feed it a function and a starting value. (add1, 0) works:
((church-zero add1) 0)   ; expect 0
((church-one add1) 0)    ; expect 1
((church-two add1) 0)    ; expect 2
```

Read `church-two` out loud: "a function that takes a function `f`, and returns a function that takes `x` and applies `f` to `x` twice." The numeral **two** *is* the act of applying something twice. Numbers are not things; they are *procedures*.

Arithmetic is then just function composition:

```racket
(define (church-succ n)
  (lambda (f) (lambda (x) (f ((n f) x)))))
```

```racket
(define (church-add m n)
  (lambda (f) (lambda (x) ((m f) ((n f) x)))))
```

```racket
(define (church-mult m n)
  (lambda (f) (m (n f))))
```

```racket
(church-to-nat (church-add church-two church-three))  ; expect 5
```

```racket
(church-to-nat (church-mult church-two church-three))  ; expect 6
```

And the punchline: exponentiation is *just application*.

```racket
(define (church-pow m n)
  (n m))

(church-to-nat (church-pow church-two church-three))  ; expect 8
```

`(n m)`, applying `m` to itself `n` times, *is* $m^n$. Raising to a power needed zero new machinery, because numbers are functions and functions compose. Run `solutions.rkt` and watch `8` print.

**Worked example 2: why does the lambda calculus matter for the `map` you wrote?**

Problem: find the lineage from `church-two` to `(map sqr (list 1 2 3))`.

- `map` takes a *function* as an argument. In Church's system, functions are the *only* things that exist, so "passing a function" isn't a feature, it's the entire universe.
- `church-two` is a higher-order function in the same sense `map` is: it consumes a function (`f`) and returns a function (`(lambda (x) …)`).
- When you write `(map (lambda (x) (* x x)) lst)`, you are doing lambda-calculus application with extra steps: the anonymous function is a lambda term, and `map` is a higher-order function that Church would recognize instantly.
- Takeaway: `lambda` in ISL+ isn't a Racketism; it's a direct import of Church's notation, and the *model of computation* you've been practicing all semester is exactly his.

### 3.2 Church's theorem

Church used the lambda calculus to prove (1936) that the Entscheidungsproblem is **undecidable**: no mechanical procedure can decide, in general, whether a lambda term computes something meaningful. This was the first proof that Hilbert's dream of a decision procedure was impossible. Turing's proof (below) came months later by a completely different route, with the same conclusion.

---

## 4. Turing's machines (1936): computation as a tape-walking `cond`

Alan Turing, 24, at Cambridge, attacked the same problem from the *machines* direction. He defined the simplest possible computer, now called a **Turing machine**, and showed it could compute anything any computer could compute. His model, stripped to the bones:

- A **tape** divided into cells, each holding one symbol (or blank). Conceptually infinite in both directions.
- A **read/write head** parked over exactly one cell.
- A **state** (from a finite set).
- A **transition table**: for each (state, symbol), it says "write this symbol, move L or R, enter this state."

That's the entire machine. No RAM, no clock speed, no OS. And yet it can run *any* computation any machine can run. That was Turing's bold claim.

    Tape:  … | 0 | 1 | 1 | 0 | 1 | 0 | …
                  ▲
                  head (reads 1)
    State:  A          Transition table:
                          (A, 0) → write 1, move R, go to B
                          (A, 1) → write 1, move L, go to B
                          (B, 0) → write 1, move L, go to A
                          (B, 1) → write 1, move R, HALT

Read that transition table again. It is a **`cond`**. Every clause is `[condition (make-move …)]`. A Turing machine is, quite literally, a `cond` plus a recursive stepper plus a data structure for the tape. Which is why `solutions.rkt` Part 2 can implement one in ~60 lines of ISL+.

### 4.1 The busy beaver, live

Here is the transition table from `solutions.rkt`, the champion **2-state busy beaver** (found by Shen Lin in 1963 for Tibor Radó's 1962 busy-beaver game), which does the *most work possible* for a 2-state, 2-symbol machine before halting: it writes four 1s and stops:

```racket
(define (transition state cell)
  (cond
    [(and (symbol=? state 'A) (= cell 0)) (make-move 1 'B 'R)]
    [(and (symbol=? state 'A) (= cell 1)) (make-move 1 'B 'L)]
    [(and (symbol=? state 'B) (= cell 0)) (make-move 1 'A 'L)]
    [else                                 (make-move 1 'HALT 'R)]))
```

And the stepper that runs it, a structural recursion that stops at the base case `'HALT`:

```racket
(define (machine-trace trans state tape)
  (cond
    [(symbol=? state 'HALT) empty]
    [else (local [(define mv (trans state (read-cell tape)))]
            (cons (list state (snapshot tape))
                  (machine-trace trans
                                 (move-state mv)
                                 (move-head (write-cell tape (move-write mv))
                                       (move-dir mv)))))]))
```

Run it: six steps, four ones, then `'HALT`. The whole run prints as:

    (list (list 'A '()) (list 'B (list 1)) (list 'A (list 1 1))
          (list 'B (list 0 1 1)) (list 'A (list 0 1 1 1)) (list 'B (list 1 1 1 1)))

That is a Turing machine doing real work in your course's language, using your course's tools (`cond`, `define-struct`, `local`, recursion). The history of theoretical computer science is *executable on your machine*, because the model never changed.

**Worked example 3: how is a `cond` like a Turing machine state?**

Problem: make the correspondence explicit.

- A Turing machine step: look at (state, symbol) → look up the row → write, move, change state.
- A `cond` evaluation: look at the conditions → pick the first true clause → evaluate its result.
- A CS135 function whose body is a `cond` over some input is a *mini transition table*: the input plays the role of the symbol, and each clause plays the role of a table row. The function's result is the "state change".
- If you have several functions calling each other (`mutual recursion`, from your tree unit), the function *names* are the states and the calls are the transitions. A mutual-recursion program *is* a state machine wearing a disguise.
- Takeaway: you have been designing Turing machines since week one; the history just gives you the vocabulary.

### 4.2 The universal Turing machine

Turing then built a **universal Turing machine (UTM)**: a single Turing machine that, given a *description* of any other Turing machine written on its tape, simulates it. One machine, any program. The UTM is the theoretical ancestor of your laptop, and its trick is the one you already know: **the program is data on the tape.** The UTM reads the description like a program, and runs it like an interpreter. Every interpreter you'll ever write is a UTM with a smaller ego.

### 4.3 The halting problem

Here is the famous question: is there a *general* procedure that, given any program and any input, decides whether that program will eventually halt (as opposed to running forever)?

Turing proved: **no.** Suppose `H` exists, a function that takes a program and an input and answers `'halts` or `'loops`. Now build a program `D` that does this:

    D(program p):
        if H(p, p) says "halts"   →  loop forever
        if H(p, p) says "loops"   →  halt immediately

Now feed `D` to itself: does `D(D)` halt?

- If `H` says `D(D)` halts, then `D(D)` loops forever. Contradiction.
- If `H` says `D(D)` loops, then `D(D)` halts. Contradiction.

`H` cannot exist. (This is the same self-reference shape as Gödel's G; the 1930s ran on this move.) This is the **halting problem**, and it's the most famous undecidable problem in computer science.

**Worked example 4: the halting problem vs. your termination arguments.**

Problem: reconcile "halting is undecidable" with the fact that CS135 keeps asking you to prove functions terminate.

- The halting problem says there is no *single general* procedure that decides halting for *all* programs.
- CS135 asks you to prove halting for *one specific* function, using its structure: a structural recursion over a list terminates because `(rest lst)` is strictly smaller; a generative recursion terminates because some measure (`(sub1 n)`, a shrinking range) strictly decreases and can't go below its base case.
- These are perfectly compatible. "No general decision procedure" ≠ "we can never know". For any particular function *you* wrote, a hand-written termination argument is usually easy, because you designed it to terminate.
- The halting problem only bites the *universal* dream: a single tool that decides for everything. No such tool exists; that's why your termination proofs are hand-crafted per function.

**Worked example 5: is a busy beaver a halting-problem exhibit?**

Problem: connect Rado's busy beavers to undecidability.

- BB(2) = 6 steps, 4 ones. The values BB(3) = 21 steps, BB(4) = 107 steps, BB(5) = 47,176,870 steps (proven in 2024) are known.
- But the *function* BB(n), "the maximum steps any n-state machine runs before halting", grows faster than any computable function. You can't even *write* a program that computes BB(n), because computing it would require solving the halting problem for all n-state machines.
- So the tiny 6-step machine in `solutions.rkt` is the *easy* member of a family that mathematically outruns every program that will ever be written. A 2-state toy contains the seed of a function that defeats the universe.

### 4.4 The Church-Turing thesis

Church's lambda calculus and Turing's machines look nothing alike: one is pure function application, the other is a tape-walking box. Yet Church and Turing (independently, 1936) proved that *they compute exactly the same functions*. Everyone who has proposed a serious model of computation since (Post's tag systems, cellular automata, register machines, quantum computers' classical parts) has landed on the same class. This is the **Church-Turing thesis**:

> Every effectively computable function is computable by a Turing machine (equivalently, by the lambda calculus).

Note the word *thesis*. It is not a theorem you can prove, because "effectively computable" is an informal notion; you can't prove a claim about an undefined term. It is a *conjecture about the world*, confirmed by 90 years of failed counterexamples. Every programming language you will ever learn, including Racket, computes exactly the Turing-computable functions, no more, no less. The first language you learned was, in this precise sense, *as powerful as it is possible to be*.

---

## 5. The Entscheidungsproblem, answered

Hilbert asked: is there a mechanical procedure to decide whether any given mathematical statement is true? In 1936 the answer came back, twice, in the same year:

- **Church:** the lambda calculus can express all computation, and the decision problem for it is undecidable → no such procedure exists.
- **Turing:** the halting problem is undecidable, and any decision procedure for mathematics would have to solve it → no such procedure exists.

Hilbert's program was over, but out of its ashes came the entire field of computer science. The question "what is a mechanical procedure?" had forced the invention of the *concept of computation itself*, and with it, the machines you're programming.

---

## 6. Timeline

| Year | Person | Result |
|---|---|---|
| 1928 | Hilbert & Ackermann | Pose the Entscheidungsproblem explicitly (*Grundzüge der theoretischen Logik*; 1928 Bologna address) |
| 1931 | Gödel | Incompleteness: true-but-unprovable statements exist |
| 1936 | Church | Lambda calculus; undecidability of the decision problem |
| 1936 | Turing | Turing machines; Universal Turing machine; halting problem undecidable |
| 1936 | Church & Turing | Equivalence of the two models (→ Church-Turing thesis) |
| 1962 | Radó | Busy beaver function: growth faster than any computable function |

---

## 7. Gotchas

1. **"Gödel proved math can't be consistent."** No: he proved a consistent system *doing arithmetic* must be incomplete. Consistency is the assumption, not the casualty.
2. **"The halting problem means we can't prove programs terminate."** No: it means no *automatic general* method exists. Per-program termination proofs (your design-recipe "termination" step) are alive and well.
3. **"A Turing machine is a computer."** It's an *abstract* model; there is no physical Turing machine with an infinite tape. Real computers are *approximations* (finite memory) that behave like Turing machines up to memory limits. Racket's evaluator is a better metaphor for a UTM than your laptop is.
4. **"The lambda calculus is just an obscure notation."** It's the core of a family of real languages (Lisp, Scheme, Racket, ML, Haskell) and of modern programming concepts from closures to monads. You've been writing it for months.
5. **"Church-Turing thesis: proven fact."** It's a *thesis*, an informal claim about what "computable" means, supported by overwhelming evidence, not provable in principle.
6. **"`(n m)` for exponentiation is a coincidence."** It's not a coincidence; it's the entire point. In a universe where functions are the only citizens, application *is* the fundamental operation, and every other operation is derived. That's why your course treats "functions as values" as a big deal: it's not a convenience, it's the discovery of what computation is.

---

## 8. Why this matters

Three results in this file define the *boundaries* of everything you'll do as a programmer:

- **Gödel:** fixed rule systems have limits → every language, every API, every library has an edge; engineering is about knowing where your system's edge is and designing around it.
- **Halting problem:** general automated reasoning about programs is impossible → verification is *per-program*, hand-crafted, and that's a feature: it's why the design recipe's "test" and "termination" steps exist and why they're worth doing carefully.
- **Church-Turing thesis:** all programming languages are equally powerful → choosing a language is not choosing power, it's choosing *expressiveness*, which is why CS135 teaches a language that makes the important ideas cheap to express (recursion, higher-order functions, immutable data) and the dangerous ones expensive (`set!` doesn't even exist yet).

The story arc of the 1930s, the discovery of the limits of computation, is the reason there *is* a discipline of programming at all. If everything were decidable, you wouldn't need engineers; a machine could check your work. Since it isn't, you get to be the engineer.

---

## 9. Fun hook

Gödel, Church, and Turing were all in the same intellectual orbit: Church supervised Turing's PhD at Princeton (1936-1938), while Gödel had lectured in Princeton in 1934 and 1935 before settling there permanently in 1940. None of them set out to invent computing. Gödel wanted to *limit* math. Church wanted to formalize it. Turing wanted to answer Hilbert. What they actually did was accidentally define the thing you're studying: **computation itself**. It's as if three astronomers trying to find the edge of the universe discovered that the universe *is* the telescope. The Entscheidungsproblem, Hilbert's question about whether math could be automated, was answered "no" in a way that made the automation real. The best jokes write themselves.
