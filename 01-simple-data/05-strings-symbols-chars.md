# 05. Strings, Symbols, and Characters: Text as Data

**File:** `05-strings-symbols-chars.md` · **Code:** `05-strings-symbols-chars.rkt`
(verified: `racket 05-strings-symbols-chars.rkt`, EXIT:0)

Numbers are measured; booleans are answered; but a huge amount of real
programming is about **text**: names, messages, file contents, user input.
This lesson covers Racket's three text-adjacent data types, and they are
deliberately three, not one: **strings** (text you manipulate), **symbols**
(labels you compare), and **characters** (single letters with numeric codes).
Knowing which is which, and refusing to mix them up, is a surprisingly
large part of writing correct BSL programs.

---

## Learning goals

By the end of this lesson you will be able to:

1. Manipulate strings: `string-length`, `string-append`, `substring`,
   `string-upcase`/`string-downcase`.
2. Compare strings correctly with `string=?` and `string<?`, and explain
   why `=` doesn't work.
3. Convert between numbers and strings (`number->string`,
   `string->number`) and handle `string->number`'s `#false` failure safely.
4. Distinguish symbols (`'apple`) from strings (`"apple"`) and compare
   symbols with `symbol=?`.
5. Use characters (`#\a`) with `char->integer` / `integer->char`, and the
   character predicates.
6. Apply the design recipe to string, symbol, and character functions.

---

## 1. Strings: text you can manipulate

A **string** is a sequence of characters written in double quotes. Strings
are first-class data: you can measure them, join them, and slice them.

```racket
"hello"                          ; a string
(string-length "hello")          ; => 5      how many characters
(string-length "")               ; => 0      the empty string
(string-append "foo" "bar")      ; => "foobar"
(string-append "a" "b" "c")      ; => "abc"  any number of arguments
(string-append "Rack" "et")      ; => "Racket"
(substring "hello world" 0 5)    ; => "hello"
(substring "hello world" 6 11)   ; => "world"
(string-upcase "shout")          ; => "SHOUT"
(string-downcase "SHOUT")        ; => "shout"
```

The `substring` shape is the one real trap:

```racket
;; substring is (substring s start end): start included, end excluded.
;;   indices:  h e l l o   w o r l d
;;             0 1 2 3 4 5 6 7 8 9 10
;;   (substring "hello world" 0 5) grabs indices 0,1,2,3,4  => "hello"
```

**Start included, end excluded.** `(substring s 0 5)` gives you characters at
positions 0, 1, 2, 3, 4; five characters, not six. This "half-open" range
convention is the same one you'll see in nearly every programming language
(and later, in Racket's own list functions). The payoff: `(substring s 0 n)`
always has exactly `n` characters, and adjacent slices never overlap or gap:
`(substring s 0 5)` followed by `(substring s 5 11)` covers the whole string.

### Comparing strings: `string=?`, not `=`

```racket
;; comparing strings: use string=?, NOT =
(string=? "abc" "abc")           ; => #true
(string=? "abc" "abd")           ; => #false
(string=? "abc" "ABC")           ; => #false   case matters
(string<? "apple" "banana")      ; => #true    alphabetical order
(string<? "banana" "apple")      ; => #false
```

`string=?` is the *specialized* string equality; it's to strings what `=`
is to numbers, and what you should use instead of `equal?` when you know the
inputs are strings (it reads better and errors on wrong types). `string<?`
is alphabetical order, and yes, `"abc"` vs `"ABC"` is `#false`: uppercase
and lowercase are different characters, so the strings are different.

| Operator | Means | Like |
|---|---|---|
| `(string=? a b)` | same text, exactly (case matters) | `=` for numbers |
| `(string<? a b)` | a comes before b alphabetically | `<` for numbers |
| `(string-length s)` | how many characters | none |
| `(string-append a b ...)` | join strings | `+` for strings |
| `(substring s i j)` | characters i..j−1 | none |

---

## 2. Converting numbers and strings

Two functions bridge the number world and the string world, which you
need the moment you want to print a computed value inside a message.

```racket
(number->string 42)              ; => "42"     number -> string
(number->string 3.14)            ; => "157/50" ! 3.14 is the exact rational
                                 ;   157/50, and number->string shows the
                                 ;   exact fraction, not a decimal
(string->number "3.14")          ; => 3.14     string -> number
(string->number "42")            ; => 42
(string->number "abc")           ; => #false   FAILURE is #false!
(string->number "")              ; => #false
```

Two things to notice:

1. **`(number->string 3.14)` gives `"157/50"`, not `"3.14"`.** Remember
   lesson 01: in BSL, `3.14` is the exact rational `157/50`. `number->string`
   prints the *exact* value, so you get the fraction. (If you want the
   decimal string, convert first: `(number->string (exact->inexact 3.14))`
   → `"3.14"`.)
2. **`string->number` reports failure with `#false`.** Parse `"abc"` as a
   number and there's nothing sensible to produce, so BSL produces `#false`.
   That's useful, and also the source of a classic bug:

```racket
;; THE gotcha: (string->number "0") is 0, and a cond question that
;; evaluates to 0 is an ERROR in BSL, not "false-ish":
;;   (cond [(string->number "0") "number"] [else "not"])
;; crashes with "cond: question result is not true or false: 0".
;; Guard with number? so the question is always a real Boolean:
(number? (string->number "42"))  ; => #true
(number? (string->number "abc")) ; => #false
(number? (string->number "0"))   ; => #true    even "0" is a number
```

The problem: `"0"` parses fine, to the number `0`, whereas `"abc"` produces
`#false`. In BSL, `cond` requires every question to evaluate to `#true` or
`#false`, so plugging `(string->number s)` directly into `cond` crashes on
`"0"` (`question result is not true or false: 0`). The fix is `number?`
(or `(not (boolean? ...))`): "did the parse succeed and give us a real
number?" We'll use exactly this in `numeric-string?` in Section 5.

---

## 3. Symbols: tags, not text

You met symbols in lesson 04 (`'positive`, `'red`). Here's the full picture:

```racket
'apple                           ; a symbol (like an enum tag)
(symbol=? 'apple 'apple)         ; => #true
(symbol=? 'apple 'banana)        ; => #false
(symbol=? 'north 'north)         ; => #true
```

A **symbol** is an atomic label. `'apple` doesn't contain the letters
a-p-p-l-e the way a string does; it *is* a single indivisible tag that
happens to be spelled "apple". You can't take its first character, you can't
append to it; you can only compare it and pass it around. That's exactly what
you want from an enum: `'north`, `'red`, `'positive`, values that mean
"this case, not that case".

### Symbols vs strings: same letters, different types

The most common beginner confusion in this whole lesson:

```racket
;; Symbols vs strings: same "letters", different types:
(symbol? 'apple)                 ; => #true
(string? 'apple)                 ; => #false
(string? "apple")                ; => #true
(symbol? "apple")                ; => #false
;; (symbol=? 'apple "apple")     ; ERROR: symbol=? needs symbols
;; (string=? 'apple "apple")     ; ERROR: string=? needs strings
```

| | `'apple` (symbol) | `"apple"` (string) |
|---|---|---|
| Written with | leading quote | double quotes |
| Is | an atomic tag | a sequence of characters |
| Compare with | `symbol=?` | `string=?` |
| Manipulate? | no, compare only | yes: length, append, substring |
| Typical use | enum tags, cases | text, messages, names |

Rule: **if you manipulate it, it's a string; if you only compare it, it's a
symbol.** Mixing them up is a type error; `(symbol=? 'apple "apple")`
refuses to run, which is BSL telling you the data model is wrong, not the
parentheses.

---

## 4. Characters: single letters with numbers underneath

A **character** is one letter, digit, or symbol, written with `#\`:

```racket
#\a                             ; a character literal
#\A
#\5
#\space                         ; the space character
```

Underneath every character is a number, its Unicode code point (ASCII for
the basic letters). The conversion pair is `char->integer` and
`integer->char`:

```racket
(char->integer #\a)             ; => 97     ASCII/Unicode code point
(char->integer #\A)             ; => 65
(char->integer #\0)             ; => 48
(integer->char 97)              ; => #\a    the inverse
(integer->char 65)              ; => #\A
```

```racket
(char-upcase #\q)               ; => #\Q
(char-downcase #\Q)             ; => #\q
(char-numeric? #\5)             ; => #true
(char-numeric? #\a)             ; => #false
(char-alphabetic? #\a)          ; => #true
(char-alphabetic? #\9)          ; => #false
```

And the round trip is exact; converting there and back lands you on the
same character:

```racket
;; Round trip: char -> integer -> char gets you back where you started:
(= (char->integer (integer->char 65)) 65)   ; => #true
```

Why would you ever convert a character to a number? Because it unlocks
*arithmetic on letters*: shifting `#\A` forward three positions to get
`#\D`, which is the entire trick behind ciphers (see `caesar-shift-char` in
Section 5) and all sorting/encoding logic. `char->integer`/`integer->char`
are the bridge that makes letters computable.

---

## 5. Worked examples (design recipe applied to text)

### Example 1: `initials`

**Problem:** Given a first and last name, produce the initials (e.g.
"Aaron Turner" → "AT").

```racket
;; initials : String String -> String
;; produces the initials of a first and last name
;; Examples: (initials "Aaron" "Turner") => "AT"
(define (initials first last)
  (string-append (substring first 0 1) (substring last 0 1)))
(initials "Aaron" "Turner")     ; => "AT"
(initials "Grace" "Hopper")     ; => "GH"
```

**Recipe notes:** data is two Strings, output a String. The template is
"combine pieces of the inputs". `(substring first 0 1)` grabs the first
character of the first name; `string-append` joins the two single-char
strings. Output: `"AT"`.

### Example 2: `shout`

**Problem:** Given a string, produce it with `"!!!"` appended.

```racket
;; shout : String -> String
;; produces the input with "!!!" appended
;; Examples: (shout "help") => "help!!!"
(define (shout s)
  (string-append s "!!!"))
(shout "help")                  ; => "help!!!"
(shout "no")                    ; => "no!!!"
```

Output: `"no!!!"`. Notice `string-append` takes the original string and the
literal; the literal is data too, not magic.

### Example 3: `abbreviate-month`

**Problem:** Given a full month name, produce its first three characters.

```racket
;; abbreviate-month : String -> String
;; produces the first three characters of a month name
;; Examples: (abbreviate-month "January") => "Jan"
(define (abbreviate-month m)
  (substring m 0 3))
(abbreviate-month "January")    ; => "Jan"
(abbreviate-month "September")  ; => "Sep"
```

Output: `"Sep"`. This is the half-open range paying off: `(substring m 0 3)`
is exactly the first 3 characters, by construction.

### Example 4: `first-and-last-char-same?`

**Problem:** Given a string, answer: are its first and last characters the
same? (Palindromes like `"radar"` and `"abba"` → `#true`.)

```racket
;; first-and-last-char-same? : String -> Boolean
;; produces #true if the first and last characters of s are equal
;; Examples: (first-and-last-char-same? "radar") => #true
(define (first-and-last-char-same? s)
  (string=? (substring s 0 1) (substring s (- (string-length s) 1))))
(first-and-last-char-same? "radar")   ; => #true
(first-and-last-char-same? "hello")   ; => #false
(first-and-last-char-same? "abba")    ; => #true
```

**Recipe notes:** data is a String, output a Boolean, so this is a
predicate. The last character lives at index `(string-length s) − 1` (indices
run 0 to length−1); `(substring s 0 1)` is the first. Compare the two
one-character strings with `string=?`. Output: `(first-and-last-char-same?
"radar")` → `#true`.

### Example 5: `numeric-string?`

**Problem:** Given a string, answer: does it parse as a number?

```racket
;; numeric-string? : String -> Boolean
;; produces #true if s can be parsed as a number
;; Examples: (numeric-string? "42") => #true, (numeric-string? "abc") => #false
(define (numeric-string? s)
  (number? (string->number s)))
(numeric-string? "42")          ; => #true
(numeric-string? "3.14")        ; => #true
(numeric-string? "abc")         ; => #false
(numeric-string? "0")           ; => #true   (number? turns Number|#false into Boolean)
```

**Why not just `(string->number s)` as the answer?** Because the *answer*
must be a Boolean, and `(string->number "0")` returns `0` (a Number, not a
Boolean; using it directly as a `cond` question crashes BSL). Wrapping
the result in `number?` (equivalently `(not (boolean? ...))`, since failure
returns the only Boolean `#false`) converts `Number | #false` cleanly into
`#true | #false`. This is the Section 2 gotcha, turned into a safe predicate.

### Example 6: `describe-char` and `grade-letter->gpa` (tags everywhere)

Two short ones showing `cond` on text data:

```racket
;; describe-char : Character -> String
;; produces "letter", "digit", or "other" for a character
;; Examples: (describe-char #\a) => "letter", (describe-char #\9) => "digit"
(define (describe-char ch)
  (cond
    [(char-alphabetic? ch) "letter"]
    [(char-numeric? ch) "digit"]
    [else "other"]))
(describe-char #\a)             ; => "letter"
(describe-char #\9)             ; => "digit"
(describe-char #\space)         ; => "other"
```

```racket
;; grade-letter->gpa : String -> Number
;; produces the GPA points for a letter grade; anything else is 0.0
;; Examples: (grade-letter->gpa "A") => 4.0, (grade-letter->gpa "C") => 2.0
(define (grade-letter->gpa g)
  (cond
    [(string=? g "A") 4.0]
    [(string=? g "B") 3.0]
    [(string=? g "C") 2.0]
    [(string=? g "D") 1.0]
    [else 0.0]))
(grade-letter->gpa "A")         ; => 4
(grade-letter->gpa "B")         ; => 3
(grade-letter->gpa "F")         ; => 0
(grade-letter->gpa "a")         ; => 0     (case matters!)
```

Two lesson-04 patterns showing up with text: ordered questions with `cond`,
and `else` as the catch-all. Note `"a"` → `0` (and `4.0` prints as `4` in
BSL because decimal literals are exact integers/rationals!): string comparison is
case-sensitive, so a lowercase `"a"` is *not* an `"A"`; it falls through to
`else`. If you want case-insensitive matching, that's a design decision you
make explicitly (e.g. via `string-upcase` first).

### Example 7: `caesar-shift-char` (challenge: arithmetic on letters)

**Problem:** Given an uppercase letter and a shift amount, produce the letter
`n` positions later in the alphabet, wrapping `Z → A`.

```racket
;; caesar-shift-char : Character Number -> Character
;; produces the uppercase letter ch shifted n positions, wrapping Z->A
;; Examples: (caesar-shift-char #\A 3) => #\D
(define (caesar-shift-char ch n)
  (integer->char
   (+ (modulo (+ (- (char->integer ch) 65) n) 26) 65)))
(caesar-shift-char #\A 3)       ; => #\D
(caesar-shift-char #\Z 1)       ; => #\A    wraps around
(caesar-shift-char #\C 2)       ; => #\E
```

**How to read it:** `(char->integer ch)` gives 65 to 90 for A to Z. Subtract 65 to
get a 0 to 25 position, add the shift `n`, take `modulo 26` so it wraps, add 65
back, convert to a character. The `modulo` is doing the "Z → A" wrap: at
position 25 with shift 1, `(modulo 26 26)` = 0 → `#\A`. This is the classic
Caesar cipher, one of the oldest encryption schemes in history, and your
first real "arithmetic on text."

---

## 6. Gotchas

1. **`substring` is start-included, end-excluded.** `(substring s 0 5)` is 5
   characters (indices 0 to 4). Off-by-one errors here are the most common
   string bug in the universe.
2. **`=` does not work on strings.** `(= "a" "a")` is an error. Use
   `string=?` (strings), `symbol=?` (symbols), `equal?` (anything).
3. **`'apple` is not `"apple"`.** Symbols aren't strings. `(symbol=? 'a "a")`
   errors, and the fix is a data-model decision, not a cast.
4. **`(string->number "abc")` is `#false`, and `(string->number "0")` is
   `0`.** Never pass the parse result straight into `cond` (non-Booleans
   error in BSL!); convert it with `number?` (see `numeric-string?`).
5. **`(number->string 3.14)` is `"157/50"`.** BSL's exact rationals show up
   here too. Convert with `exact->inexact` first if you need a decimal
   string.
6. **Case matters everywhere.** `string=?` distinguishes `"A"` from `"a"`;
   `(grade-letter->gpa "a")` is `0.0`, not `4.0`.
7. **`string<?` is alphabetical, but case-sensitive** and uses Unicode code
   points; don't assume "A" and "a" sort adjacently. For this course,
   compare strings that are already normalized (all same case).

---

## Why this matters

Text handling is everywhere: form validation (`numeric-string?`), display
formatting (`number->string` inside messages), name processing (`initials`),
cryptography (`caesar-shift-char`), and later units (a preview) will model
documents, code, and messages as strings and symbols. More importantly, this
lesson completes your "data types" toolkit: numbers, booleans, strings,
symbols, characters. Every function from here on is a `cond` over *which
type or case* its input is, and symbols are how BSL represents "case". The
discipline of choosing the right type (tag vs text vs letter) is a large
fraction of what it means to design data well, which is step 1 of the
design recipe, forever.

## Fun hook

The Caesar cipher you just built is the same algorithm Julius Caesar used to
communicate with his generals, shifting each letter three positions. Your
`(caesar-shift-char #\A 3)` → `#\D` is literally the encryption step.
Caesar's shift is trivially breakable today (that's why your bank doesn't use
it), but it was state-of-the-art military crypto for centuries, and its
descendant, modular arithmetic on character codes, is the foundation of
everything from ISBN checksums to the error-detection codes in your hard
drive. Also: `char->integer` is why computers can sort text at all: "apple"
comes before "banana" *because* `(char->integer #\a)` is less than
`(char->integer #\b)`. The alphabet is just numbers wearing costumes.

---

## Practice pointers

- Re-run `05-strings-symbols-chars.rkt` and match the output, and *notice*
  the `"157/50"` line; that's exact-rational behavior, not a bug.
- Drill: for each of `"hello"`, `"radar"`, `"Sep"`, answer by hand:
  what is its length, what are its first/last characters, what is
  `(substring s 0 3)`?
- Before the assignments: write `numeric-string?` from memory (the
  `number?` guard included), and hand-trace `(caesar-shift-char #\Z 1)`.
- Then tackle problems 5.1 to 5.7 in `assignments.md`, including the
  `initials` with a middle name and the full `caesar` string version.
