# 03 — Connections: What the History Means for How You're Learning to Program

**Reading time:** ~30 min. **Companion demo:** `solutions.rkt` — everything below quotes from it.

## Learning goals

By the end of this file you should be able to:

1. Recite the lineage lambda calculus → Lisp → Scheme → Racket and say what each step contributed.
2. Explain why "evaluation is substitution" is not a teaching convenience but the literal execution model of the lambda calculus.
3. Explain, in your own words, why CS135 teaches recursion before loops, functions as values, and immutable data — and where each choice came from historically.
4. Name two ways the stored-program idea shows up in your daily Racket workflow.
5. Explain what "Racket is Turing-complete" actually means and why it's both profound and routine.

---

## 1. The family tree

Everything in this course descends from one 1936 idea. The line is short and almost embarrassingly direct:

    1936  Alonzo Church      lambda calculus        "computation = function application"
      │
      ▼
    1958  John McCarthy      Lisp                   "lambda + lists + code-as-data"
      │
      ▼
    1975  Steele & Sussman   Scheme                 "lexical scope, first-class procedures,
      │                                              a tiny core language"
      │
      ▼
    1995+ PLT team           Racket                "Scheme with batteries: design recipe
                                                     languages (BSL → ISL+), contracts, tests"

### 1.1 Lisp (1958) — McCarthy builds a machine for Church's calculus

John McCarthy needed a language for a project on "advice taker" AI. He looked at the lambda calculus, added three things — **lists**, the conditional expression (`cond`), and **code-as-data** — and called it LISP ("LISt Processing"). Two decisions shaped everything after:

1. **The `eval` function.** In Lisp, a program is a list, so a function can *build a program* and then run it with `eval`. The universal Turing machine, as a language feature. No other language family mainstreamed this until JavaScript's `eval` decades later.
2. **Everything is an expression.** Lisp programs are expressions that produce values — there is no separate "statement" kind. You know this as: every line of your `.rkt` file is an expression; `cond` is an expression, not a statement; `if` returns a value.

Fun fact: McCarthy's original 1958 Lisp had no `eval`; he added it after realizing the universal-machine idea was implementable — and it's been the defining feature of the family ever since.

### 1.2 Scheme (1975) — the clean core

Guy Steele and Gerald Jay Sussman were writing an AI course's teaching materials (about actors and continuations, of all things) and kept stripping Lisp down until they got to something with a *provably small* core. Scheme contributed the two properties you now take for granted:

- **Lexical scope** — a `lambda`'s free variables are resolved where the `lambda` is *written*, not where it's *called*. That's why `make-adder` works the way it does:

```racket
(define (make-adder n)
  (lambda (x) (+ x n)))
(define add5 (make-adder 5))
(add5 10)  ; expect 15
(add5 0)   ; expect 5
```

  — `n` is captured from the surrounding function: `(make-adder 5)` returns a function that remembers `n = 5`, so `(add5 10)` gives `15` and `(add5 0)` gives `5`. This "closure" behavior is Scheme's gift to the world, and your Unit 06–08 material is mostly Scheme's core in slow motion. (Both printed values, `15` and `5`, are in the verified output of `solutions.rkt`.)

- **First-class procedures** — functions are values: stored, passed, returned. `map`, `filter`, `foldr` are not builtins in Scheme; they're *functions you could write yourself* (and you did, in Unit 08).

### 1.3 Racket (1995–) — the teaching language with training wheels you can remove

The PLT team (Matthias Felleisen et al.) built Racket around a radical teaching idea: instead of teaching one fixed language, provide a **ladder of languages** — BSL, BSL+, ISL, ISL+, ASL — each a real, restricted dialect that only admits the concepts taught so far. That's the *exact* reason your course file headers say `htdp-beginner-reader.ss` today and will say `htdp-intermediate-lambda-reader.ss` by Unit 08: you are literally switching dialects as you learn. You are not "using Racket"; you're climbing Racket's ladder, which is the design recipe made linguistic.

So when you write this in `solutions.rkt`:

```racket
(define church-zero (lambda (f) (lambda (x) x)))
```

you are typing a 1936 Church term, in 1958 Lisp syntax, under 1975 Scheme scope rules, inside a 1995 teaching dialect designed so that the moment you write it, you *understand* it. Ninety years of design decisions are doing you a favor you never had to ask for.

---

## 2. Evaluation is substitution — the literal execution model

You were taught in Unit 03 that Racket evaluates by **substituting arguments into function bodies**:

    (define (f x) (+ (* x x) 1))
    (f 5)
    = (+ (* 5 5) 1)          ; substitute 5 for x
    = (+ 25 1)
    = 26

You were told, correctly, that this is the model DrRacket's stepper animates. Here's the historical upgrade: **this is not a simplification of how Racket works. It IS how the lambda calculus works, and Racket inherited it whole.**

The lambda calculus's only computation rule is called **β-reduction** (beta-reduction):

    ((lambda (x) body) arg)  ⇒  body with arg substituted for x

That single rule is the entire execution model of the lambda calculus. Every substitution trace you've ever drawn in this course is a sequence of β-reductions. Recursion, `cond`, `local` — all of them are *macros over* this one rule in the underlying calculus. When you trace:

    (church-to-nat church-two)
    = ((church-two add1) 0)
    = (((lambda (f) (lambda (x) (f (f x)))) add1) 0)     ; β-reduction
    = ((lambda (x) (add1 (add1 x))) 0)                    ; β-reduction
    = (add1 (add1 0))                                     ; β-reduction
    = 2

…you are doing the exact same kind of step Church wrote down in 1936, and the stepper in DrRacket is a *β-reduction engine with a pretty face*. The reason CS135 teaches substitution rather than "how a CPU works" is not pedagogical preference — it's that substitution is the *actual* semantics of the language. CPUs are the engineering; substitution is the truth.

**Worked example 1 — trace the busy beaver's `local` as substitution.**

Problem: the `machine-trace` stepper uses `local`. Trace one call by substitution.

    (machine-trace transition 'A (make-tape empty empty))
    ; state is 'A, not 'HALT, so take the else clause:
    = (local [(define mv (transition 'A (read-cell (make-tape empty empty))))]
        (cons (list 'A (snapshot (make-tape empty empty)))
              (machine-trace …)))
    ; read-cell of an empty right side is 0; (transition 'A 0) = (make-move 1 'B 'R)
    = (cons (list 'A '())
            (machine-trace transition 'B (move-head (write-cell (make-tape empty empty) 1) 'R)))

One step of β-reduction, one step of the machine. The stepper's recursion *is* the machine's next-state function. There is no gap between "the history's abstract machine" and "the code that simulates it" — the code is a translation of the machine, clause for clause.

---

## 3. Why CS135 teaches what it teaches — the historical receipts

Every pedagogical choice in this course has a historical origin. Here's the scorecard:

| Course choice | Historical root | Why it's right |
|---|---|---|
| **Recursion before loops** | The lambda calculus has no loops — repetition is recursion (`(n f)` applies f n times). Loops are a machine-model invention (von Neumann) that had to be *proven equivalent* to recursion. | Recursion matches the language's actual semantics; loops are an optimization wearing a control-flow costume. Learn the truth first, the costume later. |
| **`lambda` (anonymous functions)** | Direct import from Church, via Lisp. | If you can name a function, you can pass it; if you can pass it, you can abstract over behavior (`map`, `foldr`). That's the entire content of "abstraction". |
| **Functions as values (higher-order functions)** | The lambda calculus is *only* functions — "functions as values" is not a feature there, it's the whole universe. | HOFs let you factor out the shape of a computation (`map` is the shape of list-transformation), which is the single biggest productivity lever in programming. |
| **Immutable data (no `set!` yet)** | Pure lambda calculus has no mutation; Lisp added `set!` as an afterthought, and every bug class since has been mutation-related. | Immutability makes substitution work — you can't trace a function whose inputs change under you. CS135 builds the substitution intuition first, then (in ASL) lets you see what mutation buys and costs. |
| **Data definitions + `define-struct`** | Punch cards (file 01) taught the industry that data has fixed structure; stored programs made that structure addressable. | Every bug in a typed discipline is a data-definition violation; the design recipe catches them early. |
| **`check-expect` everywhere** | Babbage's Difference Engine needed no tests (one program, ever). ENIAC's first programs needed debugging sessions with literal moths. | The moment programs become general, verification becomes a design activity, not a luxury. |
| **The stepper** | β-reduction, 1936, animated. | Substitution is the semantics; the stepper makes it visible, which is how you *learn* it instead of trusting it. |
| **Small core, many dialects (BSL → ISL+)** | Scheme's radical minimalism; Racket's dialect ladder. | You learn each idea when it's the only new thing; the language itself enforces the curriculum. |

---

## 4. Code and data are the same stuff — you've been doing this

The stored-program idea (file 01) and Gödel numbering (file 02) both say: *a program is data*. Three places you've already lived this in the course:

1. **Your `.rkt` file is text.** The file is data; Racket's reader turns the text into a parse tree; the evaluator runs the tree. Nothing in that pipeline treats "code" as a different *kind* of thing from the lists you `cons` — it's all data, transformed.
2. **`local` and functions-as-values.** `(define add5 (make-adder 5))` stores a *procedure* in a variable. That's code-as-data: a function value sitting in a binding, ready to be called or passed.
3. **The UTM in your homework.** When `machine-trace` receives `transition` as an argument — a function being *data* passed to another function — you are re-enacting Turing's universal machine: one stepper, any program.

The deep lesson: the reason functional languages feel "mathematical" is that they took the stored-program idea to its logical end — *everything* is data, including behavior, and behavior is just data that the evaluator chooses to run.

---

## 5. What "Racket is Turing-complete" means (and doesn't)

The Church–Turing thesis says every language computes the same functions. So the sentence "Racket is Turing-complete" is both the most profound and the most boring sentence in this unit:

- **Profound:** every program that any computer has ever run or will run can be expressed in the subset of Racket you learned by Unit 08. There is no hidden "more powerful" plane you'll unlock later. The Church numerals in `solutions.rkt` — 40 lines of pure `lambda` — are a *complete* model of all computation.
- **Boring:** it's also true of Python, C, JavaScript, and a hypothetical language with just `goto` and two variables. Turing-completeness is the *floor*, not a badge of honor.

What actually varies between languages is **expressiveness**: how cheaply the important ideas come out. That's the real argument for this course's choices. In BSL you can't write a loop because you don't need one — recursion is the natural spelling. In ISL+ you get `lambda` precisely when the material needs it. The languages are teaching you *which thoughts are worth having*, which is the quietest and most powerful thing a curriculum can do.

---

## 6. Worked examples — connecting history to the course

**Worked example 2 — how is a `cond` expression like a Turing machine state?**

A Turing machine is (state, symbol) → (symbol, direction, state). A `cond` is condition → result. The correspondence is structural:

- **The states are the function names.** In mutual recursion, `f` calls `g` calls `f` — exactly "enter state g, then state f". A mutual-recursion program is a finite state machine whose states happen to be named functions.
- **The symbol read is the input.** `(cond [(empty? lst) …] [else … (first lst) …])` reads the head of the list the way the head reads a tape cell.
- **The transition table is the clause list.** Each clause is a row: if you're in this situation, do this.
- **Halting is the base case.** A Turing machine halts when it enters `'HALT`; your recursion stops when the base case matches. "Does this machine halt?" and "does this function terminate?" are the same question wearing different hats — and the termination arguments you write in the design recipe are the answer for your specific machine.

**Worked example 3 — why does the lambda calculus matter for the `map` you wrote?**

`map` takes a function and a list and applies the function to every element. In the lambda calculus there are no lists and no `map` — but there is nothing *but* functions, so "applying a function to everything" is the native operation, and list processing is a pattern you *encode* (that's what Church's encodings are: data structures built out of functions). When you write `(map (lambda (x) (* x x)) lst)`, you're relying on the 1936 discovery that function application is powerful enough to be the *entire* computational substrate. `map` isn't "a library function" — it's the calculus's own idiom, promoted to a name.

**Worked example 4 — how is a Church numeral like a `foldr`?**

Look hard at the Church numeral:

```racket
(define church-two (lambda (f) (lambda (x) (f (f x)))))
```

It says: "given a step `f` and a start `x`, walk `f` twice." Now look at your `foldr`:

    (foldr f base (list a b c))  =  (f a (f b (f c base)))

A list is "the function that, given `f` and `base`, applies `f` down the spine of the list." A Church numeral is a list *without the elements* — just the spine: apply `f` n times to `x`. Lists and numbers are the same shape in this universe: **data structures as functions waiting for a fold**. This is why `foldr` feels like it "explains" everything — it's the encoding of data itself.

**Worked example 5 — the von Neumann bottleneck in your own programs.**

The bottleneck is: moving data between memory and CPU costs more than computing on it. You met the same economics in Unit 07/08: a naive structural recursion over a list *rebuilds* the list; an accumulator version walks it once. History's version: ENIAC's "memory" was a few registers — it *was* all bottleneck. Your version: every `append` in a recursive call copies; every extra pass over the data is a trip through the memory bus. The 1945 design decision is still deciding how you should write your functions today.

---

## 7. The human thread

The history you've read has a demographic pattern worth noticing, because it predicts your own career:

- **1843** — Ada Lovelace: a woman with no university education writes the first published program and the clearest early account of what programming is.
- **1945** — The ENIAC six (Jean Bartik, Kay McNulty, Marlyn Meltzer, Ruth Teitelbaum, Frances Spence, Betty Holberton): hired as "computers", taught themselves to program by reading blueprints, wrote the first programs and the first debug sessions.
- **1952** — Grace Hopper writes the first compiler (A-0), inventing the idea that "programs" could be written in something closer to English and *translated* — she literally coined "compiler" from the mathematical sense of the word.
- **1960s** — The field is professionalizing, and the women who built it are being systematically written out of its history books; recovery only began in the 1980s–90s.

The lesson isn't "some famous people were women" — it's that **programming was never about the hardware, and the people with the least access to the hardware were often the ones who understood what the hardware was for.** You're entering a field whose founding acts were done by people who had to invent the discipline from scratch, without role models. Every time you write `check-expect` you're standing on the ENIAC women's shoulders — they're the ones who figured out that debugging is a *systematic* activity, not a personality trait.

---

## 8. Gotchas

1. **"Racket is a Lisp, so it's old and irrelevant."** The family is 67 years old; the ideas are the industry's current frontier. Closures, immutability, higher-order functions, and code-as-data are now mainstream in Rust, JavaScript, Python, and Kotlin — they came *from* this family.
2. **"The stepper is just a teaching toy."** It's β-reduction, the actual semantics. Teaching tools that expose real semantics are the best kind of tool.
3. **"Turing-complete = can do anything."** It means "can compute any *computable function*" — a precise, bounded claim. There are lots of things it doesn't give you: guaranteed termination, decidability, security. Turing-completeness is a baseline, not a superpower.
4. **"History is trivia; the code is the course."** The code *is* the history. `lambda` is Church's notation. `cond` is Turing's table. Your recursion is Gödel's self-reference made constructive. Understanding the lineage is not decoration — it tells you *why* the design recipe has the steps it has, which makes the recipe stick.
5. **"We learned the easy version; real languages are different."** You learned the *core* version. Loops, mutation, classes — those are the derivable, less-fundamental parts. Everything you learn next will be expressible in the lambda calculus, because everything is.

---

## 9. Why this matters

Three sentences to carry out of the unit:

1. **Computation is a 1936 idea**, and everything since — every language, every machine, every "AI" — is a refinement of a 90-year-old discovery about the power of mechanical symbol manipulation.
2. **The limits are real and beautiful**: Gödel's incompleteness, the halting problem, and the busy beaver draw the boundary of what any fixed rule system can do — and knowing the boundary is what makes you an engineer rather than a user.
3. **You've been writing the history all semester**: the substitution traces, the `cond`s, the `lambda`s, the recursion — you already speak the language in which the history was written. This unit just gave you the dictionary.

---

## 10. Fun hook

There's a legend that when Turing's 1936 paper arrived at the journal, the editor was John von Neumann's collaborator — and von Neumann read it, recognized the universal machine instantly, and went on to design stored-program computers with the idea fresh in mind. Whether or not the legend is literally true, it *should* be: the 1936 paper is the moment the abstract idea of computation became the blueprint for every machine you've ever touched. The tape-walker from a Cambridge student's imagination is inside your phone right now, wearing a different hat and clocked a billion times faster. When you run `solutions.rkt` and watch a 2-state busy beaver write four ones — that's not a simulation of history. That's history, still running.
