#lang racket

(require "solution.rkt"
         "input.rkt"
         rackunit
         rackunit/text-ui)

(run-tests

  (test-suite
    "2026 day 01"

    (test-suite "part1"
      (test-case "sample" (check-equal? (solve-part1 (sample-input)) 186276))
      (test-case "full"   (check-equal? (solve-part1 (full-input))   145344468))
      )

    (test-suite "part2"
      (test-case "sample" (check-equal? (solve-part2 (sample-input)) 193050))
      (test-case "full"   (check-equal? (solve-part2 (full-input))   11290448))
      )

    )

  )
