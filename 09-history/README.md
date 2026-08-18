# Unit 09 - History of Computer Science

**Syllabus hours:** ~1.5h (light, fun, conceptual block; schedule near a break or before an exam crunch)
**Topics:** Babbage and the mechanical era; ENIAC and the stored-program idea; Hilbert, Gödel, Church, Turing; the lambda calculus → Lisp → Scheme → Racket lineage; why CS135 teaches what it teaches.
**Approach:** Instructive but relaxed. This unit carries no new language machinery; it pays off everything Aaron already knows by showing *where it came from*. The `solutions.rkt` demo is the only code, and it is deliberately small.
**Prerequisites:** Units 06-08 (lambda, higher-order functions, recursion); this unit leans on them constantly.
**Verification:** `racket solutions.rkt` must exit 0 and print the values shown at the bottom of `03-connections.md`.

## Navigation

| File | What it is | Read when |
|---|---|---|
| `01-early-computing.md` | Babbage, punch cards, ENIAC, the stored-program concept, von Neumann architecture | Session 1 (first half) |
| `02-foundations.md` | Hilbert's program, Gödel's incompleteness, Church's lambda calculus, Turing machines, the halting problem, the Church-Turing thesis | Session 1 (second half) |
| `03-connections.md` | The functional-programming lineage and what all of this means for how CS135 teaches and how we program today | Session 1 (finale) or homework reading |
| `assignments.md` | In-class discussion questions + homework (reading questions, explain-in-your-own-words, history→course connections, two small code challenges) | After reading 01-03 |
| `answers.md` | Full model answers for every assignment problem | After attempting |
| `solutions.rkt` | The verified code: Church numerals in ISL+ + a 2-state busy-beaver Turing machine | Alongside 02 and 03; run it whenever a code block appears |

## How to verify the demo

```bash
racket solutions.rkt
```

Expected: exit code 0, then these printed values (in order):

```
0 1 2 0 2 3 4 5 4 6 0 8 9     ; Part 1: Church arithmetic (0..2, nat, succ, add, mult, pow)
6                             ; Part 2: busy beaver, steps run
4                             ; Part 2: busy beaver, ones left on the tape
(list (list 'A '()) … )       ; Part 2: the busy beaver's full trace
5 10 25 25 1 0 1              ; Part 3: H10: 5, 5+5, 5*5, 5^2, then 0^0=1, 0^2=0, 2^0=1
4 3 (list (list 'P '()) … )   ; Part 3: H11: 4 steps, 3 ones, and the trace
2                             ; Part 4: census-card demo (two 30-year-olds)
15 5                          ; Part 4: closure demo (add5)
'halt 'halt                   ; Part 4: state-machine demo
```

The first line is Church arithmetic: numbers 0 through 9 popping out of pure function application. Then the busy beaver runs 6 steps and leaves 4 ones (with the trace showing the tape growing), H10/H11 solve the two code assignments, and Part 4 runs the small course-connection demos quoted in the `.md` files. Every code block inside the `.md` files is copied verbatim from this verified file.

## Teaching notes (for the tutor)

- This is the one block where the *stories* carry the weight; tell them like stories. Babbage vs. the Victorian funding committee, Ada Lovelace's 1843 note that is the first program, the ENIAC women reprogramming a 30-ton machine by rewiring it, Turing's 1936 paper written while Gödel and Church were independently answering the same question.
- Keep the runtime loose; the goal is that Aaron finishes the block feeling that **his course is the direct descendant of these ideas**, not that he has memorized dates.
- The single most powerful moment is running `solutions.rkt` and watching `(church-to-nat (church-pow church-two church-three))` print `8`: exponentiation turned out to be *just function application*. That one line justifies the whole unit.
