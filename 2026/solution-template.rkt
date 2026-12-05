#lang racket

(require racket/pretty
         rackunit
         rackunit/text-ui)

(define (sample-input) #<<EOF
EOF
)
(define (full-input) (string-trim (file->string "input.txt")))

(define (extract-and-split input) 'TODO)

(define (solve-part1 input)
  'foo)

(define (solve-part2 input)
  'bar)

(run-tests
  (test-suite "2026 day ##"
    (test-suite "part1"
      (test-case "sample" (check-equal? (solve-part1 (sample-input)) 'unknown))
      (test-case "full"   (check-equal? (solve-part1 (full-input)) 'unknown)))
    (test-suite "part2"
      (test-case "sample1" (check-equal? (solve-part2 (sample-input)) 'unknown))
      (test-case "full"   (check-equal? (solve-part2 (full-input)) 'unknown)))))
