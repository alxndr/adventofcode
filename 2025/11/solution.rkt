#lang racket

(require
  #; threading
  rackunit
  rackunit/text-ui)

(define {extract-and-split filename}
  (let* {
    [lines (file->lines filename)]
    [device-and-output-strings (map (λ [line] (string-split line ": ")) lines)]
    [device-and-output-symbols (map (λ [d]
                                      (let {
                                        [source (car d)]
                                        [outputs (map string->symbol (string-split (cadr d) " "))]
                                        }
                                        (printf "\nsource: ~a\noutputs: ~a\n"
                                                source
                                                outputs)
                                        (cons (string->symbol source) outputs)))
                                    device-and-output-strings)]
    }
    #; (printf "atoms yet?? ~a \n\n" device-and-output-symbols)
    device-and-output-symbols))

(define {sample-input}
  (extract-and-split "sample.txt"))

(define {full-input}
  (extract-and-split "input.txt"))

(define {count-bfs device-mapping devices num-routes}
  #; (printf "\n# of routes: ~a … # devices left: ~a ~n"
          num-routes
          (length devices))
  (if (empty? devices)
      num-routes
      (let* {
        [rest-devices (cdr devices)]
        [next-device-outputs (hash-ref device-mapping (car devices))]
        [count-at-end (length (filter (λ [device-output] (eq? device-output 'out)) next-device-outputs))] #; "how many of next-device-outputs are `out`?"
        [devices-not-at-end (filter (λ [device-output] (not (eq? device-output 'out))) next-device-outputs)] #; "how many of next-device-outputs are `out`?"
        }
        (count-bfs device-mapping
                   (append rest-devices devices-not-at-end)
                   (+ num-routes count-at-end)))))

(define {solve-part1 device-mapping}
  (count-bfs (make-hash device-mapping) '(you) 0))

(define {solve-part2 device-mapping}
  'ni)

(run-tests (test-suite "day #"

  #; (test-case "part 1: sample data"
    (check-equal? (solve-part1 (sample-input))
                  5))

  #; (test-case "part 1: real data"
    (check-equal? (solve-part1 (full-input))
                  791))

  (test-case "part 2: sample data"
    (check-equal? (solve-part2 (sample-input))
                  2))

  #; (test-case "part 2: real data"
    (check-equal? (solve-part2 (full-input))
                  'UNKNOWN)))
)
