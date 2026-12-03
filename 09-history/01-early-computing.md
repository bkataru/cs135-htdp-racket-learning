# 01 - Early Computing: From Babbage's Engines to the Stored Program

**Reading time:** ~30 min. **Companion demo:** `solutions.rkt` (Part 2, the Turing machine; read it after Section 5).

## Learning goals

By the end of this file you should be able to:

1. Explain what the Difference Engine and the Analytical Engine were, and why the Analytical Engine is called a "programmable" machine.
2. Say what Ada Lovelace actually did (and what she didn't).
3. Explain the difference between ENIAC's original programming model and the stored-program idea.
4. Draw the von Neumann architecture and name the "bottleneck".
5. Connect each historical artifact to a concept you already use in CS135 (tables, `cond`, data definitions, programs as data).

---

## 1. Before electronics: computation as a *manual service*

For most of human history, "computing" was a job description, not a machine. A *computer* was a person who computed, often a woman, and later an army of them producing ballistics tables during World War II. Tools existed, but they only helped with one operation at a time:

| Tool | Date | What it did | Limitation |
|---|---|---|---|
| Abacus | ~2400 BCE | Add/subtract/multiply/divide by hand with beads | Human drives every step |
| Napier's bones | 1617 | Multiplication via printed rods (log tables in rod form) | Still manual |
| Pascal's calculator | 1642 | Mechanical add/subtract (gears) | A machine, but a single operation |
| Leibniz's stepped reckoner | 1672 | +, −, ×, ÷ mechanically | Never reliable in practice |
| Slide rule | ~1650-1970s | Multiply/divide via logarithms | Precision limited to 3-4 digits |

The distinction that matters for the whole unit: these were **calculators**. They performed the arithmetic you asked for, one step at a time. What nobody had built was a machine that could *follow a sequence of steps on its own*: a **programmable** machine. That step, from "a machine that calculates" to "a machine that executes a procedure", is the invention of **programming**, and it happened twice, a century apart: once in the head of a Victorian mathematician, and once in the wiring of a 30-ton American war machine.

---

## 2. Charles Babbage and the Analytical Engine (1837)

Charles Babbage (1791-1871) was a Cambridge mathematician with a famous hobby: *hating errors in printed math tables*. In the 1820s he found that the astronomical tables used for navigation were riddled with mistakes made by the human "computers" who calculated them. So he designed a machine to remove the human from the loop.

### 2.1 The Difference Engine (1820s-1830s)

The Difference Engine automated the **method of finite differences**: a clever trick that lets you build a polynomial table using only *addition*.

**Worked example 1: why "difference" engines work.**

Problem: produce a table of $n^2$ for $n = 0, 1, 2, \dots$ using only addition.

Step 1: write the first few values and the successive *differences*:

    n:    0    1    2    3    4
    n^2:  0    1    4    9   16
    1st Δ:   1    3    5    7        (each = next − current)
    2nd Δ:     2    2    2           (constant!)

Step 2: notice the second difference is constant (2). For any quadratic, the second difference is constant; that's what makes the method mechanical.

Step 3: to extend the table, just add backward:

    n^2 at 4 = 16
    1st Δ becomes 7 + 2 = 9   →   n^2 at 5 = 16 + 9 = 25
    1st Δ becomes 9 + 2 = 11  →   n^2 at 6 = 25 + 11 = 36

Step 4: a machine that can add can churn out the whole table forever. No multiplication, no human judgment.

**Takeaway (course connection):** the Difference Engine is a *pure function*: same input column, same output, every time, forever. The "state" it keeps (current value + current differences) is exactly the accumulator style you met in generative recursion: the machine carries forward just enough context to produce the next row. No magic, just an invariant maintained by repetition.

Fun fact: the Difference Engine No. 1 was never finished in Babbage's lifetime. The British government funded it, then stopped. In 1991 a team at the Science Museum in London built **Difference Engine No. 2** from Babbage's original drawings: 8,000 parts, 5 tonnes (with its printer completed in 2000), and it works perfectly. The design was right; 19th-century machining tolerance was the problem.

### 2.2 The Analytical Engine (1837): the first programmable computer

Babbage's real masterpiece came in 1837. The Analytical Engine was a *general-purpose* machine, and its design maps 1:1 onto the course you're taking. It had:

| Analytical Engine part | What it did | Modern/CS135 equivalent |
|---|---|---|
| **Store** | Held numbers in columns of gears | Memory: variables, `define`d values |
| **Mill** | Performed arithmetic (+ − × ÷) | The ALU: `+`, `*`, `quotient`… |
| **Operation cards** | Chose which operation the Mill performed | Function names |
| **Variable cards** | Selected which Store columns fed the Mill | Arguments / parameters |
| **Barrel** | Repeated sequences of operations | Loops, and in your course **recursion** |
| **Jacquard punch cards** | The program, the sequence of operations | The `.rkt` file itself |

The punch cards were borrowed from the Jacquard loom (1804), which wove patterns into cloth by reading holes punched in a chain of cards. Babbage's insight: **a pattern of holes is data, and data can control a machine**, whether the pattern says "red thread here" or "add Store column 3 to column 7". This is the first time the *program* was separated from the *machine*: you don't rewire the engine to solve a new problem, you feed it new cards.

### 2.3 Ada Lovelace: the first programmer

Augusta Ada Byron, Countess of Lovelace (1815-1852), translated an Italian engineer's memoir about the Analytical Engine, and her footnotes doubled the length of the original. In **Note G (1843)** she published what is universally regarded as **the first computer program**: a table of instructions for computing Bernoulli numbers on the Analytical Engine, complete with the loop that repeats a block of operations.

Three things to get right about Ada (two of them common myths):

- ✅ She did write a real algorithm, a loop nest with an inner repeat expressed as an instruction table, a century before ENIAC.
- ❌ Myth: she "invented programming" in a vacuum. Menabrea's memoir mentions Bernoulli numbers only in passing (without an algorithm); Babbage suggested them as an example, and Lovelace worked out, tabulated, and annotated the Note G program herself, building on Babbage's machine notes.
- ❌ Myth: she predicted "artificial intelligence". She wrote the opposite: the Engine "has no pretensions whatever to originate anything… it can do whatever we *know how to order it* to perform."

That last quote is worth keeping: it is the cleanest statement ever written of what a program is, **a procedure the machine can follow but cannot invent**. You write the `cond`; the machine just does the substitution.

**Worked example 2: Lovelace's loop, in CS135 terms.**

Problem: read her description and express the "repeating block" as a course concept.

- Her instruction table uses "repeated operations" (the Barrel) to run the same arithmetic over successive index values.
- In CS135 that repetition is expressed as *recursion over a natural number*: a function whose recursive call is on `(sub1 n)` is, mechanically, a loop with a counter.
- Her program also branches on conditions (whether the current term is done), which in CS135 is a `cond` clause chosen at runtime.
- So `(define (bernoulli-term n) (cond [(= n 0) …] [else … (bernoulli-term (sub1 n))]))` is the shape of her 1843 table, and that is the shape of your design recipe. Nothing about the *idea* of a program has changed in 180 years; only the material.

**Takeaway:** by 1843, the complete concept of a program existed on paper: stored data, arithmetic operations, sequencing, looping, and branching. What was missing was the *machinery* to run it, and that took another century.

---

## 3. The punch-card data era (1880s-1940s)

While Babbage's engines stayed on paper, his *card* idea conquered the world of data.

- **1890:** Herman Hollerith's tabulating machines let the US Census Office finish the count in six months (with the headline population total announced after six weeks) and complete the full tabulated data in roughly two years instead of over eight for 1880, using punch cards for each person's attributes (age, sex, occupation…). The 1890 census was the first large-scale *data processing* project.
- Hollerith's company merged into what became **IBM** in 1924. Punch cards ("IBM cards") dominated data processing until the 1970s.
- By the 1940s, a card was a **record**: 80 columns, 12 rows, one hole pattern per character. A deck of cards was a *file*; a different deck was a *program*.

**Worked example 3: a punch card is a struct.**

Problem: model one 1890 census card as CS135 data.

A card encodes a fixed set of fields. That is precisely a **struct**:

```racket
;; A Person-Card is (make-person-card Natural Symbol Symbol Symbol)
(define-struct person-card (age sex occupation state))
(define deck
  (list (make-person-card 30 'male 'farmer 'NY)
        (make-person-card 30 'female 'teacher 'OH)
        (make-person-card 45 'male 'farmer 'NY)))
;; count the 30-year-olds, like Hollerith's tabulator
(length (filter (lambda (c) (= (person-card-age c) 30)) deck))  ; expect 2
```

- Each card is one instance of a data definition.
- A *stack* of cards is a `ListOfPersonCard`, a list recursed over with `first`/`rest` just like any other.
- "Tabulating" = a filter + a count. The final line above, `(length (filter (lambda (c) (= (person-card-age c) 30)) deck))`, is the modern ghost of an 1890 tabulating machine, minus the gears and the dust. (Run `racket solutions.rkt`; the printed `2` is the 1890 census machine's answer for "how many 30-year-olds".)

**Takeaway:** the card era taught the industry that **data has structure and programs are data**. Both ideas are load-bearing in this course: every `define-struct` is a card layout, and your `.rkt` file is a deck of cards your machine (Racket) reads.

---

## 4. ENIAC (1945): the first general-purpose electronic computer

**ENIAC** (Electronic Numerical Integrator and Computer), completed at the University of Pennsylvania in 1945, was built to compute **ballistics tables** (the trajectories of artillery shells) faster than the human "computers" who were months behind the war effort.

The specs still impress:

- 30 tons, ~1800 square feet of floor space, 17,468 vacuum tubes
- ~5,000 additions per second (a handheld calculator from the 1970s was comparable, but ENIAC got there first)
- Programmed by **physically rewiring it**: plugging cables and setting switches. A "program" was a patchwork of patch cables

### 4.1 The ENIAC women

The people who actually made ENIAC compute were six women: **Jean Bartik, Kathleen "Kay" McNulty, Marlyn Meltzer, Ruth Teitelbaum, Frances Spence, and Betty Holberton**. They were hired as "computers" (the job title!) and taught themselves to program the machine by studying its blueprints. They wrote the first programs and invented the first systematic debugging sessions, and then were written out of most history books until the 1980s. (The famous literal bug, a moth taped into a logbook on September 9, 1947 with the joke "First actual case of bug being found", came from Grace Hopper's team on the Harvard Mark II, and the word "bug" for hardware faults already went back at least to Thomas Edison in the 1870s.) If you ever wonder whether programming is "a man's world", the actual history says otherwise: the first professional programmers were women.

**Worked example 4: rewiring vs. stored program.**

Problem: why was ENIAC's plug-and-switch model painful, in CS135 terms?

- Every new problem = a new "program" = hours of crawling around a 30-ton machine moving cables.
- The program and the machine were the *same physical thing*. There was no `.rkt` file; the "file" was the wiring.
- A stored-program machine separates them: the program lives in *memory as data*, so changing the program is writing numbers, not moving cables.
- Course connection: this is exactly why a **function is a value** in ISL+. When you pass `map` a function, you are doing what ENIAC could not: treating a procedure as *data* that can be handed around, stored, and manipulated. The power you feel with `lambda` is the stored-program idea, one level up.

**Takeaway:** ENIAC was the first *electronic general-purpose* computer, but its programming model was a dead end. The future belonged to the idea that the program itself lives in the machine's memory.

---

## 5. The stored-program concept and the von Neumann architecture (1945)

In June 1945, while ENIAC was still being finished, the mathematician **John von Neumann** circulated the *First Draft of a Report on the EDVAC*, describing the next machine. (The ideas were developed with Eckert, Mauchly, and others at the Moore School; von Neumann's report is the document history remembers.) Its core proposal: **store the program in the same memory as the data**, as numbers, so the machine can read its own instructions from memory. This is the **stored-program concept**, and essentially every computer since, including the one you're reading this on, is a **von Neumann machine**.

    ┌──────────────────────────────┐
    │           MEMORY             │
    │  (stores BOTH the program    │
    │   and the data, as numbers)  │
    └──────────┬───────────────────┘
               │
    ┌──────────────┐       │       ┌──────────────────┐
    │  CONTROL     │◄──────┼──────►│  ARITHMETIC/     │
    │  UNIT        │       │       │  LOGIC UNIT (ALU)│
    │ (reads &     │       │       │  (the Mill)      │
    │  executes    │       │       └──────────────────┘
    │  instructions)       │
    └──────┬───────┘       │
           │               │
    ┌──────▼───────┐       │
    │  INPUT       │◄──────┘        OUTPUT ──► human / storage
    └──────────────┘

Four parts, every one of which you can name in CS135 terms:

1. **Memory**: where `define`d values and function definitions live.
2. **Control unit**, the *evaluator*: it reads an instruction, does the substitution, moves on. In this course the control unit is DrRacket's stepper.
3. **ALU**, the Mill: `+`, `*`, `quotient`, `remainder`, and friends.
4. **I/O**: printing results, reading input.

### 5.1 The von Neumann bottleneck

Because program and data share one memory and one bus, the CPU must *fetch* each instruction before executing it. That single shared pathway is the **von Neumann bottleneck**: the memory bus is the slowest part of every von Neumann machine, and modern CPUs spend most of their transistors on caches and pipelines precisely to hide it. The machines that avoid it (separate program/data memories, like early Harvard-architecture machines, or GPUs with wide memory paths) do so by giving up the *flexibility* of the stored program. There is a real engineering trade-off hiding in a 1945 design decision.

### 5.2 ENIAC became stored-program too

In 1948 ENIAC itself was retrofitted with a primitive stored-program capability ("the Converter"), proof of how quickly the community understood the idea was better. And in 1949 the EDSAC (Cambridge, built by Maurice Wilkes, who read von Neumann's draft) became the first machine to run a stored program from memory in daily use.

**Worked example 5: the stored program, in your own hands.**

Problem: identify the stored-program concept in your own workflow.

- You write `(define (f x) …)` in a `.rkt` file. The text is *data*, a string of characters on disk.
- Racket's reader parses it into a data structure; the evaluator executes it.
- The program you run and the data you process are both just… files. Nothing about `(f 5)` being "code" is special to the machine; it's only special to the *evaluator's* decision to run it.
- That is precisely von Neumann's idea, and it is also the seed of Lisp's most radical feature (Section 3 of file 03): **code and data are the same kind of thing**, so a program can build programs.

**Takeaway:** the stored-program concept is the single most important hardware idea in this unit, and your course teaches its *conceptual* descendants: functions as values (ISL), `lambda` (ISL+), and later in your degree interpreters, compilers, and operating systems, all of which are just programs that treat other programs as data.

---

## 6. Timeline so far

| Year | Event | One-line significance |
|---|---|---|
| 1804 | Jacquard loom | Punch cards control a machine |
| 1837 | Babbage designs the Analytical Engine | Store, mill, program cards: the first programmable machine *on paper* |
| 1843 | Ada Lovelace publishes Note G | The first published program (Bernoulli numbers) |
| 1890 | Hollerith tabulates the US census | Punch-card *data processing* at industrial scale |
| 1936 | Turing's paper; Church's lambda calculus | (File 02: the mathematical foundations) |
| 1941 | Konrad Zuse's Z3 (Germany) | Working program-controlled electromechanical computer |
| 1944 | Harvard Mark I | Electromechanical, program on paper tape |
| 1945 | ENIAC completed | First general-purpose *electronic* computer (wired programs) |
| 1945 | von Neumann's EDVAC report | The stored-program concept |
| 1949 | EDSAC runs a stored program | Stored-program machines become real |

---

## 7. Gotchas: the myths that won't die

1. **"Babbage built the first computer."** He never finished either engine. The *design* was right; the manufacturing was not. (And the Difference Engine is not a general-purpose computer anyway; it's a specialist table-maker.)
2. **"Ada Lovelace wrote the first program."** She wrote the first *published* program, and it is a genuine algorithm, but she had help with the math and never saw the engine run. The legend exaggerates the solo genius; the reality is more interesting: a woman in 1843 understanding programming deeply enough to explain it to the world.
3. **"ENIAC was the first computer."** It was the first *general-purpose electronic* one (debatably: the Atanasoff-Berry Computer, 1942, and the British Colossus, 1943, predate it; Zuse's Z3 predates both). More importantly, ENIAC's *programming model* was a dead end; the stored program won.
4. **"The ENIAC programmers were technicians."** The six women were doing what we'd call software engineering (planning, debugging, optimizing) on a machine with no assembler, no compiler, and no manual. "Technician" was the label used to keep their pay low, not a description of the work.
5. **"Von Neumann invented the computer."** He consolidated and publicized an idea being developed by several people (Eckert, Mauchly, and others had proposed stored-program variants earlier). Attribution in history is rarely a single name; it's a conversation, and the report is the part of the conversation we kept.

---

## 8. Why this matters

Everything in this file is a *separation* being invented, and separation is what you practice all semester:

- **Program separated from machine** (Babbage's cards) → you can write `.rkt` files without owning a computer.
- **Program separated from data** (Hollerith's cards, stored program) → data definitions (`define-struct`) and programs are different files that meet at well-defined interfaces.
- **State separated from procedure** (the Difference Engine's accumulators, ENIAC's rewiring) → your functions take inputs and produce outputs instead of "being" the machine.

The design recipe (data definition, signature, examples, template, body, tests) is an engineering answer to a question these machines make vivid: *what exactly are we asking the machine to do, and how will we know it did it?* The Difference Engine ran for years without tests; it didn't need them because it only ever did one thing. The moment a machine can run *any* procedure, `check-expect` stops being optional.

---

## 9. Fun hook

Babbage met the famous Mechanical Turk automaton chess "player" in London in 1819, long before he met Ada Lovelace. He played it twice and lost both games, and he suspected the "magic" was an elaborate hoax rather than mechanical thought, and he was right: a hidden human chess master operated the machinery. A century later, engineers would make the opposite wager: that a clockwork of 17,000 vacuum tubes *could* be made to seem like it thinks. Both moments carry the same lesson: **whatever looks like magic is a machine, and machines need programs.** You're learning to write those programs, the actual magic part, the part the Victorians couldn't automate.
