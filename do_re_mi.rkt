#lang racket

; Run: racket do_re_mi.rkt
; Save: racket do_re_mi.rkt --save do_re_mi.wav
(require "notes.rkt"
         "audio.rkt")

(provide melody)

; Each note takes its duration in seconds (default: 0.5).
; Add, repeat, or reorder notes here to compose a different melody.
(define melody
  (list (do 0.5)
        (re 0.5)
        (mi 1.5)))

(module+ main
  (define args (current-command-line-arguments))
  (cond
    [(zero? (vector-length args)) (play-notes melody)]
    [(and (= (vector-length args) 2)
          (equal? (vector-ref args 0) "--save"))
     (write-wav (vector-ref args 1) melody)
     (printf "Saved ~a\n" (vector-ref args 1))]
    [else (error 'do-re-mi "Usage: racket do_re_mi.rkt [--save output.wav]")]))
