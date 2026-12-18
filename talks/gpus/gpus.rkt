#lang slideshow
(require slideshow/text)

(define the-6502 (bitmap "MOS_6502_die.jpg"))
;; (pict-width die) and (pict-height die)

(slide
 #:name "Title"
 (vc-append (* 2 gap-size)
            (scale (titlet "F*****g GPUs: How do they work?") 1.5)
            (vc-append gap-size
                       (t "James Geddes")
                       (colorize (small (t "January 2027")) "gray"))))

;; ======================================================================

(slide
 #:title "My childhood computer: the BBC micro"
 (scale-to-fit (bitmap "bbc-micro.jpg") titleless-page))

;; ----------------------------------------------------------------------

#|

Representation of an idealised computer as a finite state machiune (the processor) and memory.


|#

;; ---- Parameters -------------------------------------------------
(define cell-w  120)
(define cell-h  36)
(define n-cells 12)          ; total cells drawn
(define n-fade  4)          ; how many of the top cells fade out
(define cpu-size 200)
(define arrow-gap 120)      ; horizontal space between memory and CPU

;; ---- Memory -----------------------------------------------------
;; Address as four hex digits, e.g. "ox 000A"
(define (address i)
  (string-append "0x " (string-upcase
                        (~r i #:base 16 #:min-width 4 #:pad-string "0"))))

;; Opacity: 1 for normal cells, decreasing for the top n-fade cells
(define (alpha i)
  (define k (- i (- n-cells n-fade)))     ; 0, 1, 2 ... within fade zone
  (if (< k 0) 1 (- 1 (/ (add1 k) (add1 n-fade)))))

(define (memory-row i)
  (cellophane
   (hc-append gap-size
              (text (address i) 'modern 12)   ; label outside the cell
              (if (zero? i)
                  (apply hc-append
                         (for/list ([_ (in-range 8)])
                           (rectangle (/ cell-w 8) cell-h)))
                  (rectangle cell-w cell-h)))
   (alpha i)))

;; Highest address on top, $0000 at the bottom
(define memory
  (vr-append
   20
   (apply vr-append
          (for/list ([i (in-range (sub1 n-cells) -1 -1)])
            (memory-row i)))
   (cc-superimpose (blank cell-w 0) (t "Memory"))))

;; ---- Processor --------------------------------------------------
(define cpu
  (cc-superimpose (rectangle cpu-size cpu-size) (t "Processor")))

;; ---- Layout -----------------------------------------------------
;; CPU centered on the page; memory placed to its left
(define base (cc-superimpose titleless-page cpu))

(define memory-x
  (- (/ (pict-width base) 2) (/ cpu-size 2) arrow-gap (pict-width memory)))
(define memory-y
  (/ (- (pict-height base) (pict-height memory)) 2))

(define scene
  (let ([with-mem (pin-over base memory-x memory-y memory)])
    (pin-arrows-line 15 with-mem
                     memory rc-find
                     cpu    lc-find
                     #:line-width 3)))

(slide scene)


(slide
 #:title "The MOS 6502 CPU"
 (scale-to-fit the-6502 titleless-page))
