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

(define (solve-part1 input)
  (define cycled
    (for/fold {[the-cycle (make-cycle #\r #\o #\y #\g #\b #\v)]}
              {[target input]}
      #; (pretty-print target)
      (cycle-step-to the-cycle target)))
  #; (pretty-print cycled)
  (cycle-steps cycled))

(run-tests
  (test-suite "2026 day 02"
    (test-suite "part1"
      (test-case "sample1" (check-equal? (solve-part1 (sample-input)) 16))
      (test-case "sample2" (check-equal? (solve-part1 "roygbv") 11))
      (test-case "sample3" (check-equal? (solve-part1 "vbgyor") 30))
      (test-case "sample4" (check-equal? (solve-part1 "vvvvvv") 35))
      (test-case "full"   (check-equal? (solve-part1 (full-input)) 'unknown)))
    #; (test-suite "part2"
      (test-case "sample" (check-equal? (solve-part2 (sample-input)) 193050))
      (test-case "full"   (check-equal? (solve-part2 (full-input))   11290448)))))
