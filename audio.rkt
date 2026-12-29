#lang racket

(require racket/math
         racket/system
         "notes.rkt")

(provide write-wav play-notes)

(define SAMPLE-RATE 44100)

(define (sample-count item)
  (inexact->exact (round (* SAMPLE-RATE (note-seconds item)))))

(define (write-wav path melody)
  (define data-size (* 2 (for/sum ([item (in-list melody)])
                          (sample-count item))))
  (call-with-output-file path
    (lambda (out)
      (define (write-number value size [signed? #f])
        (write-bytes (integer->integer-bytes value size signed? #f) out))
      ; Mono, 16-bit little-endian PCM WAV header.
      (write-bytes #"RIFF" out)
      (write-number (+ 36 data-size) 4)
      (write-bytes #"WAVEfmt " out)
      (write-number 16 4)
      (write-number 1 2)
      (write-number 1 2)
      (write-number SAMPLE-RATE 4)
      (write-number (* SAMPLE-RATE 2) 4)
      (write-number 2 2)
      (write-number 16 2)
      (write-bytes #"data" out)
      (write-number data-size 4)
      (for* ([item (in-list melody)]
             [sample (in-range (sample-count item))])
        (define frequency (note-frequency item))
        (define samples-per-note (sample-count item))
        ; Short fades prevent clicks at the beginning and end of each note.
        (define fade-samples (* SAMPLE-RATE 0.01))
        (define envelope
          (min 1.0 (/ sample fade-samples)
               (/ (- samples-per-note 1 sample) fade-samples)))
        (define amplitude
          (inexact->exact
           (round (* 10000 envelope
                     (sin (* 2 pi frequency (/ sample SAMPLE-RATE)))))))
        (write-number amplitude 2 #t)))
    #:exists 'replace)
  (void))

(define (play-notes melody)
  (define player (find-executable-path "aplay"))
  (unless player
    (error 'do-re-mi "Playback requires aplay (the ALSA audio player)."))
  (define wav-path (make-temporary-file "do-re-mi-~a.wav"))
  (dynamic-wind
    void
    (lambda ()
      (write-wav wav-path melody)
      (displayln "Playing melody...")
      (unless (system* player "--quiet" (path->string wav-path))
        (error 'do-re-mi "Audio playback failed; check your audio output device.")))
    (lambda () (delete-file wav-path))))

