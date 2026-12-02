#lang racket

(require racket/pretty
         rackunit
         rackunit/text-ui)

(define (extract-and-split filename) (string->list (car (file->lines filename))))
(define (sample-input) (extract-and-split "sample.txt"))
(define (full-input) (extract-and-split "input.txt"))

(struct cycle [items steps] #:transparent)
(define (make-cycle . items)
  (cycle (list->vector items) 0))

(define (cycle-active cy) ; which item is "active"
  (define items (cycle-items cy))
  (vector-ref items (remainder (cycle-steps cy) (vector-length items))))
(define (cycle-active-index cy)
  (remainder (cycle-steps cy) (vector-length (cycle-items cy))))

(define (cycle-step-to cy target) ; advance to target item (always ahead of currently-active item)
  (define items (cycle-items cy))
  (define length-of-cycle (vector-length items))
  (define target-index (vector-member target items)) ; doesn't error-check that target exists in the cycle...
  (define delta (modulo (- target-index (cycle-active-index cy)) length-of-cycle))
  (define steps-forward (if (zero? delta) length-of-cycle delta))
  (struct-copy cycle cy [steps (+ (cycle-steps cy) steps-forward)]))

(define (cycle-step cy n) ; advance `n` steps
  (struct-copy cycle cy [steps (+ (cycle-steps cy) n)]))

(define (solve-part1 input)
  (define cycled
    (for/fold {[the-cycle (make-cycle #\r #\o #\y #\g #\b #\v)]}
              {[target input]}
      #; (pretty-print target)
      (cycle-step-to the-cycle target)))
  #; (pretty-print cycled)
  (cycle-steps cycled))

(define (solve-part2 input)
  (define starting-character #\r #; (car (string->list input))) ; initially I thought the robot started on the first char of the input, not always on "red"
  (define sorting-cycle (cycle-step-to (make-cycle #\v #\b #\g #\y #\o #\r) starting-character))
  #; (pretty-print sorting-cycle)
  (define length-of-cycle (vector-length (cycle-items sorting-cycle)))
  (define priorities
    (for/hash {[n (range length-of-cycle)]}
      (values (cycle-active (cycle-step sorting-cycle n)) n)))
  #; (pretty-print priorities)
  (define rearranged-input
    ; sort chars so that all instances of the 0th char of input are first,
    ; followed by all instances of the *prior* char in the cycle sequence,
    ; and so on *backwards* through the cycle sequence
    (sort (string->list input) <
          #:key (lambda (t) (hash-ref priorities t 99))
          #:cache-keys? #t))
  #; (pretty-print rearranged-input)
  (solve-part1 rearranged-input))

(run-tests
  (test-suite "2026 day 02"
    (test-suite "part1"
      (test-case "sample1" (check-equal? (solve-part1 (sample-input)) 16))
      (test-case "sample2" (check-equal? (solve-part1 "roygbv") 11))
      (test-case "sample3" (check-equal? (solve-part1 "vbgyor") 30))
      (test-case "sample4" (check-equal? (solve-part1 "vvvvvv") 35))
      (test-case "full"   (check-equal? (solve-part1 (full-input)) 3268)))
    (test-suite "part2"
      (test-case "sample1" (check-equal? (solve-part2 "rybryb") 32))
      (test-case "sample2" (check-equal? (solve-part2 "vrvbvg") 33))
      (test-case "sample3" (check-equal? (solve-part2 "groovyyoyo") 55))
      (test-case "sample4" (check-equal? (solve-part2 "roygbvroygbvroygbv") 103))
      (test-case "full"   (check-equal? (solve-part2 (list->string (full-input))) 5575)))))
