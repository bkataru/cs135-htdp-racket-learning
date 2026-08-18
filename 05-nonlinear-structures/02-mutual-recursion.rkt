#reader(lib "htdp-beginner-reader.ss" "lang")((modname mutual-recursion) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

;; ============================================================
;; 02-mutual-recursion.rkt
;; Mutually referential data definitions: two data definitions
;; that point at each other, and the function PAIRS they demand.
;; Verified with:  racket 02-mutual-recursion.rkt
;; ============================================================

;; ------------------------------------------------------------
;; Section 1. The idea in one paragraph
;; ------------------------------------------------------------
;; So far every recursive function recursed on ONE data
;; definition.  But real data is often circular: a folder
;; contains files AND folders; a manager manages workers AND
;; managers; a forest is a list of trees.  The fix is a
;; function per data definition, where each function calls the
;; other one.  Templates still mirror the data -- there are
;; just TWO templates, and they call each other.

;; ------------------------------------------------------------
;; Section 2. Forest = List-of-BT (one-directional teamwork)
;; ------------------------------------------------------------

(define-struct node (val left right))

;; A BT is one of:
;; - empty
;; - (make-node Number BT BT)
;; (same struct as 01-binary-trees.rkt; copied so this file
;; runs standalone -- a real student file would do the same)

;; A Forest is a List-of-BT.
;; interp. a collection of trees that share no nodes

;;     1          10          100
;;    / \           \          |
;;   2   (empty)    20     (empty)
(define forest
  (list (make-node 1 (make-node 2 empty empty) empty)
        (make-node 10 empty (make-node 20 empty empty))
        (make-node 100 empty empty)))

;; tree-sum : BT -> Number
;; produces the sum of every value in t
(check-expect (tree-sum empty) 0)
(check-expect (tree-sum (make-node 5 empty empty)) 5)

(define (tree-sum t)
  (cond
    [(empty? t) 0]
    [else (+ (node-val t)
             (tree-sum (node-left t))
             (tree-sum (node-right t)))]))

;; forest-sum : Forest -> Number
;; produces the sum of every value in every tree of the forest
(check-expect (forest-sum empty) 0)
(check-expect (forest-sum forest) 133)

(define (forest-sum forest)
  (cond
    [(empty? forest) 0]
    [else (+ (tree-sum (first forest))
             (forest-sum (rest forest)))]))

;; The pattern: the forest function handles the LIST structure
;; (first/rest/empty) and delegates each element to the TREE
;; function.  The tree function never looks at the forest --
;; so this is "one-directional" teamwork: forest-sum calls
;; tree-sum, never the other way around.

;; Substitution trace for (forest-sum forest):
;;   = (+ (tree-sum (make-node 1 (make-node 2 empty empty) empty))
;;        (forest-sum (rest forest)))
;;   = (+ 3
;;        (+ (tree-sum (make-node 10 empty (make-node 20 empty empty)))
;;           (forest-sum (rest (rest forest)))))
;;   = (+ 3 (+ 30 (tree-sum (make-node 100 empty empty))))
;;   = (+ 3 (+ 30 100))
;;   = 133

;; ------------------------------------------------------------
;; Section 3. More forest functions (same delegation trick)
;; ------------------------------------------------------------

;; tree-count-leaves : BT -> Number
(check-expect (tree-count-leaves empty) 0)
(check-expect (tree-count-leaves (make-node 9 empty empty)) 1)

(define (tree-count-leaves t)
  (cond
    [(empty? t) 0]
    [(and (empty? (node-left t)) (empty? (node-right t))) 1]
    [else (+ (tree-count-leaves (node-left t))
             (tree-count-leaves (node-right t)))]))

;; forest-count-leaves : Forest -> Number
;; produces how many leaves all the trees have, added together
(check-expect (forest-count-leaves empty) 0)
(check-expect (forest-count-leaves forest) 3)

(define (forest-count-leaves forest)
  (cond
    [(empty? forest) 0]
    [else (+ (tree-count-leaves (first forest))
             (forest-count-leaves (rest forest)))]))

;; tree-height : BT -> Number
(check-expect (tree-height empty) 0)
(check-expect (tree-height (make-node 1 empty empty)) 1)

(define (tree-height t)
  (cond
    [(empty? t) 0]
    [else (+ 1 (max (tree-height (node-left t))
                    (tree-height (node-right t))))]))

;; forest-height : Forest -> Number
;; produces the height of the TALLEST tree in the forest
(check-expect (forest-height empty) 0)
(check-expect (forest-height forest) 2)

(define (forest-height forest)
  (cond
    [(empty? forest) 0]
    [else (max (tree-height (first forest))
               (forest-height (rest forest)))]))

;; NOTE the difference: forest-sum ADDS each tree's sum, but
;; forest-height takes the MAX of each tree's height.  Same
;; template, different combiner -- the combiner always matches
;; the meaning of the question being asked.

;; tree-contains? : BT Number -> Boolean
(check-expect (tree-contains? (make-node 7 empty empty) 7) #true)
(check-expect (tree-contains? (make-node 7 empty empty) 8) #false)

(define (tree-contains? t target)
  (cond
    [(empty? t) #false]
    [else (or (= (node-val t) target)
              (tree-contains? (node-left t) target)
              (tree-contains? (node-right t) target))]))

;; forest-contains? : Forest Number -> Boolean
;; produces #true if target appears in ANY tree of the forest
(check-expect (forest-contains? empty 5) #false)
(check-expect (forest-contains? forest 20) #true)
(check-expect (forest-contains? forest 42) #false)

(define (forest-contains? forest target)
  (cond
    [(empty? forest) #false]
    [else (or (tree-contains? (first forest) target)
              (forest-contains? (rest forest) target))]))

;; tree->list : BT -> List-of-numbers
(check-expect (tree->list empty) empty)
(check-expect (tree->list (make-node 4 (make-node 2 empty empty) empty))
              (list 2 4))

(define (tree->list t)
  (cond
    [(empty? t) empty]
    [else (append (tree->list (node-left t))
                  (cons (node-val t)
                        (tree->list (node-right t))))]))

;; forest->list : Forest -> List-of-numbers
;; produces every value in every tree, one tree at a time
(check-expect (forest->list empty) empty)
(check-expect (forest->list forest) (list 2 1 10 20 100))

(define (forest->list forest)
  (cond
    [(empty? forest) empty]
    [else (append (tree->list (first forest))
                  (forest->list (rest forest)))]))

;; ------------------------------------------------------------
;; Section 4. A file system (TRUE mutual recursion)
;; ------------------------------------------------------------

(define-struct file (name size))
(define-struct folder (name contents))

;; A FSItem is one of:
;; - (make-file String Number)             ; name, size in bytes
;; - (make-folder String List-of-FSItem)   ; name, contents
;;
;; A Folder is a (make-folder String List-of-FSItem).
;;
;; These definitions point at EACH OTHER: an FSItem can be a
;; folder, and a folder's contents are FSItems again.  That is
;; what "mutually referential data definitions" means, and it is
;; exactly how real operating systems model directories.

;; The template pair for this data:
;;
;; (define (fsitem-fn item)
;;   (cond
;;     [(file? item) ...]
;;     [(folder? item) (... (folder-fn (folder-contents item)))]))
;;
;; (define (folder-fn lst)
;;   (cond
;;     [(empty? lst) ...]
;;     [else (... (fsitem-fn (first lst))
;;                (folder-fn (rest lst)))]))
;;
;; Each function's shape comes from ITS OWN data definition;
;; the cross-calls are exactly where the data definitions
;; cross.

;;                  "root"
;;               /    |     \
;;         "a.txt"  "src"  "b.txt"
;;                 /  |  \
;;           "main.rkt" "lib.rkt" "img"
;;                                 |
;;                              "logo.png"
(define fs
  (make-folder "root"
    (list (make-file "a.txt" 100)
          (make-folder "src"
            (list (make-file "main.rkt" 2000)
                  (make-file "lib.rkt" 1500)
                  (make-folder "img"
                    (list (make-file "logo.png" 500)))))
          (make-file "b.txt" 50))))

;; fsitem-size : FSItem -> Number
;; produces the total bytes used by item, counting every file
;; anywhere inside it
(check-expect (fsitem-size (make-file "tiny.txt" 3)) 3)
(check-expect (fsitem-size (make-folder "empty-dir" empty)) 0)
(check-expect (fsitem-size fs) 4150)

(define (fsitem-size item)
  (cond
    [(file? item) (file-size item)]
    [(folder? item) (folder-size (folder-contents item))]))

;; folder-size : List-of-FSItem -> Number
;; produces the total size of every item in the list
(check-expect (folder-size empty) 0)
(check-expect (folder-size (list (make-file "a" 1) (make-file "b" 2))) 3)

(define (folder-size lst)
  (cond
    [(empty? lst) 0]
    [else (+ (fsitem-size (first lst))
             (folder-size (rest lst)))]))

;; Watch the recursion go around the loop on (fsitem-size fs):
;;   fsitem-size(folder "root")
;;   = folder-size(contents of "root")
;;   = (+ (fsitem-size (make-file "a.txt" 100))
;;        (folder-size (rest of contents)))
;;   = (+ 100
;;        (+ (fsitem-size (make-folder "src" ...))
;;           (folder-size (list (make-file "b.txt" 50)))))
;;   = (+ 100 (+ (folder-size (contents of "src")) 50))
;;   = (+ 100 (+ (+ 2000 (+ 1500 (folder-size (list img)))) 50))
;;   = (+ 100 (+ (+ 2000 (+ 1500 500)) 50))
;;   = 4150
;; Every step shrinks SOME structure: either the list gets
;; shorter, or the item gets shallower.  That is why this
;; terminates -- two structures, two size measures, one loop.

;; ------------------------------------------------------------
;; Section 5. More file-system functions
;; ------------------------------------------------------------

;; fsitem-count : FSItem -> Number
;; produces how many items live inside item, counting item itself
(check-expect (fsitem-count (make-file "x" 1)) 1)
(check-expect (fsitem-count fs) 8)

(define (fsitem-count item)
  (cond
    [(file? item) 1]
    [(folder? item) (+ 1 (folder-count (folder-contents item)))]))

;; folder-count : List-of-FSItem -> Number
(check-expect (folder-count empty) 0)
(check-expect (folder-count (list (make-file "x" 1))) 1)

(define (folder-count lst)
  (cond
    [(empty? lst) 0]
    [else (+ (fsitem-count (first lst))
             (folder-count (rest lst)))]))

;; fsitem-contains-name? : FSItem String -> Boolean
;; produces #true if something named target lives anywhere
;; inside item, including item itself
(check-expect (fsitem-contains-name? fs "logo.png") #true)
(check-expect (fsitem-contains-name? fs "src") #true)
(check-expect (fsitem-contains-name? fs "secret.txt") #false)

(define (fsitem-contains-name? item target)
  (cond
    [(file? item) (string=? (file-name item) target)]
    [(folder? item)
     (or (string=? (folder-name item) target)
         (folder-contains-name? (folder-contents item) target))]))

;; folder-contains-name? : List-of-FSItem String -> Boolean
(check-expect (folder-contains-name? empty "x") #false)
(check-expect (folder-contains-name? (list (make-file "x" 1) (make-file "y" 2)) "y")
              #true)

(define (folder-contains-name? lst target)
  (cond
    [(empty? lst) #false]
    [else (or (fsitem-contains-name? (first lst) target)
              (folder-contains-name? (rest lst) target))]))

;; ------------------------------------------------------------
;; Section 6. The org chart (count-employees classic)
;; ------------------------------------------------------------

(define-struct worker (name salary))
(define-struct manager (name reports))

;; An Employee is one of:
;; - (make-worker String Number)             ; name, salary
;; - (make-manager String List-of-Employee)  ; name, direct reports
;;
;; A List-of-Employee is one of:
;; - empty
;; - (cons Employee List-of-Employee)
;;
;; Same mutual shape as the file system: an Employee can hold a
;; List-of-Employee, whose elements are Employees again.

;;                "CEO"
;;             /   |    \
;;        "CTO"  "CFO"  "COO"
;;        /   \           |
;;   "DevLead" "QA"     "Ops"
;;    /     \
;; "Alice" "Bob"
(define org
  (make-manager "CEO"
    (list (make-manager "CTO"
            (list (make-manager "DevLead"
                    (list (make-worker "Alice" 90000)
                          (make-worker "Bob" 85000)))
                  (make-worker "QA" 70000)))
          (make-worker "CFO" 95000)
          (make-manager "COO"
            (list (make-worker "Ops" 60000))))))

;; count-employees : Employee -> Number
;; produces the number of people under emp, including emp themself
(check-expect (count-employees (make-worker "solo" 1)) 1)
(check-expect (count-employees (make-manager "lonely" empty)) 1)
(check-expect (count-employees org) 9)

(define (count-employees emp)
  (cond
    [(worker? emp) 1]
    [(manager? emp) (+ 1 (count-employees-in-list (manager-reports emp)))]))

;; count-employees-in-list : List-of-Employee -> Number
;; produces how many people are in the whole list of employees
(check-expect (count-employees-in-list empty) 0)
(check-expect (count-employees-in-list (list (make-worker "a" 1) (make-worker "b" 2)))
              2)

(define (count-employees-in-list lst)
  (cond
    [(empty? lst) 0]
    [else (+ (count-employees (first lst))
             (count-employees-in-list (rest lst)))]))

;; Substitution trace of the loop on the CTO subtree:
;;   (count-employees (make-manager "CTO" (list DevLead QA)))
;;   = (+ 1 (count-employees-in-list (list DevLead QA)))
;;   = (+ 1 (+ (count-employees DevLead)
;;             (count-employees-in-list (list QA))))
;;   = (+ 1 (+ (+ 1 (count-employees-in-list (list Alice Bob)))
;;             (+ 1 (count-employees-in-list (list QA)))))
;;   = (+ 1 (+ (+ 1 (+ 1 1)) (+ 1 1)))          ; 3 + 2
;;   = 6                                        ; CTO + DevLead + Alice + Bob + QA
;; The two functions take turns reducing -- exactly like the
;; two data definitions take turns containing each other.

;; ------------------------------------------------------------
;; Section 7. Two more org-chart functions (same pair pattern)
;; ------------------------------------------------------------

;; count-workers : Employee -> Number
;; produces how many WORKERS are under emp (managers do not count)
(check-expect (count-workers (make-worker "solo" 1)) 1)
(check-expect (count-workers org) 5)

(define (count-workers emp)
  (cond
    [(worker? emp) 1]
    [(manager? emp) (count-workers-in-list (manager-reports emp))]))

;; count-workers-in-list : List-of-Employee -> Number
(check-expect (count-workers-in-list empty) 0)
(check-expect (count-workers-in-list (list (make-worker "a" 1) (make-worker "b" 2)))
              2)

(define (count-workers-in-list lst)
  (cond
    [(empty? lst) 0]
    [else (+ (count-workers (first lst))
             (count-workers-in-list (rest lst)))]))

;; total-salary : Employee -> Number
;; produces the sum of all worker salaries under emp (managers
;; have no salary field in this data definition)
(check-expect (total-salary (make-worker "solo" 1)) 1)
(check-expect (total-salary org) 400000)

(define (total-salary emp)
  (cond
    [(worker? emp) (worker-salary emp)]
    [(manager? emp) (total-salary-in-list (manager-reports emp))]))

;; total-salary-in-list : List-of-Employee -> Number
(check-expect (total-salary-in-list empty) 0)
(check-expect (total-salary-in-list (list (make-worker "a" 1) (make-worker "b" 2)))
              3)

(define (total-salary-in-list lst)
  (cond
    [(empty? lst) 0]
    [else (+ (total-salary (first lst))
             (total-salary-in-list (rest lst)))]))

;; ------------------------------------------------------------
;; Section 8. CLI proof -- printed values are the evidence
;; ------------------------------------------------------------

(forest-sum forest)
(forest-count-leaves forest)
(forest-height forest)
(forest-contains? forest 20)
(forest-contains? forest 42)
(forest->list forest)
(fsitem-size fs)
(fsitem-count fs)
(fsitem-contains-name? fs "logo.png")
(fsitem-contains-name? fs "src")
(fsitem-contains-name? fs "secret.txt")
(count-employees org)
(count-workers org)
(total-salary org)
