#lang racket

(require string-tools
         rackunit
         rackunit/text-ui)

(define (full-input) (string-trim (file->string "input.txt")))
; ...could also preprocess to turn the input into a vector of xy pairs for each tree only...

(define (xy->index x y width)
  (+ x (* width y)))

(struct matrix [contents width height] #:transparent) ; flat list representing a 2d array
(define (make-matrix l w h) (matrix (list->vector l) w h))
(define (matrix-xy m x y)
  (cond
    [(< x 0) #f]
    [(< y 0) #f]
    [(>= x (matrix-width m))  #f]
    [(>= y (matrix-height m)) #f]
    [#t
     (vector-ref (matrix-contents m) (+ x (* (matrix-width m) y)))]))
(define (matrix-rest-of-row m x y) ; returns list-of-vectors
  (define start (xy->index (+ x 1) y (matrix-width m)))
  (define end (xy->index (matrix-width m) y (matrix-width m)))
  (vector-take (vector-drop (matrix-contents m) start) (- end start)))

(define (strip-newlines s) (string-replace s "\n" "" #:all? #t))

(define (vector-all-indices v elem)
  (for/list ([item (in-vector v)]
             [i (in-naturals)]
             #:when (equal? item elem))
    i))

(define (-one n) (- n 1))
(define (+one n) (+ n 1))

(define (solve-part1 input)
  (define m (make-matrix
              (string->list (strip-newlines input))
              (string-index input #\newline)
              (+one (string-count input #\newline))))
  (for*/sum {[y (in-range (-one (matrix-height m)))]
             [x (in-range (-one (matrix-width m)))]}
    (let {[current-char (matrix-xy m x y)]}
      (if (eq? #\# current-char)
          (let* {[row-remainder (matrix-rest-of-row m x y)]
                 [all-#-distances (map +one (vector-all-indices row-remainder #\#))]}
            (for/sum {[distance-to-# all-#-distances]}
              (if (and (eq? #\# (matrix-xy m x                   (+ distance-to-# y)))
                       (eq? #\# (matrix-xy m (+ distance-to-# x) (+ distance-to-# y))))
                  1
                  0)))
          0))))

(define (solve-part2 input)
  (define m (make-matrix
              (string->list (strip-newlines input))
              (string-index input #\newline)
              (+one (string-count input #\newline))))
  #; (displayln (~a input " w=" (matrix-width m) " h=" (matrix-height m)))
  (for*/sum {[y (in-range (-one (matrix-height m)))]
             [x (in-range (-one (matrix-width m)))]}
    (let {[current-char (matrix-xy m x y)]}
      (if (eq? #\# current-char)
          (let* {[southeast-quadrant (map (λ [y_] (matrix-rest-of-row m x y_))
                                          (range y (matrix-height m)))]}
            (for/sum {[row-remainder southeast-quadrant]
                      [y-offset (in-range 0 (- (matrix-height m) y))]}
               ; TODO iterate only over the #s that are in row-remainder, not everything
              (for/sum {[x-offset (range 1 (+one (vector-length row-remainder)))]}
                (if (eq? #\# (matrix-xy m (+ x x-offset) (+ y y-offset)))
                       (if (and (eq? #\# (matrix-xy m (- (+ x x-offset) y-offset) (+ (+ y y-offset) x-offset)))
                                (eq? #\# (matrix-xy m (- x y-offset) (+ y x-offset) )))
                           1
                           0)
                    0))))
          0))))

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

(define sample11 #<<EOF
#...#
.....
.....
.....
#...#
EOF
)

(define sample12 #<<EOF
.#...
....#
.....
#....
...#.
EOF
)

(define sample13 #<<EOF
..#..
.....
#...#
.....
..#..
EOF
)

(define sample14 #<<EOF
....#..
.......
#......
.......
......#
.......
..#....
EOF
)

(define sample15 #<<EOF
#..#..#
.......
.......
#..#..#
.......
.......
#..#..#
EOF
)

(define sample16 #<<EOF
..#....
....#..
.#....#
...#...
#....#.
..#....
....#..
EOF
)

(define sample17 #<<EOF
#.###
.##.#
##.##
.#.#.
.##.#
EOF
)

(define sample18 #<<EOF
#######
#######
#######
#######
#######
#######
#######
EOF
)


(displayln "\n=============\n")
(run-tests
  (test-suite "2026 day 03"
    (test-suite "part1"
      (test-case  "sample1" (check-equal? (solve-part1 sample1) 1))
      (test-case  "sample2" (check-equal? (solve-part1 sample2) 1))
      (test-case  "sample3" (check-equal? (solve-part1 sample3) 1))
      (test-case  "sample4" (check-equal? (solve-part1 sample4) 1))
      (test-case  "sample5" (check-equal? (solve-part1 sample5) 2))
      (test-case  "sample6" (check-equal? (solve-part1 sample6) 2))
      (test-case  "sample7" (check-equal? (solve-part1 sample7) 2))
      (test-case  "sample8" (check-equal? (solve-part1 sample8) 2))
      (test-case  "sample9" (check-equal? (solve-part1 sample9) 5))
      (test-case "sample10" (check-equal? (solve-part1 sample10) 30))
      (test-case "full"     (check-equal? (solve-part1 (full-input)) 352)))
    (test-suite "part2"
      (test-case "sample11" (check-equal? (solve-part2 sample11) 1))
      (test-case "sample12" (check-equal? (solve-part2 sample12) 1))
      (test-case "sample13" (check-equal? (solve-part2 sample13) 1))
      (test-case "sample14" (check-equal? (solve-part2 sample14) 1))
      (test-case "sample15" (check-equal? (solve-part2 sample15) 6))
      (test-case "sample16" (check-equal? (solve-part2 sample16) 6))
      (test-case "sample17" (check-equal? (solve-part2 sample17) 5))
      (test-case "sample18" (check-equal? (solve-part2 sample18) 196))
      (test-case "full"   (check-equal? (solve-part2 (full-input)) 1794)))))
