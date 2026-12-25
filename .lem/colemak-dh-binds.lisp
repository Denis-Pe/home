;;;; colemak-dh-binds.lisp
;;;;
;;;; Reference remap of lem's vi-mode (extensions/vi-mode/binds.lisp) for a
;;;; Colemak-DH layout.  Not loaded automatically -- copy what you want into
;;;; init.lisp, after (lem-vi-mode:vi-mode).
;;;;
;;;; Arrows live on the right-hand home row:  n e i o  =  left down up right
;;;;
;;;; Every key whose job was taken by an arrow swaps with the qwerty key it
;;;; replaced, so there is one rule to remember:
;;;;
;;;;     h <-> n      j <-> e      k <-> i      l <-> o
;;;;
;;;;   lower:  h search-next      j word-end        k insert       l open-below
;;;;   upper:  H search-prev      J WORD-end        K insert-bol   L open-above
;;;;           N window-top       E join-line       I (unbound)    O window-bottom
;;;;
;;;; The same swap applies after prefixes (g, C-w) and to text objects
;;;; (inner text object prefix "i" becomes "k", e.g. "ckw", "dk(", "vkp").
;;;;
;;;; Ex commands and marks trade places:  ' opens the ex prompt (no Shift,
;;;; home row) and : jumps to a mark.
;;;;
;;;; Note on keymap precedence: *normal-keymap* and *visual-keymap* shadow
;;;; *motion-keymap*, and *operator-keymap*/*visual-keymap* hold the "a"/"i"
;;;; text-object prefixes.  That is why old normal/visual bindings on n e i o
;;;; are undefined below -- otherwise "i" would still insert in normal mode
;;;; and "o" would still swap points in visual mode, hiding the motions.

(in-package :lem-vi-mode/binds)

;;; ------------------------------------------------------------------
;;; Clear keys whose old binding would shadow or leak through
;;; ------------------------------------------------------------------

;; qwerty arrows (k and l get no motion-level binding anymore)
(undefine-key *motion-keymap* "k")
(undefine-key *motion-keymap* "l")
(undefine-key *motion-keymap* "C-w j")
(undefine-key *motion-keymap* "C-w C-j")
(undefine-key *motion-keymap* "C-w k")
(undefine-key *motion-keymap* "C-w C-k")
(undefine-key *motion-keymap* "g k")
(undefine-key *motion-keymap* "g E")

;; normal-mode bindings sitting on the new arrow keys
(undefine-key *normal-keymap* "i")
(undefine-key *normal-keymap* "I")
(undefine-key *normal-keymap* "o")
(undefine-key *normal-keymap* "O")
(undefine-key *normal-keymap* "J")
(undefine-key *normal-keymap* "g J")

;; visual-mode bindings sitting on the new arrow keys
(undefine-key *visual-keymap* "o")
(undefine-key *visual-keymap* "O")
(undefine-key *visual-keymap* "I")

;; inner-text-object prefix "i" (moves to "k" at the bottom of this file)
(undefine-key *operator-keymap* "i")
(undefine-key *visual-keymap* "i")

;;; ------------------------------------------------------------------
;;; Motions
;;; ------------------------------------------------------------------

;; arrows                                         qwerty
(define-key *motion-keymap* "n" 'vi-backward-char)   ; h
(define-key *motion-keymap* "e" 'vi-next-line)       ; j
(define-key *motion-keymap* "i" 'vi-previous-line)   ; k
(define-key *motion-keymap* "o" 'vi-forward-char)    ; l

;; display lines
(define-key *motion-keymap* "g e" 'vi-next-display-line)      ; g j
(define-key *motion-keymap* "g i" 'vi-previous-display-line)  ; g k

;; search next/prev (old n / N)
(define-key *motion-keymap* "h" 'vi-search-next)
(define-key *motion-keymap* "H" 'vi-search-previous)

;; word end (old e / E / g e / g E)
(define-key *motion-keymap* "j" 'vi-forward-word-end)
(define-key *motion-keymap* "J" 'vi-forward-word-end-broad)
(define-key *motion-keymap* "g j" 'vi-backward-word-end)
(define-key *motion-keymap* "g J" 'vi-backward-word-end-broad)

;; window top / bottom (old H / L; M middle is unchanged)
(define-key *motion-keymap* "N" 'vi-move-to-window-top)
(define-key *motion-keymap* "O" 'vi-move-to-window-bottom)

;;; ------------------------------------------------------------------
;;; Ex prompt on ' (home row, right pinky), marks move to :
;;; ------------------------------------------------------------------

(define-key *motion-keymap* "'" 'vi-ex)
(define-key *motion-keymap* ":" 'vi-goto-mark)

;;; ------------------------------------------------------------------
;;; Normal-mode commands
;;; ------------------------------------------------------------------

;; insert (old i / I)
(define-key *normal-keymap* "k" 'vi-insert)
(define-key *normal-keymap* "K" 'vi-insert-line)

;; open line (old o / O)
(define-key *normal-keymap* "l" 'vi-open-below)
(define-key *normal-keymap* "L" 'vi-open-above)

;; join (old J / g J)
(define-key *normal-keymap* "E" 'vi-join-line)
(define-key *normal-keymap* "g E" 'vi-join)

;;; ------------------------------------------------------------------
;;; Window management (C-w)
;;; ------------------------------------------------------------------

;; move between windows (old h j k l)
(define-key *motion-keymap* "C-w n" 'vi-window-move-left)
(define-key *motion-keymap* "C-w C-n" 'vi-window-move-left)
(define-key *motion-keymap* "C-w e" 'vi-window-move-down)
(define-key *motion-keymap* "C-w C-e" 'vi-window-move-down)
(define-key *motion-keymap* "C-w i" 'vi-window-move-up)
(define-key *motion-keymap* "C-w C-i" 'vi-window-move-up)
(define-key *motion-keymap* "C-w o" 'vi-window-move-right)
(define-key *motion-keymap* "C-w C-o" 'vi-window-move-right)

;; split into new buffer (old C-w n)
(define-key *motion-keymap* "C-w h" 'vi-window-split-vertically-new)
(define-key *motion-keymap* "C-w C-h" 'vi-window-split-vertically-new)

;; only this window (old C-w o)
(define-key *motion-keymap* "C-w l" 'delete-other-windows)
(define-key *motion-keymap* "C-w C-l" 'delete-other-windows)

;;; ------------------------------------------------------------------
;;; Visual mode
;;; ------------------------------------------------------------------

(define-key *visual-keymap* "l" 'vi-visual-swap-points)     ; o
(define-key *visual-keymap* "L" 'vi-visual-opposite-side)   ; O
(define-key *visual-keymap* "K" 'vi-visual-insert)          ; I

;;; ------------------------------------------------------------------
;;; Text objects: inner prefix "i" -> "k"  (outer "a" is unchanged)
;;; ------------------------------------------------------------------

(lem-core:keymap-add-prefix
 *operator-keymap*
 (lem:make-prefix :key (lem:make-key :sym "k")
                  :suffix *inner-text-objects-keymap*))
(lem-core:keymap-add-prefix
 *visual-keymap*
 (lem:make-prefix :key (lem:make-key :sym "k")
                  :suffix *inner-text-objects-keymap*))
