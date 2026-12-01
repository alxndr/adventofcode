#lang racket

(provide solve-part1
         solve-part2)

(require data/heap
         threading ; raco pkg install threading
         "input.rkt")

(define (freq-hash lst)
  (foldl (λ (key ht) (hash-update ht key add1 0))
         #hash()
         lst))

(define (heap-pop! heap)
  (let {[popped-value (heap-min heap)]}
    (heap-remove-min! heap)
    popped-value))

(define (solve-part1 input)
  (define the-heap-max
    (make-heap (λ [a b] (> (cdr a) (cdr b)))))
  (heap-add-all! the-heap-max
                 (hash->list (freq-hash input)))
  (~> (list
        (heap-pop! the-heap-max)
        (heap-pop! the-heap-max)
        (heap-pop! the-heap-max))
      (map car _)
      (map string->number _)
      (apply * _)))

(define (solve-part2 input)
  (define the-heap-min
    (make-heap (λ [a b] (< (cdr a) (cdr b)))))
  (heap-add-all! the-heap-min
                 (hash->list (freq-hash input)))
  (~> (list
        (heap-pop! the-heap-min)
        (heap-pop! the-heap-min)
        (heap-pop! the-heap-min))
      (map car _)
      (map string->number _)
      (apply * _)))
