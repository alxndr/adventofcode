#lang racket

(require "solution.rkt"
         "input.rkt"
         rackunit
         rackunit/text-ui)

(run-tests

  (test-suite
    "2026 day ##"

    (test-suite "part1"
      (test-case "sample" (check-equal? (solve-part1 (sample-input)) 'foo))
      #; (test-case "full"   (check-equal? (solve-part1 (full-input))   'bar))
      )

    )

  )
