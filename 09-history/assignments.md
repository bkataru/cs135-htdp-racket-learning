# Unit 09 — Assignments: History of Computer Science

**Instructions:** Attempt everything before looking at `answers.md`. The two code problems (H10, H11) go in `solutions.rkt`-style ISL+ — you may write them in DrRacket with the ISL+ reader and verify with `racket`. Prose answers: 3–6 sentences each, in your own words; a good answer names the *course concept* involved, not just the historical fact.

---

## In-class (discuss with your tutor)

### I1. The three separations (reading check)

File `01-early-computing.md` argues that early computing history is a series of *separations*: program separated from machine, program separated from data, state separated from procedure.

**List all three separations, and for each one: name the historical artifact that achieved it, and name the CS135 construct that embodies it today.** (Example format: "X was separated from Y by [artifact]; in CS135 this is [construct].")

### I2. Difference Engine vs. Analytical Engine (explain in your own words)

In 2–3 sentences, explain why the Analytical Engine is a *programmable* machine and the Difference Engine is not, even though both are mechanical and both compute. Use the words "table" and "procedure".

### I3. Ada's quote (explain in your own words)

Ada Lovelace wrote that the Analytical Engine "has no pretensions whatever to originate anything… it can do whatever we *know how to order it* to perform."

Restate this in your own words, and connect it to a specific CS135 experience — for example, the difference between writing a function and getting an error you didn't design for.

### I4. Rewiring vs. stored program (explain in your own words)

Explain, as if to a friend who has never programmed, why ENIAC's plug-and-cable programming was a dead end, and what the stored-program concept changed. Your answer must use the phrase "program is data".

### I5. Gödel's move (reading check)

In your own words: what does Gödel numbering do, and how does it make self-reference possible? Why is "This statement is unprovable" a different (and safer) sentence than "This statement is false"? (One paragraph.)

### I6. The halting problem, calmly (reading check)

A classmate says: "Since the halting problem is undecidable, termination proofs are pointless — we can never know if a program halts."

Explain why the classmate is wrong, using the design recipe's termination step as your evidence. (3–5 sentences.)

---

## Homework

### H7. The Entscheidungsproblem in one paragraph (explain in your own words)

State Hilbert's Entscheidungsproblem, say who answered it and in what year(s), and say how the *answer* (not just the question) gave birth to computer science. One paragraph, no bullet points.

### H8. `cond` as a Turing machine state (connect history to course)

Write 4–6 sentences connecting the pieces:

- a Turing machine's transition table
- a `cond` expression
- mutual recursion (functions calling each other)

For full credit, give a tiny concrete example (you may sketch it in words or write 3–5 lines of ISL) where one function calls another and the "state" is which function is running.

### H9. Why does the lambda calculus matter for `map`? (connect history to course)

You wrote `my-map` in Unit 08 (and used the builtin `map`). Explain in 4–6 sentences why `map` is not just "a handy library function" but a direct descendant of the lambda calculus. Your answer must use the terms "function as value" and "Church".

### H10. Church numeral arithmetic (code)

In ISL+, define Church numerals and arithmetic as in `solutions.rkt`, then write these and confirm the printed values via `racket`:

1. `church-five` — the Church numeral for 5 (build it from `church-succ`).
2. `(church-to-nat (church-add church-five church-five))` must print `10`.
3. `(church-to-nat (church-mult church-five church-five))` must print `25`.
4. `(church-to-nat (church-pow church-five church-two))` must print `25` (why is it 25?).

Signatures:

```racket
;; church-succ : ChurchNumeral -> ChurchNumeral
;; church-add  : ChurchNumeral ChurchNumeral -> ChurchNumeral
;; church-mult : ChurchNumeral ChurchNumeral -> ChurchNumeral
;; church-pow  : ChurchNumeral ChurchNumeral -> ChurchNumeral
;; church-to-nat : ChurchNumeral -> Natural
```

**Stretch (no code needed, just explain):** why does `(church-pow church-zero church-zero)` represent $0^0$? Is that 1 or 0 under Church's encoding? (Think about what `(n m)` does when `n` is zero.)

### H11. Your own tiny machine (code)

Using the tape/machine scaffolding from `solutions.rkt` (you may copy `define-struct tape`, `define-struct move`, `read-cell`, `write-cell`, `move-head`, `snapshot`, `machine-trace`), design a **3-state machine of your own** that behaves like this:

- starts on a blank tape in state `'P`
- walks right, writing `1` in every cell, until it has written **exactly three** 1s
- then halts

Define `(define (my-transition state cell) …)` and verify with `racket` that this prints the expected values:

```racket
(define my-trace (machine-trace my-transition 'P (make-tape empty empty)))
(length my-trace)                                  ; expect 4 steps
(count-ones (first (rest (first (reverse my-trace)))))  ; expect 3 ones
```

**Hint:** `machine-trace` records each configuration *before* the step that changes it. So the trace's last entry shows the tape just before your final step — which means the final step should be a *halt check* (the machine reads a cell, writes nothing new, and stops). Expect **4** steps: three write steps plus one halt-check step. A state is "remembering" the count; use that.

**Explain in 2–3 sentences** how your transition table "counts to three", and state your machine's termination argument (why it must halt).

### H12. The one-paragraph takeaway (connect history to course, challenge)

Write one paragraph (no more than 120 words) titled **"Why CS135 teaches what it teaches"**, using at least **four** of these terms correctly: *substitution, lambda, halting, stored program, recursion, cond, Gödel, Church–Turing thesis*. The paragraph should make one coherent argument — not a list of facts.

---

## Grading rubric (for the tutor)

| Problem | Tests | Full credit requires |
|---|---|---|
| I1–I4 | Reading + explain | Each separation named with artifact AND CS135 construct |
| I5–I6 | Explain | Correct understanding of self-reference / no-general-procedure nuance |
| H7 | Explain | Question + answer + consequence, all three present |
| H8–H9 | Connect | Both directions named (history→course and course→history), concrete example in H8 |
| H10 | Code | Verified output 10, 25, 25; correct explanation of 25 and of stretch |
| H11 | Code | Verified 3 ones; explanation of counting + termination argument |
| H12 | Challenge | Coherent argument using 4+ terms correctly, ≤120 words |
