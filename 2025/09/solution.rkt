#lang racket

(require
  #; threading
  rackunit
  rackunit/text-ui)

(define {extract-and-split filename}
  (let* {
    [lines (file->lines filename)]
    [coords (map (λ [line] (map (λ [s] (string->number s))
                                (string-split line ",")))
                 lines)]
    }
    #; (printf "coords ~a \n\n"
            coords)
    coords))

(define {sample-input}
  (extract-and-split "sample.txt"))

(define {full-input}
  (extract-and-split "input.txt"))

(define {cells-in-rect corner1 corner2}
  (let {
    [x1 (car corner1)]
    [y1 (cadr corner1)]
    [x2 (car corner2)]
    [y2 (cadr corner2)]
    }
    (*
      (+ 1 (abs (- x2 x1)))
      (+ 1 (abs (- y2 y1)))
      )
    ))

(define {solve-part1 input}
  (let* {
    [paired (combinations input 2)]
    [pairs-and-sizes (map (λ [pp] (list pp (cells-in-rect (car pp) (cadr pp))))
                          paired)]
    }
    (for/fold
      {[largest 0]}
      {[pair-and-size pairs-and-sizes]}
      (let {
        [c1 (caar pair-and-size)]
        [c2 (cadar pair-and-size)]
        [size (cadr pair-and-size)]
        }
        (if (size . > . largest)
            size
            largest))
      )
    ))

;;;;;;;;;;;;;

(run-tests (test-suite "day #"

  (test-case "part 1: sample data"
    (check-equal? (solve-part1 (sample-input))
                  50))

  (test-case "part 1: real data"
    (check-equal? (solve-part1 (full-input))
                  4750176210))

  #; (test-case "part 2: sample data"
    (check-equal? (solve-part2 (sample-input))
                  'SAMPLE))

  #; (test-case "part 2: real data"
    (check-equal? (solve-part2 (full-input))
                  'UNKNOWN)))
)
