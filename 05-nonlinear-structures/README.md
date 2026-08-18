# Unit 05 — Non-Linear Structures

**Syllabus hours:** ~6h
**Language level:** Beginning Student (BSL) — everything here needs only
structs, `cond`, recursion, and lists. No BSL+ or ISL required.
**Approach:** Instructive — explain, show, practice. Every `.rkt` file is
CLI-verified: `racket FILE.rkt` must print the expected values and exit 0.

## Learning goals (by the end of this unit)

1. Write the binary-tree data definition and derive its **two-branch
   template** mechanically (the whole block in one idea: a tree is a list
   with two `rest`s).
2. Write structural-recursion functions over trees: `tree-sum`,
   `tree-height`, `tree-count-nodes`, `tree-count-leaves`,
   `tree-contains?`, `tree-product`, `tree-map-double`, `tree->list`.
3. Recognize **mutually referential data definitions** (data that points
   at itself through a list: folders, org charts, forests) and write the
   *function pair* they demand — one function per data definition, calling
   each other.
4. Apply the pair pattern to three classic problems: `Forest = List-of-BT`,
   a file system (`FSItem` = File or Folder), and an org chart
   (`Employee` = Worker or Manager, e.g. `count-employees`).
5. Get a first taste of binary search trees: `bst-insert` and
   `bst-contains?` (one subtree per call — the seed of the whole "sorted
   data" idea) and the AVL-style `tree-balanced?` challenge.

## Prerequisites

- Unit 04 (lists): `cons`, `first`, `rest`, `empty?`, `append`, the list
  template. Trees reuse that template with an extra branch.
- Unit 02 (structs): `define-struct`, constructors, selectors, predicates.
- Unit 03 (syntax/semantics) is a nice-to-have, not required.

## Navigation — read in this order

| File | What it is | Read when |
|---|---|---|
| `01-binary-trees.md` | Binary trees: data definition, template, 7 worked examples with substitution traces, gotchas | First |
| `01-binary-trees.rkt` | The verified code behind lesson 1 — type it, run it, poke it | Alongside lesson 1 |
| `02-mutual-recursion.md` | Mutual recursion: Forest, file system, org chart — the function-pair pattern, fully worked | Second |
| `02-mutual-recursion.rkt` | The verified code behind lesson 2 | Alongside lesson 2 |
| `assignments.md` | 14 tiered problems: in-class (1–4) + homework (5–14), no solutions | After both lessons |
| `answers.md` | Full solutions with explanations and traces | After attempting |
| `solutions.rkt` | All assignment solutions, CLI-verified | After attempting |

## How to verify anything

```bash
cd 05-nonlinear-structures
racket 01-binary-trees.rkt        # 16 printed proof values, EXIT:0
racket 02-mutual-recursion.rkt    # 14 printed proof values, EXIT:0
racket solutions.rkt              # 28 printed proof values, EXIT:0
```

Expected: clean exit, and the printed values are the *evidence* — each
file ends with top-level expressions whose outputs you can hand-check
(the last section of every `.md` shows the expected stdout).

## What to know before you start

- **`check-expect` does NOT surface failures on the CLI.** It is kept in
  every file for DrRacket's teaching value; the CLI proof is the trailing
  print statements. In DrRacket, `check-expect` failures show up as red
  failures in the interactions window — always run your work there too.
- **Two printers, one value.** The CLI prints `empty` as `'()` and lists
  as `(cons 2 (cons 4 ...))`; DrRacket's interactions window shows lists
  as `(list 2 4 ...)`. Same data, different display.
- **Mutual recursion is legal in BSL** — the two functions of a pair can
  call each other even though each is defined after the other. The
  teaching languages compile the definitions as a unit. (Verify it
  yourself: define `f` calling `g`, define `g` calling `f`, call `f`. It
  runs.)
- **The one-sentence summary of the whole unit:** data definitions that
  point at themselves give you templates that recurse on themselves; data
  definitions that point at each other give you *pairs* of templates that
  recurse on each other. Structure of data → structure of code, always.

## Bridge to Unit 06

The tree template and the mutual-recursion pair pattern are the raw
material the abstraction block will package into reusable higher-order
functions (`map`-like and `fold`-like tree walkers). The repetition you
feel while writing `tree-sum`/`forest-sum`/`fsitem-size`/`count-employees`
is *intentional* — Unit 06's payoff is factoring exactly that repetition
into one function parameterized by the part that changes.
