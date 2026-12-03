#lang racket

(require ;string-tools
         rackunit
         rackunit/text-ui)

(define (full-input) (string-trim (file->string "input.txt")))

(define (xy->index x y width)
  (+ x (* width y)))

(struct matrix [contents width height] #:transparent) ; flat list representing a 2d array
(define (make-matrix l w h) (matrix (list->vector l) w h))
(define (matrix-xy m x y)
  (cond
    [(>= x (matrix-width m))  #f]
    [(>= y (matrix-height m)) #f]
    [#t
     (vector-ref (matrix-contents m) (+ x (* (matrix-width m) y)))]))
(define (matrix-rest-of-row m x y)
  (define start (xy->index (+ x 1) y (matrix-width m)))
  (define end (xy->index (matrix-width m) y (matrix-width m)))
  (vector-take (vector-drop (matrix-contents m) start) (- end start)))

(define (strip-newlines s) (string-replace s "\n" "" #:all? #t))

(define (vector-all-indices v elem)
  (for/list ([item (in-vector v)]
             [i (in-naturals)]
             #:when (equal? item elem))
    i))

(define (solve-part1 input)
  #; (displayln (~a "\n" input))
  (define input-width (string-index input #\newline))
  (define input-height (+ 1 (string-count input #\newline)))
  (define m (make-matrix (string->list (strip-newlines input)) input-width input-height))
  #; (displayln (~a "width = " input-width " ... height = " input-height))
  ; Found Squares starts at 0
  ; for each row in the matrix...
  ; ...if it's the last row in the matrix, return Found Squares count
  ; ...else get the positions of each # char.
  ;    for each # char in each row,
  ;    ...if it's the last # char in the row, move to next row
  ;    ...else find the distance between starting # and found #
  ;       look at chars at (x,y+distance) and (x+distance,y+distance)
  ;       ...if both are # chars increment the Found Squares count
  (for*/sum {[y (in-range input-height)]
             [x (in-range (- input-width 1))] }
    (let {[current-char (matrix-xy m x y)]}
      (if (eq? #\# current-char)
          (let* {[row-remainder (matrix-rest-of-row m x y)]
            [all-#-positions (vector-all-indices row-remainder #\#)]
            [all-#-distances (map ((curry +) 1) all-#-positions)]}
            #; (displayln (~a "x=" x " y=" y " -> " current-char " —— " row-remainder " … " all-#-distances))
            (for/sum {[distance-to-# all-#-distances]}
              #; (displayln "lookin for matching corners...")
              (if (and (eq? #\# (matrix-xy m x                   (+ distance-to-# y)))
                       (eq? #\# (matrix-xy m (+ distance-to-# x) (+ distance-to-# y))))
                  1
                  0))
            )
          0)            )

    )
  )

(define (solve-part2 input)
  'bar)

(define sample1 #<<EOF
#...#
.....
.....
.....
#...#
EOF
)

(define sample2 #<<EOF
.#..#
.....
.....
.#..#
.....
EOF
)

(define sample3 #<<EOF
.....
.....
.##..
.##..
.....
EOF
)

(define sample4 #<<EOF
#.###
.##.#
##.##
.#.#.
.##.#
EOF
)

(define sample5 #<<EOF
#..#
.##.
.##.
#..#
EOF
)

(define sample6 #<<EOF
#...#
.....
..#.#
.....
#.#.#
EOF
)

(define sample7 #<<EOF
#...#..
.......
..#...#
.......
#...#..
.......
..#...#
EOF
)

(define sample8 #<<EOF
.##..
.##.#
.....
#.##.
..##.
EOF
)

(define sample9 #<<EOF
#.#.#
.....
#.#.#
.....
#.#.#
EOF
)

(define sample10 #<<EOF
#####
#####
#####
#####
#####
EOF
)

(run-tests
  (test-suite "2026 day 03"
    (test-suite "part1"
      (test-case "sample1" (check-equal? (solve-part1 sample1) 1))
      (test-case "sample2" (check-equal? (solve-part1 sample2) 1))
      (test-case "sample3" (check-equal? (solve-part1 sample3) 1))
      (test-case "sample4" (check-equal? (solve-part1 sample4) 1))
      (test-case "sample5" (check-equal? (solve-part1 sample5) 2))
      (test-case "sample6" (check-equal? (solve-part1 sample6) 2))
      (test-case "sample7" (check-equal? (solve-part1 sample7) 2))
      (test-case "sample8" (check-equal? (solve-part1 sample8) 2))
      (test-case "sample9" (check-equal? (solve-part1 sample9) 5))
      (test-case "sample10" (check-equal? (solve-part1 sample10) 30))
      (test-case "full"   (check-equal? (solve-part1 (full-input)) 352)))
    #; (test-suite "part2"
      (test-case "sample1" (check-equal? (solve-part2 sample1) 'unknown))
      (test-case "full"   (check-equal? (solve-part2 (full-input)) 'unknown)))))
