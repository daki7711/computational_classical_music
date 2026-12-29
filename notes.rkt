#lang racket

(provide (struct-out note) do re mi)

; A note combines a frequency in hertz with a duration in seconds.
; To add a new named note, define a function below and export it above.
(struct note (frequency seconds)
  #:transparent
  #:guard
  (lambda (frequency seconds name)
    (unless (and (real? frequency) (< 0 frequency 22050))
      (raise-argument-error name "frequency between 0 and 22050 Hz" frequency))
    (unless (and (real? seconds) (< 0 seconds +inf.0))
      (raise-argument-error name "positive finite duration in seconds" seconds))
    (values frequency seconds)))

; Fixed-do solfege in C major. Each duration defaults to half a second.
(define (do [seconds 0.5]) (note 261.625565 seconds))
(define (re [seconds 0.5]) (note 293.664768 seconds))
(define (mi [seconds 0.5]) (note 329.627557 seconds))
