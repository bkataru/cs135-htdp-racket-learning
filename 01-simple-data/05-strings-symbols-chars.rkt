#reader(lib "htdp-beginner-reader.ss" "lang")((modname sd-strings) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; =========================================================
;; 05-strings-symbols-chars.rkt: Strings, Symbols, Characters
;; Pair with 05-strings-symbols-chars.md.
;; Run:  racket 05-strings-symbols-chars.rkt
;; =========================================================

;; ---------------------------------------------------------
;; Section 1: strings, text as data
;; ---------------------------------------------------------
;; A string is a sequence of characters in double quotes: "hello".
;; Strings are data, first-class values, like numbers.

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

;; substring is (substring s start end): start included, end excluded.
;;   indices:  h e l l o   w o r l d
;;             0 1 2 3 4 5 6 7 8 9 10
;;   (substring "hello world" 0 5) grabs indices 0,1,2,3,4  => "hello"

;; comparing strings: use string=?, NOT =
(string=? "abc" "abc")           ; => #true
(string=? "abc" "abd")           ; => #false
(string=? "abc" "ABC")           ; => #false   case matters
(string<? "apple" "banana")      ; => #true    alphabetical order
(string<? "banana" "apple")      ; => #false

;; ---------------------------------------------------------
;; Section 2: converting numbers and strings
;; ---------------------------------------------------------

(number->string 42)              ; => "42"     number -> string
(number->string 3.14)            ; => "157/50" ! 3.14 is the exact rational
                                 ;   157/50, and number->string shows the
                                 ;   exact fraction, not a decimal
(string->number "3.14")          ; => 3.14     string -> number
(string->number "42")            ; => 42
(string->number "abc")           ; => #false   FAILURE is #false!
(string->number "")              ; => #false

;; THE gotcha: (string->number "0") is 0, and a cond question that
;; evaluates to 0 is an ERROR in BSL, not "false-ish":
;;   (cond [(string->number "0") "number"] [else "not"])
;; crashes with "cond: question result is not true or false: 0".
;; Guard with number? so the question is always a real Boolean:
(number? (string->number "42"))  ; => #true
(number? (string->number "abc")) ; => #false
(number? (string->number "0"))   ; => #true    even "0" is a number

;; ---------------------------------------------------------
;; Section 3: symbols as tags, not text
;; ---------------------------------------------------------
;; A symbol ('apple) is an atomic tag. It is NOT a string.

'apple                           ; a symbol (like an enum tag)
(symbol=? 'apple 'apple)         ; => #true
(symbol=? 'apple 'banana)        ; => #false
(symbol=? 'north 'north)         ; => #true

;; Symbols vs strings: same "letters", different types:
(symbol? 'apple)                 ; => #true
(string? 'apple)                 ; => #false
(string? "apple")                ; => #true
(symbol? "apple")                ; => #false
;; (symbol=? 'apple "apple")     ; ERROR: symbol=? needs symbols
;; (string=? 'apple "apple")     ; ERROR: string=? needs strings

;; ---------------------------------------------------------
;; Section 4: characters (single letters with a #\ prefix)
;; ---------------------------------------------------------

#\a                             ; a character literal
#\A
#\5
#\space                         ; the space character

(char->integer #\a)             ; => 97     ASCII/Unicode code point
(char->integer #\A)             ; => 65
(char->integer #\0)             ; => 48
(integer->char 97)              ; => #\a    the inverse
(integer->char 65)              ; => #\A

(char-upcase #\q)               ; => #\Q
(char-downcase #\Q)             ; => #\q
(char-numeric? #\5)             ; => #true
(char-numeric? #\a)             ; => #false
(char-alphabetic? #\a)          ; => #true
(char-alphabetic? #\9)          ; => #false

;; Round trip: char -> integer -> char gets you back where you started:
(= (char->integer (integer->char 65)) 65)   ; => #true

;; ---------------------------------------------------------
;; Section 5: string functions (design recipe applied)
;; ---------------------------------------------------------

;; initials : String String -> String
;; produces the initials of a first and last name
;; Examples: (initials "Aaron" "Turner") => "AT"
(define (initials first last)
  (string-append (substring first 0 1) (substring last 0 1)))
(initials "Aaron" "Turner")     ; => "AT"
(initials "Grace" "Hopper")     ; => "GH"

;; shout : String -> String
;; produces the input with "!!!" appended
;; Examples: (shout "help") => "help!!!"
(define (shout s)
  (string-append s "!!!"))
(shout "help")                  ; => "help!!!"
(shout "no")                    ; => "no!!!"

;; abbreviate-month : String -> String
;; produces the first three characters of a month name
;; Examples: (abbreviate-month "January") => "Jan"
(define (abbreviate-month m)
  (substring m 0 3))
(abbreviate-month "January")    ; => "Jan"
(abbreviate-month "September")  ; => "Sep"

;; first-and-last-char-same? : String -> Boolean
;; produces #true if the first and last characters of s are equal
;; Examples: (first-and-last-char-same? "radar") => #true
(define (first-and-last-char-same? s)
  (string=? (substring s 0 1) (substring s (- (string-length s) 1))))
(first-and-last-char-same? "radar")   ; => #true
(first-and-last-char-same? "hello")   ; => #false
(first-and-last-char-same? "abba")    ; => #true

;; numeric-string? : String -> Boolean
;; produces #true if s can be parsed as a number
;; Examples: (numeric-string? "42") => #true, (numeric-string? "abc") => #false
(define (numeric-string? s)
  (number? (string->number s)))
(numeric-string? "42")          ; => #true
(numeric-string? "3.14")        ; => #true
(numeric-string? "abc")         ; => #false
(numeric-string? "0")           ; => #true   (number? turns Number|#false into Boolean)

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

;; caesar-shift-char : Character Number -> Character
;; produces the uppercase letter ch shifted n positions, wrapping Z->A
;; Examples: (caesar-shift-char #\A 3) => #\D
(define (caesar-shift-char ch n)
  (integer->char
   (+ (modulo (+ (- (char->integer ch) 65) n) 26) 65)))
(caesar-shift-char #\A 3)       ; => #\D
(caesar-shift-char #\Z 1)       ; => #\A    wraps around
(caesar-shift-char #\C 2)       ; => #\E

;; ---------------------------------------------------------
;; Section 6: tests
;; ---------------------------------------------------------
(check-expect (string-length "hello") 5)
(check-expect (string-append "foo" "bar") "foobar")
(check-expect (substring "hello world" 0 5) "hello")
(check-expect (string=? "abc" "abc") #true)
(check-expect (string=? "abc" "ABC") #false)
(check-expect (string<? "apple" "banana") #true)
(check-expect (number->string 42) "42")
(check-expect (string->number "42") 42)
(check-expect (initials "Aaron" "Turner") "AT")
(check-expect (initials "Grace" "Hopper") "GH")
(check-expect (shout "help") "help!!!")
(check-expect (abbreviate-month "January") "Jan")
(check-expect (first-and-last-char-same? "radar") #true)
(check-expect (first-and-last-char-same? "hello") #false)
(check-expect (numeric-string? "42") #true)
(check-expect (numeric-string? "abc") #false)
(check-expect (numeric-string? "0") #true)
(check-expect (describe-char #\a) "letter")
(check-expect (describe-char #\9) "digit")
(check-expect (describe-char #\space) "other")
(check-expect (grade-letter->gpa "A") 4.0)
(check-expect (grade-letter->gpa "F") 0.0)
(check-expect (caesar-shift-char #\A 3) #\D)
(check-expect (caesar-shift-char #\Z 1) #\A)
(check-expect (char->integer #\a) 97)
(check-expect (integer->char 65) #\A)
(check-expect (char-upcase #\q) #\Q)

;; ---------------------------------------------------------
;; Section 7: CLI proof
;; ---------------------------------------------------------
(string-length "hello")                 ; expect 5
(string-append "Rack" "et")             ; expect "Racket"
(substring "hello world" 6 11)          ; expect "world"
(string=? "abc" "abc")                  ; expect #true
(string=? "abc" "ABC")                  ; expect #false
(number->string 42)                     ; expect "42"
(string->number "3.14")                 ; expect 3.14
(string->number "abc")                  ; expect #false
(symbol=? 'apple 'apple)                ; expect #true
(char->integer #\A)                     ; expect 65
(integer->char 97)                      ; expect #\a
(char-numeric? #\5)                     ; expect #true
(initials "Aaron" "Turner")             ; expect "AT"
(shout "no")                            ; expect "no!!!"
(abbreviate-month "September")          ; expect "Sep"
(first-and-last-char-same? "radar")     ; expect #true
(first-and-last-char-same? "hello")     ; expect #false
(numeric-string? "42")                  ; expect #true
(numeric-string? "abc")                 ; expect #false
(describe-char #\a)                     ; expect "letter"
(describe-char #\9)                     ; expect "digit"
(grade-letter->gpa "B")                 ; expect 3
(grade-letter->gpa "a")                 ; expect 0
(caesar-shift-char #\A 3)               ; expect #\D
(caesar-shift-char #\Z 1)               ; expect #\A
