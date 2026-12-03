# BSL Cheat Sheet (Beginning Student Language)

Every function below appears in a **verified** course file; run the file named next to it and watch it print. `check-expect` lines live in the files for DrRacket's test window.

## Arithmetic

| Function | Meaning | Example | Verified in |
|---|---|---|---|
| `+ - * /` | arithmetic (any # of args) | `(+ 1 2 3)` → 6 | `01-simple-data/01-numbers.rkt` |
| `sqr` | square | `(sqr 5)` → 25 | `01-simple-data/01-numbers.rkt` |
| `sqrt` | square root (exact when possible) | `(sqrt 16)` → 4 | `01-simple-data/01-numbers.rkt` |
| `expt` | exponentiation | `(expt 2 10)` → 1024 | `01-simple-data/01-numbers.rkt` |
| `abs` | absolute value | `(abs -7)` → 7 | `01-simple-data/01-numbers.rkt` |
| `min` / `max` | smallest / largest | `(max 3 1 4)` → 4 | `01-simple-data/01-numbers.rkt` |
| `quotient` | integer division | `(quotient 17 5)` → 3 | `01-simple-data/01-numbers.rkt` |
| `remainder` | left over (sign of n) | `(remainder 17 5)` → 2 | `01-simple-data/01-numbers.rkt` |
| `modulo` | left over (sign of d) | `(modulo -17 5)` → 3 | `01-simple-data/01-numbers.rkt` |
| `exact?` / `inexact?` | exactness check | `(exact? 3.0)` → #true (BSL quirk!) | `03-syntax-semantics/02-grammar.rkt` |

**BSL quirk:** decimal literals are *exact rationals* (`0.5` is `1/2`). Use `#i` prefix or `exact->inexact` for genuine floats.

## Comparison & Booleans

| Function | Meaning | Example | Verified in |
|---|---|---|---|
| `< > <= >=` | ordering | `(< 3 5)` → #true | `01-simple-data/02-booleans.rkt` |
| `=` | numeric equality ONLY | `(= 1 1.0)` → #true | `01-simple-data/02-booleans.rkt` |
| `equal?` | structural equality | `(equal? 1 #i1.0)` → #false (`(equal? 1 1.0)` → #true in BSL!) | `01-simple-data/02-booleans.rkt` |
| `and` / `or` / `not` | boolean combiners | `(and #true #false)` → #false | `01-simple-data/02-booleans.rkt` |
| `zero?` `positive?` `negative?` | number predicates | `(zero? 0)` → #true | `01-simple-data/02-booleans.rkt` |
| `even?` / `odd?` | parity | `(even? 4)` → #true | `01-simple-data/02-booleans.rkt` |
| `boolean?` `number?` `string?` `symbol?` | type predicates | `(symbol? 'x)` → #true | `02-structured-data/02-mixed-data.rkt` |

## Strings, Symbols, Characters

| Function | Meaning | Example | Verified in |
|---|---|---|---|
| `string-length` | character count | `(string-length "hi")` → 2 | `01-simple-data/05-strings-symbols-chars.rkt` |
| `string-append` | join strings | `(string-append "a" "b")` → "ab" | `01-simple-data/05-strings-symbols-chars.rkt` |
| `substring` | slice (start incl., end excl.) | `(substring "hello" 1 4)` → "ell" | `01-simple-data/05-strings-symbols-chars.rkt` |
| `string-upcase` / `string-downcase` | case | `(string-upcase "hi")` → "HI" | `01-simple-data/05-strings-symbols-chars.rkt` |
| `string=?` | string equality (not `=`) | `(string=? "a" "a")` → #true | `01-simple-data/05-strings-symbols-chars.rkt` |
| `number->string` | number → string | `(number->string 42)` → "42" | `01-simple-data/05-strings-symbols-chars.rkt` |
| `string->number` | string → number (#false if bad) | `(string->number "3.14")` → 3.14 | `01-simple-data/05-strings-symbols-chars.rkt` |
| `symbol=?` | symbol equality | `(symbol=? 'a 'a)` → #true | `01-simple-data/05-strings-symbols-chars.rkt` |
| `symbol->string` | symbol → string | `(symbol->string 'a)` → "a" | `02-structured-data/solutions.rkt` |
| `char->integer` | char → code point | `(char->integer #\A)` → 65 | `01-simple-data/05-strings-symbols-chars.rkt` |
| `integer->char` | code point → char | `(integer->char 97)` → #\a | `01-simple-data/05-strings-symbols-chars.rkt` |
| `char-upcase` / `char-downcase` | char case | `(char-upcase #\q)` → #\Q | `01-simple-data/05-strings-symbols-chars.rkt` |

## Lists

| Function | Meaning | Example | Verified in |
|---|---|---|---|
| `empty` / `'()` | the empty list | `empty` | `04-lists-recursion/01-building-lists.rkt` |
| `cons` | glue onto front | `(cons 1 empty)` | `04-lists-recursion/01-building-lists.rkt` |
| `first` | front element | `(first '(1 2 3))` → 1 | `04-lists-recursion/01-building-lists.rkt` |
| `rest` | everything except front | `(rest '(1 2 3))` | `04-lists-recursion/01-building-lists.rkt` |
| `empty?` | is it the empty list? | `(empty? '())` → #true | `04-lists-recursion/01-building-lists.rkt` |
| `cons?` | is it a non-empty list? | `(cons? '(1))` → #true | `04-lists-recursion/01-building-lists.rkt` |
| `length` | element count | `(length '(1 2 3))` → 3 | `04-lists-recursion/01-building-lists.rkt` |
| `append` | join two lists | `(append '(1) '(2 3))` | `04-lists-recursion/01-building-lists.rkt` |
| `reverse` | reverse order | `(reverse '(1 2 3))` | `04-lists-recursion/01-building-lists.rkt` |
| `member?` | contains? | `(member? 2 '(1 2 3))` → #true | `04-lists-recursion/01-building-lists.rkt` |
| `list-ref` | element by index (0-based) | `(list-ref '(10 20 30) 1)` → 20 | `04-lists-recursion/01-building-lists.rkt` |
| `list` / `'(...)` | list literal (BSL+ only) | `'(1 2 3)` | `04-lists-recursion/02-structural-recursion.rkt` |

## Structs

| Form | Generates | Example | Verified in |
|---|---|---|---|
| `define-struct NAME (f1 f2 ...)` | `make-NAME`, `NAME-f1`, `NAME-f2`, `NAME?` | `(define-struct point (x y))` | `02-structured-data/01-structs.rkt` |

## Control

| Form | Shape | Notes | Verified in |
|---|---|---|---|
| `if` | `(if <q> <then> <else>)` | exactly two branches | `01-simple-data/04-conditionals.rkt` |
| `cond` | `(cond [q a] ... [else a])` | first #true wins; `else` last | `01-simple-data/04-conditionals.rkt` |
| `local` | `(local [defs...] body)` | ISL only; scoped names | `06-abstraction/01-local.rkt` |
| `lambda` | `(lambda (x) body)` | ISL+ only; anonymous fn | `06-abstraction/02-lambda.rkt` |

## Higher-order (ISL / ISL+)

| Function | Meaning | Example | Verified in |
|---|---|---|---|
| `map` | apply f to each element | `(map sqr '(1 2 3))` | `08-hof-abstraction/01-map-filter.rkt` |
| `filter` | keep elements where pred is #true | `(filter even? '(1 2 3 4))` | `08-hof-abstraction/01-map-filter.rkt` |
| `foldr` | combine right-to-left from base | `(foldr + 0 '(1 2 3))` → 6 | `08-hof-abstraction/02-foldr.rkt` |

## Testing

| Form | Meaning | Verified in |
|---|---|---|
| `check-expect` | exact equality test (DrRacket test window) | everywhere |
| `check-within` | tolerance test for inexact results | `01-simple-data/01-numbers.rkt` |

## Language ladder

| Level | Unlocks | Where taught |
|---|---|---|
| BSL | numbers, define, cond, structs, cons lists | units 01-05 |
| BSL+ | `'(...)` list literals | `04-lists-recursion/02-structural-recursion.rkt` |
| ISL | `local`, `map`, `filter`, `foldr` | unit 06, 08 |
| ISL+ | `lambda` | unit 06 |
| ASL | `set!` (mutation) | covered in `cs136-c-learning/00-mutation-bridge/` |

## Waterloo CS 135 graded style & 2025-revised notes

- **Contract style:** This repo uses HtDP textbook type names (`Number`, `Natural`, `Boolean`, `Symbol`, `String`, `Character`, `List-of-X`, `;; fn : ...`). On Waterloo CS 135 quizzes/assignments, strictly use UW's abbreviated contract format (no space before colon, exact short type names, plus `;; Requires:` when needed):
  `;; fn: Num Nat Bool Sym Str Char Any (listof X) -> Bool`
- **2025-revised syllabus additions (L00-L23):** Recent CS 135 offerings also represent binary trees as `(list label left right)` (`mk-node`/`get-label`/`get-left`/`get-right`) without `define-struct` (L13) and cover `build-list` (L19), directed graphs & graph backtracking (L20), and randomness/simulation (L21). Check `course-plan.md` for details.
