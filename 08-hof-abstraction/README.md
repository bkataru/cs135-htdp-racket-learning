# Unit 08 — Higher-Order Functions & Abstraction (map / filter / foldr / generic functions)

**Position:** Unit 08 of 09. Completes the "Abstraction Through Local Definitions" block (part 2 of 2 — unit 06 was part 1: `local` and `lambda`). Syllabus hours: 9h block, this unit is roughly sessions 5–8 of it.

## Goals

By the end of this unit Aaron can:

1. **Derive** `map` and `filter` from hand-written recursion — recognizing that "the only thing that changes" becomes a function parameter.
2. **Use** `map`, `filter`, and `foldr` fluently, with named functions and with `lambda`, to replace hand-written structural recursion on lists.
3. **Explain** `foldr`'s right-to-left semantics and trace `(foldr f base lst)` by substitution.
4. **Reimplement** `my-map`, `my-filter`, `my-foldr` from the structural list template, with signatures using type variables: `(X -> Y)`, `(X -> Boolean)`, `(X Y -> Y)`.
5. **Read and write parametric data definitions** (`List-of-X`, `BT-of-X`) and understand why one generic function works for every instantiation.
6. **Abstract over trees**: define `abstract-tree` and reimplement `tree-sum`, `tree-height`, `tree-product`, and even `tree-map` in terms of it.

## Prerequisites

- Unit 05 (structural recursion on lists) — the templates this unit generalizes.
- Unit 06 part 1 — `local` and `lambda` (anonymous functions).
- Unit 05 trees (for file 03) — `define-struct node`, `tree-sum`, `tree-height`.

## Navigation

| File | What it teaches | Run |
|---|---|---|
| `01-map-filter.md` / `.rkt` | map and filter: the "thing that changes becomes a parameter" derivation, lambda usage, chains, comparison tables | `racket 01-map-filter.rkt` |
| `02-foldr.rkt` / `.md` | foldr: the general combine pattern, sum/product/rebuild via foldr, right-to-left semantics, foldr + lambda | `racket 02-foldr.rkt` |
| `03-generic-functions.md` / `.rkt` | my-map / my-filter / my-foldr from templates, type variables, parametric data definitions, abstract-tree + tree-sum/tree-height/tree-map via it | `racket 03-generic-functions.rkt` |
| `assignments.md` | 14 tiered problems: rewrite recursion via HOFs → reimplement HOFs → abstract over trees | — |
| `answers.md` | full solutions with explanations and traces | — |
| `solutions.rkt` | every assignment problem, verified | `racket solutions.rkt` |

## Language level

All files in this unit use **ISL+** (Intermediate Student with Lambda):

```racket
#reader(lib "htdp-intermediate-lambda-reader.ss" "lang")((modname NAME) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))
```

This unlocks `map`, `filter`, `foldr`, `foldl`, and `lambda`. Note: ISL+ has **no** `display`/`printf` — the CLI proof is the value that every top-level expression prints when the file runs (empty list prints as `'()`; inexact numbers print with a `#i` prefix).

## Verification

```bash
racket 01-map-filter.rkt
racket 02-foldr.rkt
racket 03-generic-functions.rkt
racket solutions.rkt
```

All four exit 0; the printed values are the proof (each `; expect ...` comment on the final lines of each file states the expected value).

## The through-line of this unit

Hand-written recursion is the *training wheels*. This unit shows that three standard shapes — *transform every element*, *keep the ones that pass a test*, *combine all elements into one result* — are so common that the recursion itself can be written once, with the changing part passed in as a function. File 01 derives `map`/`filter`; file 02 derives `foldr`; file 03 reimplements all three from the templates and then runs the same move on **trees** with `abstract-tree`. The payoff: `tree-sum`, `tree-height`, `tree-product`, and `tree-map` all become one-liners built from a single generic function.
