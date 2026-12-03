# CS135 Course Plan: Syllabus Mapping & Hour Budget

## Source

Official CS135 (University of Waterloo) syllabus: 36 lecture hours across the blocks below. This course translates those hours into ~55 tutoring sessions (1 hr each) of direct teaching + guided practice + assignment support, matching the agreed year-long plan (2 sessions/week, ~50 weeks).

## Syllabus → Unit mapping

| Syllabus block | Official hours | Course unit | Tutoring sessions |
|---|---|---|---|
| Simple Forms of Data | 3 | `01-simple-data/` | 4 |
| Structured Data | 3 | `02-structured-data/` | 4 |
| Syntax and Semantics | 1.5 | `03-syntax-semantics/` | 1 |
| Arbitrarily Large Data: Lists | 6 | `04-lists-recursion/` | 8 |
| Non-Linear Structures | 6 | `05-nonlinear-structures/` | 8 |
| Abstraction Through Local Definitions | 9 | `06-abstraction/` + `08-hof-abstraction/` | 12 |
| Generative Recursion | 6 | `07-generative-recursion/` | 8 |
| History of Computer Science | 1.5 | `09-history/` | 1 |
| **Total** | **36** | | **46** |

Remaining ~9 sessions: assignment support, revision, mock problems, exam prep (buffer).

## What a session looks like

1. **Review** (5-10 min): last session's homework from `assignments.md`.
2. **Teach** (20-25 min): one concept file, reading + running its `.rkt` together.
3. **Type** (15 min): the student retypes the examples in DrRacket, building muscle memory.
4. **Practice** (10-15 min): in-class problems from `assignments.md`, tutor-guided.
5. **Set homework**: remaining problems + preview of next topic.

## Verification protocol

Every `.rkt` file in the course is verified:

```bash
racket <path>/<file>.rkt
```

Exit code 0 + correct stdout values = verified. `check-expect` lines stay in files for DrRacket's test window (they do not print on CLI, so the top-level output expressions are the CLI proof).

## Guiding principles

- **Instructive, not adversarial**: explain → show → practice. No "find the bug" scavenger hunts.
- **Density over coverage**: fewer topics, deeper treatment, more reps.
- **Muscle memory**: retype everything; handwritten substitution traces on paper.
- **Design recipe every time**: signature, purpose, examples, template, body, even for trivial functions, until it's automatic.
- **Fun and illuminating**: real analogies, "why this matters" everywhere, history connecting ideas.

## Notes on 2025-revised UW CS 135 (L00-L23) alignment

Waterloo restructured CS 135 in 2025 (24 lectures `L00`-`L23`). This repo matches the full 36-hour calendar block distribution above and goes deeper into `define-struct` trees (Unit 05), `local`/`lambda`/closures (Unit 06), generative recursion + accumulators (Unit 07), HOFs (`map`, `filter`, `foldr`, `foldl`, Unit 08), and history + Church numerals + busy-beaver Turing machines (Unit 09). Keep three 2025/2026 Waterloo deltas in mind when sitting CS 135 quizzes and assignments:

1. **Graded contract format:** UW grades `;; fn: Num Nat Bool Sym Str Char Any (listof X) -> ...` (no space before `:`, short type names `Num`/`Bool`/`Sym`/`Str`/`Char`/`(listof X)` rather than HtDP's `Number`/`Boolean`/`Symbol`/`List-of-X`).
2. **Binary trees without `define-struct` (L13):** Revised L13 models binary trees as 3-element lists `(list label left right)` (`mk-node`, `get-label`, `get-left`, `get-right`) alongside BST ordering. The structural recursion template (`empty?`, left subtree, right subtree) is identical.
3. **Extra late-term topics (L19-L21):** Recent slides also cover `(build-list n f)` (L19, alongside `map`/`filter`/`foldr`/`foldl`), directed graphs & graph backtracking (L20, building on Unit 07's choice-tree backtracking), and pseudorandomness/simulation (L21). Cover those short modules alongside Units 07-08 before final-exam prep.
