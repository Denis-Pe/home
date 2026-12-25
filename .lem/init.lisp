(in-package :lem-user)
(lem-vi-mode:vi-mode)

(in-package :lem-vi-mode/binds)

;;; ------------------------------------------------------------------
;;; Clear keys whose old binding would shadow or leak through
;;; ------------------------------------------------------------------

(undefine-key *motion-keymap* "h")
(undefine-key *motion-keymap* "j")
(undefine-key *motion-keymap* "k")
(undefine-key *motion-keymap* "l")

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













;;; ------------------------------------------------------------------
;;; LSP: clangd for C (Lem ships no C language spec)
;;; ------------------------------------------------------------------

(in-package :lem-user)

(lem-lsp-mode:define-language-spec (c-spec lem-c-mode:c-mode)
  :language-id "c"
  :root-uri-patterns '("compile_commands.json" "CMakeLists.txt" "Makefile" ".clangd")
  ;; Lem runs servers on a pty, so stderr would mix clangd's log lines
  ;; into the JSON-RPC stream and break parsing; send them to a file.
  :command '("sh" "-c" "exec clangd 2>>\"$HOME/.lem/logs/clangd.log\"")
  :readme-url "https://clangd.llvm.org/"
  :connection-mode :stdio)

;; Lem has no C++ mode and c-mode only claims .c/.h, so send C++ files
;; to c-mode too (clangd picks C vs C++ from the extension).
(define-file-type ("cpp" "cc" "cxx" "c++" "hpp" "hh" "hxx") lem-c-mode:c-mode)

;;; ------------------------------------------------------------------
;;; LSP: optional automatic popups
;;; ------------------------------------------------------------------

;; Lem has no setting for this, so wrap the two internal entry points:
;; - self-insert-hook: trigger characters ("(", ",", ".", "->") that pop
;;   up signature help and completion while typing
;; - popup-diagnostic: idle timer that echoes the diagnostic under point
;; Explicit commands (lsp-hover, lsp-signature-help, completion) still work.
;; Typing popups also stay off while a macro records or plays: they arrive
;; asynchronously, so keys pressed in them can't be replayed reliably.
(defvar *lsp-auto-popups* t)

(sb-int:encapsulate 'lem-lsp-mode/lsp-mode::self-insert-hook 'lsp-auto-popups
                    (lambda (fn c)
                      (when (and *lsp-auto-popups*
                                 (not (key-recording-p))
                                 (not lem/kbdmacro::*macro-running-p*))
                        (funcall fn c))))
(sb-int:encapsulate 'lem-lsp-mode/lsp-mode::popup-diagnostic 'lsp-auto-popups
                    (lambda (fn)
                      (when *lsp-auto-popups* (funcall fn))))

(define-command lsp-toggle-auto-popups () ()
  (setf *lsp-auto-popups* (not *lsp-auto-popups*))
  (message "LSP auto popups ~:[off~;on~]" *lsp-auto-popups*))

;;; ------------------------------------------------------------------
;;; Macros (q / @ / Q): record exactly the keys that were typed
;;; ------------------------------------------------------------------

;; Keys Lem puts back and reads again (the w of 3w, the key that closes a
;; completion popup) were recorded twice.
(sb-int:encapsulate 'lem-core::unread-key-sequence 'macro-fixes
                    (lambda (fn kseq)
                      (when (key-recording-p)
                        (setf lem-core::*record-keys*
                              (nthcdr (length kseq) lem-core::*record-keys*)))
                      (funcall fn kseq)))

;; "." and "@x" while recording also recorded every key they replayed.
(sb-int:encapsulate 'lem-core::execute-key-sequence 'macro-fixes
                    (lambda (fn keys)
                      (let ((lem-core::*key-recording-p* nil))
                        (funcall fn keys))))

;; Lem skips *input-hook* while recording, which left "." with no keys to
;; repeat.
(sb-int:encapsulate 'lem-core::read-event-with-recording-and-run-hooks 'macro-fixes
                    (lambda (fn &rest args)
                      (let ((event (apply fn args)))
                        (when (and (key-recording-p) (lem-core::key-p event))
                          (run-hooks *input-hook* event))
                        event)))

;; Any error or abort (Escape in normal state, a motion at the end of the
;; buffer) silently threw the recording away. Only q / C-x ) end it now.
(defvar *ending-macro* nil)

(sb-int:encapsulate 'lem/kbdmacro:kbdmacro-end 'macro-fixes
                    (lambda (fn)
                      (let ((*ending-macro* t))
                        (funcall fn))))
(sb-int:encapsulate 'lem-core::stop-record-key 'macro-fixes
                    (lambda (fn)
                      (when *ending-macro* (funcall fn))))

;; A spare Escape in normal state must not abort the playback.
(defmethod execute :around (mode (command lem/kbdmacro::escape) argument)
  (unless (and lem/kbdmacro::*macro-running-p*
               (typep (lem-vi-mode/core:current-state) 'lem-vi-mode/states:normal))
    (call-next-method)))

;;; ------------------------------------------------------------------
;;; LSP: jump to next / previous diagnostic (] d, [ d), wrapping around
;;; ------------------------------------------------------------------

;; Diagnostics already live as overlays on the buffer (that is what draws
;; the underlines), so walk those instead of asking the server again.
(defun lsp-diagnostic-overlays-sorted ()
  (sort (copy-list (lem-lsp-mode/lsp-mode::buffer-diagnostic-overlays (current-buffer)))
        #'point< :key #'overlay-start))

(defun lsp-goto-diagnostic (direction)
  (let ((overlays (lsp-diagnostic-overlays-sorted))
        (point (current-point)))
    (if (null overlays)
        (message "No diagnostics")
        (let ((target (if (eq direction :next)
                          (or (find-if (lambda (o) (point< point (overlay-start o))) overlays)
                              (first overlays))
                          (or (find-if (lambda (o) (point< (overlay-start o) point)) overlays
                                       :from-end t)
                              (car (last overlays))))))
          (move-point point (overlay-start target))
          (message "~A" (lem-lsp-mode/lsp-mode::diagnostic-message
                         (lem-lsp-mode/lsp-mode::overlay-diagnostic target)))))))

(define-command lsp-next-diagnostic () ()
  (lsp-goto-diagnostic :next))

(define-command lsp-previous-diagnostic () ()
  (lsp-goto-diagnostic :previous))

(define-key lem-vi-mode/states:*motion-keymap* "] d" 'lsp-next-diagnostic)
(define-key lem-vi-mode/states:*motion-keymap* "[ d" 'lsp-previous-diagnostic)

;;; ------------------------------------------------------------------
;;; LSP: format buffer (g = in normal) / selection (g = in visual)
;;; ------------------------------------------------------------------

;; Plain `=` stays vi-indent. These don't save the buffer.
(define-key lem-vi-mode/states:*normal-keymap* "g =" 'lem-lsp-mode/lsp-mode::lsp-document-format)
(define-key lem-vi-mode/visual:*visual-keymap* "g =" 'lem-lsp-mode/lsp-mode::lsp-document-range-format)

;;; ------------------------------------------------------------------
;;; LSP: send the line's diagnostics with code action requests
;;; ------------------------------------------------------------------

;; Lem always sends `context.diagnostics: []` (a TODO in lsp-mode.lisp).
;; clangd only offers a diagnostic's quick fix ("did you mean ...?",
;; "(fix available)") when that diagnostic is echoed back in the request,
;; so lsp-code-action never showed any. Lem also drops the raw diagnostic
;; after drawing it, so keep a copy on the overlay, then send the ones
;; touching the current line.
(in-package :lem-lsp-mode/lsp-mode)

(sb-int:encapsulate 'highlight-diagnostic 'keep-raw-diagnostic
                    (lambda (fn buffer diagnostic)
                      (let ((before (buffer-diagnostic-overlays buffer)))
                        (funcall fn buffer diagnostic)
                        (let ((overlay (first (buffer-diagnostic-overlays buffer))))
                          (unless (eq overlay (first before))
                            (overlay-put overlay 'raw-diagnostic diagnostic))))))

(defun line-raw-diagnostics (point)
  (with-point ((start point) (end point))
    (line-start start)
    (line-end end)
    (loop :for overlay :in (buffer-diagnostic-overlays (point-buffer point))
          :for raw := (overlay-get overlay 'raw-diagnostic)
          :when (and raw
                     (point<= (overlay-start overlay) end)
                     (point<= start (overlay-end overlay)))
            :collect raw)))

(sb-int:encapsulate 'text-document/code-action 'send-line-diagnostics
                    (lambda (fn point)
                      (declare (ignore fn))
                      (when-let ((workspace (get-workspace-from-point point)))
                        (when (provide-code-action-p workspace)
                          (with-point ((start point) (end point))
                            (line-start start)
                            (line-end end)
                            (request:request
                             (workspace-client workspace)
                             (make-instance 'lsp:text-document/code-action)
                             (make-instance
                              'lsp:code-action-params
                              :text-document (make-text-document-identifier (point-buffer point))
                              :range (points-to-lsp-range start end)
                              :context (make-instance
                                        'lsp:code-action-context
                                        :diagnostics (apply #'make-lsp-array
                                                            (line-raw-diagnostics point))))))))))

;;; ------------------------------------------------------------------
;;; LSP: apply edits requested by the server (workspace/applyEdit)
;;; ------------------------------------------------------------------

;; Lem doesn't implement this request, but clangd's tweaks (populate
;; switch, extract function, ...) rely on it: executeCommand makes clangd
;; send back applyEdit, so it failed with "Method not found".
;;
;; The editor thread is blocked in executeCommand here, and clangd won't
;; answer that until applyEdit gets its reply. So reply right away and
;; queue the edit for the editor thread; waiting for it would deadlock.
(defun workspace/apply-edit (params)
  (request::do-request-log "workspace/applyEdit" params :from :server)
  (let ((edit (lsp:apply-workspace-edit-params-edit
               (convert-from-json params 'lsp:apply-workspace-edit-params))))
    (send-event (lambda ()
                  (apply-workspace-edit edit)
                  (redraw-display))))
  (plist-hash-table '("applied" t) :test 'equal))

(sb-int:encapsulate 'initialize-workspace 'register-apply-edit
                    (lambda (fn workspace continuation)
                      (register-lsp-method workspace
                                           "workspace/applyEdit"
                                           'workspace/apply-edit)
                      (funcall fn workspace continuation)))

(in-package :lem-user)

(setf lem/line-numbers:*relative-line* t)
(setf (lem:variable-value 'lem/line-numbers:line-numbers :global) t)

;;; ------------------------------------------------------------------
;;; Tab / Shift-Tab: indent and dedent; C-n (insert state): complete
;;; ------------------------------------------------------------------

;; Stock Tab snaps the line to the computed column and then only completes,
;; so a case body can never go deeper than its label. Tab now:
;; - in the line's leading whitespace: goes up to the computed column first,
;;   then one indent-size further per press (a deeper line is never pulled back)
;; - anywhere else in the line: inserts spaces up to the next tab stop
;; Shift-Tab drops the line to the previous indent stop from anywhere in it.
;;
;; C-i can't hold completion: Lem turns it into Tab (src/key.lisp) and
;; terminals send the same byte for both. C-M-i arrives as M-Tab in a terminal.

(defun next-indent-stop (column size)
  (* size (1+ (floor column size))))

(defun previous-indent-stop (column size)
  (* size (floor (1- column) size)))

(defun current-indent-size (point)
  (variable-value 'lem/language-mode::indent-size :default point))

(defun line-indentation (point)
  (with-point ((p point))
    (back-to-indentation p)
    (point-column p)))

(defun computed-indentation (point)
  (alexandria:when-let (calc (variable-value 'calc-indent-function :buffer point))
    (handler-case (funcall calc (copy-point point :temporary))
      (editor-condition () nil))))

(define-command indent-more () ()
  (let* ((p (current-point))
         (size (current-indent-size p))
         (indent (line-indentation p)))
    (cond
      ((buffer-mark-p (current-buffer))
       (call-command 'indent-region nil))
      ((<= (point-column p) indent)
       (let ((computed (computed-indentation p)))
         (lem/buffer/indent::indent-line-1
          p
          (if (and computed (< indent computed))
              computed
              (next-indent-stop indent size)))
         (back-to-indentation p)))
      (t
       (let ((column (point-column p)))
         (insert-string p (make-string (- (next-indent-stop column size) column)
                                       :initial-element #\space)))))))

(define-command indent-less () ()
  (let* ((p (current-point))
         (indent (line-indentation p)))
    (when (plusp indent)
      (lem/buffer/indent::indent-line-1
       p
       (previous-indent-stop indent (current-indent-size p))))))

(define-key lem/language-mode:*language-mode-keymap* "Tab" 'indent-more)
(define-key lem/language-mode:*language-mode-keymap* "Shift-Tab" 'indent-less)
(define-key lem-vi-mode/states:*insert-keymap* "C-n" 'lem/language-mode:complete-symbol)
;; In the popup, C-n keeps moving down the list.
(define-key lem/completion-mode::*completion-mode-keymap* "C-n" 'lem/completion-mode::completion-next-line)

;;; ------------------------------------------------------------------
;;; C indentation: measure from the nearby lines
;;; ------------------------------------------------------------------

;; Stock c-mode re-indents the whole function in its head to find one line's
;; column, so every multi-line initializer it disagrees with pushes all the
;; lines below it further right. Read the column off the previous code line and
;; the enclosing bracket instead; stock only decides what's left (line after
;; `if (...)', broken expressions), and then only relative to the line above.
;; `case' goes one step in from `switch' (IndentCaseLabels in .clang-format).
(in-package :lem-c-mode)

(defun line-code (point)
  "The line's text without its indentation, trailing comment or trailing backslash."
  (string-trim '(#\space #\tab)
               (ppcre:regex-replace "\\s*(?://.*|/\\*.*\\*/\\s*|\\\\)$" (line-string point) "")))

(defun line-column (point)
  (with-point ((p point))
    (point-column (back-to-indentation p))))

(defun code-line-p (point)
  "False for blank lines, comments, preprocessor lines and goto labels."
  (with-point ((p point))
    (back-to-indentation p)
    (not (or (ppcre:scan "^(?:$|#|(?!default\\b)\\w+\\s*:$)" (line-code p))
             (in-string-or-comment-p p)))))

(defun previous-code-line (point)
  (with-point ((p point))
    (loop :while (line-offset p -1)
          :when (code-line-p p) :return (copy-point p :temporary))))

(defun enclosing-opener (point)
  "The innermost bracket still open at POINT."
  (with-point ((p point))
    (and (scan-lists p -1 1 t)
         (copy-point p :temporary))))

(defun statement-line (point outside)
  "The line where the statement on POINT's line starts, OUTSIDE being its enclosing bracket."
  (with-point ((p point))
    ;; Out of every bracket that was opened on an earlier line.
    (loop :for opener := (enclosing-opener (line-start p))
          :while (and opener (not (and outside (or (point= opener outside)
                                                   (same-line-p outside p)))))
          :do (move-point p opener))
    ;; Up over `x =' and over `if (...)' without braces.
    (loop :for previous := (previous-code-line p)
          :while (and previous
                      (not (ppcre:scan "[;{}:,(]$" (line-code previous)))
                      (not (zerop (line-column p))))
          :do (move-point p previous))
    (copy-point p :temporary)))

(defun block-column (opener)
  "The column the bracket pair at OPENER belongs to, i.e. where its closer goes."
  (let ((outside (enclosing-opener opener)))
    (line-column (if (and outside (same-line-p outside opener))
                     opener
                     (statement-line opener outside)))))

(defun stock-indents (point)
  "The column stock c-mode gives each line from the start of the function to POINT."
  (let ((columns (make-hash-table)))
    (with-point ((start point))
      (line-offset start -1)
      (c-beginning-of-defun start 1)
      (let ((*indent-line-function*
              (lambda (p indent)
                (let ((line (line-number-at-point p)))
                  (unless (gethash line columns)
                    (setf (gethash line columns) indent))
                  (when (same-line-p point p)
                    (return-from stock-indents columns))))))
        (calc-indent-region start point)))
    columns))

(defun relative-stock-indent (point previous)
  "Stock's indent for POINT, measured from where PREVIOUS really is."
  (let* ((columns (stock-indents point))
         (wanted (gethash (line-number-at-point point) columns))
         (anchor (gethash (line-number-at-point previous) columns)))
    (if (and wanted anchor)
        (max 0 (+ (line-column previous) (- wanted anchor)))
        wanted)))

(defun local-indent (point)
  (let* ((code (line-code point))
         (size (variable-value 'indent-size :default point))
         (previous (previous-code-line point))
         (end (and previous (line-code previous)))
         (opener (enclosing-opener (line-start point))))
    (cond
      ((null previous) 0)
      ((ppcre:scan "^(?:#|(?!default\\b)\\w+\\s*:$)" code) 0)
      ((and opener (ppcre:scan "^}" code))
       (block-column opener))
      ((and opener (ppcre:scan "^(?:case\\b|default\\s*:)" code))
       (+ size (block-column opener)))
      ;; The previous line opened a bracket that is still open.
      ((and opener (same-line-p opener previous))
       (with-point ((p opener))
         (character-offset p 1)
         (skip-whitespace-forward p t)
         (cond ((not (ppcre:scan "[{(\\[]$" end)) (point-column p))
               ((ppcre:scan "^(?:extern|namespace)\\b" end) (line-column previous))
               ((eql #\{ (character-at opener))
                (+ size (block-column opener)))
               (t (+ size (line-column previous))))))
      ;; A block's brace on its own line.
      ((and (ppcre:scan "^{" code) (ppcre:scan "(?:\\)|\\b(?:else|do))$" end))
       (line-column (statement-line previous opener)))
      ((ppcre:scan "[;}]$" end)
       (+ (line-column (statement-line previous opener))
          (if (ppcre:scan "^(?:case\\b|default\\s*:)" end) size 0)))
      ((and opener (ppcre:scan ",$" end))
       (line-column (statement-line previous opener)))
      (t (relative-stock-indent point previous)))))

(defun anchored-indent (point)
  (handler-case
      (if (in-string-or-comment-p (line-start (copy-point point :temporary)))
          (calc-indent point)
          (local-indent point))
    (error () (calc-indent point))))

(defun use-anchored-indent ()
  (setf (variable-value 'calc-indent-function :buffer) 'anchored-indent))
(add-hook *c-mode-hook* 'use-anchored-indent)

(in-package :lem-user)

;;; ------------------------------------------------------------------
;;; Folding top-level definitions (z a toggle, z r fold all, z R unfold all)
;;; ------------------------------------------------------------------

;; Tab's built-in fold is turned off so Tab only indents/completes; z a
;; replaces it and also works from anywhere inside a definition, not only
;; on its first line.
(setf (variable-value 'lem/language-mode::enable-tab-fold :global) nil)

;; With clangd connected, ranges come from documentSymbol (exact, immune
;; to column-0 goto labels etc.); otherwise fall back to the mode's
;; beginning/end-of-defun.

(defun lsp-symbol-range (symbol)
  (if (typep symbol 'lsp:document-symbol)
      (lsp:document-symbol-range symbol)
      (lsp:location-range (lsp:symbol-information-location symbol))))

(defun lsp-toplevel-regions (buffer)
  "clangd's symbol ranges in BUFFER not nested in another, as (start . end)."
  (let* ((workspace (ignore-errors
                     (lem-lsp-mode/lsp-mode::buffer-workspace buffer nil)))
         (symbols (and workspace
                       (ignore-errors
                        (lem-lsp-mode/lsp-mode::text-document/document-symbol buffer))))
         (regions (map 'list
                       (lambda (symbol)
                         (let ((start (copy-point (buffer-point buffer) :temporary))
                               (end (copy-point (buffer-point buffer) :temporary)))
                           (lem-lsp-base/utils:destructuring-lsp-range
                            start end (lsp-symbol-range symbol))
                           (cons start end)))
                       symbols)))
    (remove-if (lambda (region)
                 (find-if (lambda (other)
                            (and (not (eq other region))
                                 (point<= (car other) (car region))
                                 (point<= (cdr region) (cdr other))
                                 (not (and (point= (car other) (car region))
                                           (point= (cdr other) (cdr region))))))
                          regions))
               regions)))

(defun lsp-toplevel-region (point)
  "Top-level clangd symbol range containing POINT, as (values start end)."
  (let ((region (find-if (lambda (region)
                           (and (point<= (car region) point)
                                (point<= point (cdr region))))
                         (lsp-toplevel-regions (point-buffer point)))))
    (when region
      (values (car region) (cdr region)))))

(defun defun-toplevel-region (point)
  "The mode's defun around POINT, as (values start end), if it contains POINT."
  (multiple-value-bind (start end) (lem/language-mode::fold-region-default point)
    (when (and start (point<= start point) (point<= point end))
      (values start end))))

(defun defun-toplevel-regions (buffer)
  "Every defun in BUFFER found by the mode's beginning/end-of-defun."
  (let ((p (copy-point (buffer-start-point buffer) :temporary))
        (regions '()))
    (loop
      (multiple-value-bind (start end) (defun-toplevel-region p)
        (when (and start (same-line-p start p))
          (push (cons start end) regions)
          (move-point p end)))
      (unless (line-offset p 1)
        (return (nreverse regions))))))

(defun fold-at (point)
  "The fold whose header is POINT's line or whose hidden text holds POINT."
  (or (lem/language-mode::fold-overlay-at point)
      (find-if (lambda (overlay)
                 (and (overlay-get overlay :fold)
                      (point<= (overlay-start overlay) point)
                      (point<= point (overlay-end overlay))))
               (buffer-overlays (point-buffer point)))))

(define-command fold-toggle-toplevel () ()
  "Fold the top-level definition around point, or unfold the one at point."
  (let ((point (current-point)))
    (alexandria:if-let ((fold (fold-at point)))
      (delete-overlay fold)
      (multiple-value-bind (start end)
          (multiple-value-bind (s e) (lsp-toplevel-region point)
            (if s (values s e) (defun-toplevel-region point)))
        (if (and start (not (same-line-p start end)))
            (progn
              (lem:place-region-placeholder-overlay start end :is-line-fold t)
              (move-point point start))
            (message "Nothing to fold here"))))))

(define-command fold-all-toplevel () ()
  "Fold every top-level definition in the buffer."
  (let* ((buffer (current-buffer))
         (point (current-point))
         (regions (or (lsp-toplevel-regions buffer)
                      (defun-toplevel-regions buffer))))
    (lem/language-mode:unfold-all)
    (dolist (region regions)
      (destructuring-bind (start . end) region
        (unless (same-line-p start end)
          (lem:place-region-placeholder-overlay start end :is-line-fold t)
          (when (and (point<= start point) (point<= point end))
            (move-point point start)))))))

(define-key lem-vi-mode/states:*normal-keymap* "z a" 'fold-toggle-toplevel)
(define-key lem-vi-mode/states:*normal-keymap* "z r" 'fold-all-toplevel)
(define-key lem-vi-mode/states:*normal-keymap* "z R" 'lem/language-mode:unfold-all)

;;; ------------------------------------------------------------------
;;; Set the terminal (st) window title to the current buffer name
;;; ------------------------------------------------------------------

(in-package :lem-user)

(defvar *last-term-title* nil)

(defun set-terminal-title (title)
  ;; Write to /dev/tty directly so we don't fight ncurses' stdout buffering.
  (ignore-errors
    (with-open-file (tty "/dev/tty" :direction :output :if-exists :append)
      (format tty "~C]2;~A~C" #\Esc title (code-char 7))
      (finish-output tty))))

(defun update-terminal-title (&rest args)
  (declare (ignore args))
  (let ((title (format nil "~A - lem" (buffer-name (current-buffer)))))
    (unless (equal title *last-term-title*)
      (setf *last-term-title* title)
      (set-terminal-title title))))

;; switch-to-buffer-hook misses plain window focus changes (C-w w etc.),
;; so also check after every command; the cache makes this nearly free.
(add-hook *switch-to-buffer-hook* 'update-terminal-title)
(add-hook *post-command-hook* 'update-terminal-title)
(add-hook *exit-editor-hook* (lambda () (set-terminal-title "st")))

;;; ------------------------------------------------------------------
;;; Autosave modified files when the terminal window loses focus
;;; ------------------------------------------------------------------

;; With mode 1004 on, st sends ESC [ O on focus-out and ESC [ I on focus-in.
;; ncurses maps each to a made-up key code, and the code maps to a function,
;; which Lem's event queue calls directly. It isn't a key press, so pending
;; keys and insert state are left alone.

(defun save-buffers-on-focus-out ()
  (dolist (buffer (buffer-list))
    (when (and (buffer-filename buffer)
               (buffer-modified-p buffer)
               (not (buffer-read-only-p buffer)))
      (handler-case
          (if (changed-disk-p buffer)
              (message "Not autosaved, file changed on disk: ~A" (buffer-name buffer))
              (save-buffer buffer))
        (error (c)
          (message "Autosave failed for ~A: ~A" (buffer-name buffer) c)))))
  (redraw-display))

(defun ignore-focus-in ())

(defun set-focus-reporting (on)
  (ignore-errors
    (with-open-file (tty "/dev/tty" :direction :output :if-exists :append)
      (format tty "~C[?1004~A" #\Esc (if on "h" "l"))
      (finish-output tty))))

(defun bind-terminal-sequence (sequence code function)
  (cffi:foreign-funcall "define_key" :string sequence :int code :int)
  (setf (gethash code lem-ncurses/key::*keycode-table*) function))

;; The codes are in Unicode's private use area, clear of real keys.
(bind-terminal-sequence (format nil "~C[O" #\Esc) #xE004 'save-buffers-on-focus-out)
(bind-terminal-sequence (format nil "~C[I" #\Esc) #xE005 'ignore-focus-in)
(set-focus-reporting t)
(add-hook *exit-editor-hook* (lambda () (set-focus-reporting nil)))

;;; ------------------------------------------------------------------
;;; Python: send top-level forms to a REPL (Poetry / .venv aware)
;;; ------------------------------------------------------------------

;; C-c C-c  eval the top-level statement at point (any statement: def,
;;          class, assignment, import, for/while/if/with/try, expression,
;;          decorated forms, multi-line calls...). On a blank line or
;;          comment between forms, evals the form above.
;; C-c C-r  eval the region / visual selection (one statement at a time,
;;          so bare expressions print their value like at the prompt)
;; C-c C-l  eval the whole buffer
;; C-c C-z  show the REPL (starting it if needed)
;; M-x python-restart-repl, M-x python-interrupt (KeyboardInterrupt)
;;
;; Form boundaries come from Python's own parser (ast), so strings with
;; text at column 0, else/except/finally, decorators etc. are handled; if
;; the buffer doesn't parse, an indentation-based guess is used instead.
;;
;; Each form is sent as one line, _lem_eval('<code>', '<file>', line,
;; 'single') (defined at REPL startup), so blank lines and indentation inside it can't confuse the
;; interactive prompt, and tracebacks show the real file and line numbers.
;;
;; The REPL starts in the project root (nearest pyproject.toml/poetry.lock
;; above the file) with: `poetry run python` for a Poetry project, else
;; that root's .venv/bin/python, else python3. One REPL at a time: after
;; switching projects or `poetry add`, use python-restart-repl.
;; PYTHON_BASIC_REPL=1: 3.13's new REPL fills a Lem buffer with escape codes.

(in-package :lem-user)

(defparameter *python-toplevel-script*
  "import ast, sys
try:
    tree = ast.parse(sys.stdin.buffer.read().decode('utf-8', 'replace'))
except SyntaxError:
    sys.exit(1)
for node in tree.body:
    decorators = getattr(node, 'decorator_list', [])
    print(min([node.lineno] + [d.lineno for d in decorators]), node.end_lineno)")

(defun merge-line-ranges (ranges)
  "Merge overlapping (start . end) ranges, e.g. `a = 1; b = 2` on one line."
  (let ((merged '()))
    (dolist (range (sort (copy-list ranges) #'< :key #'car) (nreverse merged))
      (if (and merged (<= (car range) (cdr (first merged))))
          (setf (cdr (first merged)) (max (cdr range) (cdr (first merged))))
          (push (cons (car range) (cdr range)) merged)))))

(defun python-ast-ranges (text)
  "Line ranges (start . end) of TEXT's top-level statements, from Python's
parser. NIL if TEXT doesn't parse or python3 can't run."
  (ignore-errors
   (let ((output (with-input-from-string (in text)
                   (uiop:run-program (list "python3" "-c" *python-toplevel-script*)
                                     :input in :output :string
                                     :external-format :utf-8))))
     (merge-line-ranges
      (loop :for line :in (uiop:split-string output :separator '(#\Newline))
            :for numbers := (remove "" (uiop:split-string line) :test #'string=)
            :when numbers
              :collect (cons (parse-integer (first numbers))
                             (parse-integer (second numbers))))))))

(defun python-continuation-line-p (line)
  "LINE (at column 0) continues the form above: else/elif/except/finally
or a closing bracket."
  (or (find (char line 0) ")]}")
      (some (lambda (keyword)
              (let ((n (length keyword)))
                (and (>= (length line) n)
                     (string= keyword line :end2 n)
                     (or (= (length line) n)
                         (not (or (alphanumericp (char line n))
                                  (char= (char line n) #\_)))))))
            '("else" "elif" "except" "finally"))))

(defun python-heuristic-ranges (text)
  "Fallback for code that doesn't parse: a form starts at a line with code
at column 0 (decorators stay with what they decorate) and ends at the last
non-blank, non-comment line before the next one."
  (let ((ranges '()) (start nil) (last-content nil) (after-decorator nil))
    (flet ((close-form ()
             (when (and start last-content)
               (push (cons start last-content) ranges))))
      (loop :for line :in (uiop:split-string text :separator '(#\Newline))
            :for i :from 1
            :for trimmed := (string-trim '(#\Space #\Tab #\Return #\Page) line)
            :do (when (and (plusp (length line))
                           (not (member (char line 0) '(#\Space #\Tab #\# #\Return #\Page)))
                           (not (python-continuation-line-p line)))
                  (unless after-decorator
                    (close-form)
                    (setf start i))
                  (setf after-decorator (char= (char line 0) #\@)))
                (when (and (plusp (length trimmed))
                           (char/= (char trimmed 0) #\#))
                  (setf last-content i)))
      (close-form))
    (nreverse ranges)))

(defun python-toplevel-ranges (text)
  (or (python-ast-ranges text)
      (python-heuristic-ranges text)))

(defun range-at-line (ranges line)
  "The range containing LINE, else the last one above it."
  (or (find-if (lambda (range) (<= (car range) line (cdr range))) ranges)
      (find-if (lambda (range) (< (cdr range) line)) ranges :from-end t)))

(defun python-string-literal (string)
  "STRING as a pure-ASCII Python string literal."
  (with-output-to-string (out)
    (write-char #\' out)
    (loop :for c :across string
          :for code := (char-code c)
          :do (cond ((char= c #\\) (write-string "\\\\" out))
                    ((char= c #\') (write-string "\\'" out))
                    ((char= c #\Newline) (write-string "\\n" out))
                    ((<= 32 code 126) (write-char c out))
                    ((< code #x100) (format out "\\x~2,'0x" code))
                    ((< code #x10000) (format out "\\u~4,'0x" code))
                    (t (format out "\\U~8,'0x" code))))
    (write-char #\' out)))

(defparameter *python-repl-setup*
  "def _lem_setup():
    import builtins, sys, traceback
    def _lem_eval(src, filename, line, mode):
        import __main__
        try:
            exec(compile('\\n' * (line - 1) + src + '\\n', filename, mode), __main__.__dict__)
        except (Exception, KeyboardInterrupt) as e:
            tb = e.__traceback__.tb_next
            sys.last_exc = sys.last_value = e
            sys.last_type, sys.last_traceback = type(e), tb
            traceback.print_exception(type(e), e, tb)
    builtins._lem_eval = _lem_eval
_lem_setup()
del _lem_setup"
  "Run when the REPL starts (python -i -c): defines _lem_eval, which runs
code as if it sat at LINE of FILENAME and prints tracebacks without its own
frame or the long input line. pdb.pm() still works after an error.")

(defun python-exec-line (code filename first-line mode)
  "A single REPL input line that runs CODE as if it sat at FIRST-LINE of
FILENAME. MODE is \"single\" (print an expression's value) or \"exec\"."
  (format nil "_lem_eval(~A, ~A, ~D, '~A')~%"
          (python-string-literal code)
          (python-string-literal filename)
          first-line
          mode))

;;; The REPL process (reuses the stock run-python buffer and process)

(defun python-project-root (directory)
  (loop :for dir := (uiop:ensure-directory-pathname directory)
          :then (uiop:pathname-parent-directory-pathname dir)
        :when (or (probe-file (merge-pathnames "pyproject.toml" dir))
                  (probe-file (merge-pathnames "poetry.lock" dir)))
          :return dir
        :until (equal dir (uiop:pathname-parent-directory-pathname dir))))

(defun poetry-project-p (root)
  (or (probe-file (merge-pathnames "poetry.lock" root))
      (let ((pyproject (probe-file (merge-pathnames "pyproject.toml" root))))
        (and pyproject
             (search "poetry" (uiop:read-file-string pyproject))))))

(defun python-repl-command (root)
  (let ((venv-python (and root (merge-pathnames ".venv/bin/python" root))))
    (append '("env" "PYTHON_BASIC_REPL=1" "PYTHON_COLORS=0")
            (cond ((and root (poetry-project-p root))
                   '("poetry" "run" "python"))
                  ;; not probe-file's truename: python must be started via
                  ;; the venv's symlink to find the venv
                  ((and venv-python (probe-file venv-python))
                   (list (namestring venv-python)))
                  (t '("python3")))
            (list "-i" "-c" *python-repl-setup*))))

(defun python-start-repl ()
  "Start the REPL for the current buffer's project unless one is running;
return its buffer, shown in a window without taking focus."
  ;; Creating the buffer first stops the first output from popping it up
  ;; and moving focus away from the source window.
  (let ((buffer (lem-python-mode.run-python::get-repl-buffer)))
    (unless (lem-python-mode.run-python::alive-process-p)
      (alexandria:when-let ((old lem-python-mode.run-python::*process*))
        (lem-process:delete-process old))
      (let* ((root (python-project-root (buffer-directory)))
             (command (python-repl-command root)))
        (setf lem-python-mode.run-python::*process*
              (lem-process:run-process
               command
               :name "run-python"
               :directory (and root (namestring root))
               :output-callback 'lem-python-mode.run-python::output-callback))
        (message "Python REPL: ~{~A~^ ~}~@[ in ~A~]"
                 (subseq command 3 (- (length command) 3)) (and root (namestring root)))))
    (unless (get-buffer-windows buffer)
      (pop-to-buffer buffer))
    buffer))

;; M-x run-python gets the same behaviour.
(sb-int:encapsulate 'lem-python-mode.run-python::run-python-internal 'project-repl
                    (lambda (fn)
                      (declare (ignore fn))
                      (python-start-repl)))

(defun python-send (string)
  (python-start-repl)
  (lem-process:process-send-input lem-python-mode.run-python::*process* string))

(defun python-source-buffer-p ()
  (when (eq (buffer-major-mode (current-buffer))
            'lem-python-mode.run-python::run-python-mode)
    (editor-error "This is the REPL; use it from a Python source buffer"))
  t)

(defun python-buffer-filename (&optional (buffer (current-buffer)))
  (or (buffer-filename buffer) (buffer-name buffer)))

(defun python-send-forms (text first-line)
  "Send each top-level statement of TEXT (which starts at FIRST-LINE of the
buffer) on its own line. If TEXT doesn't parse, send it whole so Python
reports the error. Returns the number of statements sent."
  (let ((ranges (python-ast-ranges text))
        (lines (coerce (uiop:split-string text :separator '(#\Newline)) 'vector))
        (filename (python-buffer-filename)))
    (if ranges
        (dolist (range ranges (length ranges))
          (python-send
           (python-exec-line
            (format nil "~{~A~^~%~}"
                    (coerce (subseq lines (1- (car range)) (cdr range)) 'list))
            filename (+ first-line (car range) -1) "single")))
        (progn (python-send (python-exec-line text filename first-line "exec"))
               1))))

(defun dedent (text)
  "Remove the indentation common to TEXT's non-blank lines."
  (let* ((lines (uiop:split-string text :separator '(#\Newline)))
         (indent (loop :for line :in lines
                       :for column := (position-if-not (lambda (c) (member c '(#\Space #\Tab)))
                                                       line)
                       :when column :minimize column)))
    (if (and indent (plusp indent))
        (format nil "~{~A~^~%~}"
                (mapcar (lambda (line) (subseq line (min indent (length line)))) lines))
        text)))

(define-command python-eval-toplevel () ()
  "Send the top-level statement at point (or the one above) to the REPL."
  (python-source-buffer-p)
  (let* ((buffer (current-buffer))
         (text (points-to-string (buffer-start-point buffer) (buffer-end-point buffer)))
         (line (line-number-at-point (current-point)))
         (range (range-at-line (python-toplevel-ranges text) line)))
    (unless range
      (editor-error "No top-level form at or above this line"))
    (with-point ((start (current-point)) (end (current-point)))
      (move-to-line start (car range))
      (line-start start)
      (move-to-line end (cdr range))
      (line-end end)
      (python-send (python-exec-line (points-to-string start end)
                                     (python-buffer-filename buffer)
                                     (car range) "single")))
    (message "Sent lines ~D-~D" (car range) (cdr range))))

(define-command python-eval-region () ()
  "Send the region (or vi visual selection) to the REPL."
  (python-source-buffer-p)
  (multiple-value-bind (start end)
      (if (lem-vi-mode/visual:visual-p)
          (values-list (lem-vi-mode/visual:visual-range))
          (let ((mark (buffer-mark (current-buffer))))
            (unless (and mark (buffer-mark-p (current-buffer)))
              (editor-error "No region"))
            (if (point< mark (current-point))
                (values mark (current-point))
                (values (current-point) mark))))
    (let ((text (dedent (string-right-trim '(#\Newline) (points-to-string start end))))
          (first-line (line-number-at-point start)))
      (when (lem-vi-mode/visual:visual-p)
        (lem-vi-mode/visual:vi-visual-end))
      (message "Sent ~D statement~:P" (python-send-forms text first-line)))))

(define-command python-eval-buffer () ()
  "Run the whole buffer in the REPL (an `if __name__ == \"__main__\"` block
runs too: the REPL's __name__ is \"__main__\")."
  (python-source-buffer-p)
  (let ((buffer (current-buffer)))
    (python-send (python-exec-line
                  (points-to-string (buffer-start-point buffer) (buffer-end-point buffer))
                  (python-buffer-filename buffer) 1 "exec"))
    (message "Sent ~A" (buffer-name buffer))))

(define-command python-switch-to-repl () ()
  (let ((buffer (python-start-repl)))
    (switch-to-window (first (get-buffer-windows buffer)))
    (buffer-end (buffer-point buffer))))

(define-command python-restart-repl () ()
  "Kill the REPL and start a new one for the current buffer's project."
  (alexandria:when-let ((process lem-python-mode.run-python::*process*))
    (lem-process:delete-process process)
    (setf lem-python-mode.run-python::*process* nil))
  (alexandria:when-let ((buffer (get-buffer "*python*")))
    (let ((p (buffer-point buffer)))
      (buffer-end p)
      (insert-string p (format nil "~%--- restarted ---~%"))))
  (python-start-repl))

(define-command python-interrupt () ()
  "Raise KeyboardInterrupt in the REPL (the pty is raw, so C-c can't)."
  (unless (lem-python-mode.run-python::alive-process-p)
    (editor-error "Python process doesn't exist."))
  ;; The REPL is a session leader (setsid), so signal its whole group.
  (let ((pid (async-process::process-pid
              (lem-process::process-pointer lem-python-mode.run-python::*process*))))
    (uiop:run-program (list "kill" "-INT" "--" (format nil "-~D" pid))
                      :ignore-error-status t)))

(define-key lem-python-mode::*python-mode-keymap* "C-c C-c" 'python-eval-toplevel)
(define-key lem-python-mode::*python-mode-keymap* "C-c C-r" 'python-eval-region)
(define-key lem-python-mode::*python-mode-keymap* "C-c C-l" 'python-eval-buffer)
(define-key lem-python-mode::*python-mode-keymap* "C-c C-z" 'python-switch-to-repl)
(define-key lem-python-mode::*python-mode-keymap* "C-c C-k" 'python-interrupt)

;;; ------------------------------------------------------------------
;;; Shen: shen-mode for .shen files + a REPL
;;; ------------------------------------------------------------------

;; Highlighting for \\ and \* *\ comments, define/datatype/defprolog/...,
;; Capitalised variables, -> <- ==> arrows and sequent lines (____ / ====).
;; Indentation, folding (z a / z r), vi text objects reuse Lem's Lisp code.
;;
;; C-c C-c  eval the top-level form at point (or the one above)
;; C-c C-r  eval the region / visual selection
;; C-c C-l  eval the whole buffer
;; C-c C-z  show the REPL (starting it if needed)
;; M-x shen-restart-repl  (also the way out of a runaway loop)
;;
;; Sent code is echoed into the *shen* buffer, then sent to `shen repl`
;; started in the file's directory, so (load "foo.shen") works.

(in-package :lem-user)

(defvar *shen-command*
  (let ((local (merge-pathnames ".local/bin/shen" (user-homedir-pathname))))
    (list (if (probe-file local) (namestring local) "shen") "repl")))

(defvar *shen-syntax-table*
  (make-syntax-table
   :space-chars '(#\Space #\Tab #\Newline)
   :symbol-chars '(#\! #\$ #\% #\& #\* #\/ #\: #\; #\< #\= #\> #\? #\^ #\_ #\~
                   #\+ #\- #\. #\@ #\# #\' #\` #\,)
   :paren-pairs '((#\( . #\)) (#\[ . #\]) (#\{ . #\}))
   :string-quote-chars '(#\")
   :escape-chars '()   ; Shen has no backslash escapes; \\ and \* are comments
   :line-comment-string "\\\\"
   :block-comment-pairs '(("\\*" . "*\\"))))

(defun shen-head-words (&rest words)
  "Regex parse tree: one of WORDS right after an opening paren."
  `(:sequence "("
              (:register (:alternation ,@(sort (copy-list words) #'> :key #'length)))
              (:positive-lookahead (:alternation :whitespace-char-class #\) :end-anchor))))

(defparameter *shen-name-regex* "[^\\s()\\[\\]{}|\"]+")

(defun make-shen-tmlanguage ()
  (make-tmlanguage
   :patterns
   (make-tm-patterns
    (make-tm-region '(:sequence "\\\\") "$" :name 'syntax-comment-attribute)
    (make-tm-region '(:sequence "\\*") '(:sequence "*\\") :name 'syntax-comment-attribute)
    (make-tm-region '(:sequence "\"") '(:sequence "\"") :name 'syntax-string-attribute)
    ;; (define name ...), (datatype name ...) etc.
    (make-tm-match
     `(:sequence ,(shen-head-words "define" "defmacro" "defprolog" "defcc"
                                   "datatype" "package")
                 (:greedy-repetition 1 nil :whitespace-char-class)
                 (:register (:regex ,*shen-name-regex*)))
     :captures (vector nil
                       (make-tm-name 'syntax-keyword-attribute)
                       (make-tm-name 'syntax-function-name-attribute)))
    (make-tm-match
     (shen-head-words "let" "lambda" "/." "if" "cases" "cond" "freeze" "trap-error"
                      "do" "and" "or" "synonyms" "specialise" "prolog?" "declare"
                      "output" "error" "type" "where" "load" "tc" "is" "when"
                      "bind" "findall" "cut" "fork")
     :captures (vector nil (make-tm-name 'syntax-keyword-attribute)))
    ;; arrows and the type-signature colon / sequent semicolon
    (make-tm-match "(?<![^\\s(\\[{])(?:-->|->|<-|==>|<--|<==|:=|>>|:|;|\\|)(?![^\\s)\\]}])"
                   :name 'syntax-builtin-attribute)
    ;; sequent-calculus lines in datatypes: ______ or ======
    (make-tm-match "^\\s*(?:_{3,}|={3,})\\s*;?\\s*$" :name 'syntax-builtin-attribute)
    (make-tm-match "(?<![^\\s(\\[{|])(?:true|false)(?![^\\s)\\]}|])"
                   :name 'syntax-constant-attribute)
    ;; Shen variables start with a capital letter
    (make-tm-match "(?<![^\\s(\\[{|])[A-Z][^\\s()\\[\\]{}|\"]*"
                   :name 'syntax-variable-attribute))))

(define-major-mode shen-mode lem/language-mode:language-mode
    (:name "Shen"
     :keymap *shen-mode-keymap*
     :syntax-table *shen-syntax-table*)
  (setf (variable-value 'lem/language-mode:beginning-of-defun-function)
        'lem-lisp-mode::lisp-beginning-of-defun)
  (setf (variable-value 'lem/language-mode:end-of-defun-function)
        'lem-lisp-mode::lisp-end-of-defun)
  (setf (variable-value 'indent-tabs-mode) nil)
  (setf (variable-value 'enable-syntax-highlight) t)
  (setf (variable-value 'calc-indent-function) 'lem-lisp-syntax:calc-indent)
  (setf (variable-value 'lem/language-mode:line-comment) "\\\\")
  (setf (variable-value 'lem/language-mode:insertion-line-comment) "\\\\ ")
  (setf (variable-value 'lem/language-mode:language-mode-tag) 'shen-mode))

(set-syntax-parser *shen-syntax-table* (make-shen-tmlanguage))

(define-file-type ("shen") shen-mode)

;;; The REPL

(defvar *shen-process* nil)

(defun shen-alive-p ()
  (and *shen-process* (lem-process:process-alive-p *shen-process*)))

(defun shen-execute-input (point string)
  (declare (ignore point))
  (unless (shen-alive-p)
    (editor-error "Shen isn't running; M-x shen-restart-repl"))
  (lem-process:process-send-input *shen-process* (format nil "~A~%" string)))

(define-major-mode run-shen-mode shen-mode
    (:name "Shen REPL"
     :keymap *run-shen-mode-keymap*
     :syntax-table *shen-syntax-table*)
  (let ((buffer (current-buffer)))
    (setf (variable-value 'lem/listener-mode:listener-set-prompt-function :buffer buffer)
          #'identity
          (variable-value 'lem/listener-mode:listener-check-input-function :buffer buffer)
          (constantly t)
          (variable-value 'lem/listener-mode:listener-execute-function :buffer buffer)
          'shen-execute-input))
  (lem/listener-mode:start-listener-mode))

(defun shen-repl-buffer ()
  (let ((buffer (make-buffer "*shen*")))
    (unless (eq (buffer-major-mode buffer) 'run-shen-mode)
      (change-buffer-mode buffer 'run-shen-mode))
    buffer))

(defun shen-insert-output (string)
  "Append STRING to the REPL buffer and keep its window scrolled to the end."
  (let* ((buffer (shen-repl-buffer))
         (p (buffer-point buffer)))
    (buffer-end p)
    (insert-string p (ppcre:regex-replace-all "\\r\\n" string (string #\Newline)))
    (when (ppcre:scan "^\\(\\d+[-+]\\) " (line-string p))
      (lem/listener-mode:refresh-prompt buffer nil))
    (alexandria:when-let ((window (first (get-buffer-windows buffer))))
      (with-current-window window
        (buffer-end p)
        (window-see window)))
    (redraw-display)))

(defun shen-start-repl ()
  "Start Shen unless it's running; return the REPL buffer, shown in a
window without taking focus."
  (let ((buffer (shen-repl-buffer)))
    (unless (shen-alive-p)
      (when *shen-process*
        (lem-process:delete-process *shen-process*))
      (setf *shen-process*
            (lem-process:run-process *shen-command*
                                     :name "run-shen"
                                     :directory (buffer-directory)
                                     :output-callback 'shen-insert-output)))
    (unless (get-buffer-windows buffer)
      (pop-to-buffer buffer))
    buffer))

(defun shen-send (text)
  "Echo TEXT into the REPL buffer, then evaluate it."
  (let ((text (string-trim '(#\Space #\Tab #\Newline) text)))
    (when (string= text "")
      (editor-error "Nothing to send"))
    (shen-start-repl)
    (shen-insert-output (format nil "~A~%" text))
    (lem-process:process-send-input *shen-process* (format nil "~A~%" text))))

(defun shen-source-buffer-p ()
  (when (eq (buffer-major-mode (current-buffer)) 'run-shen-mode)
    (editor-error "This is the REPL; use it from a .shen buffer"))
  t)

(define-command shen-eval-toplevel () ()
  "Send the top-level form at point (or the one above) to the REPL."
  (shen-source-buffer-p)
  (with-point ((start (current-point)) (end (current-point)))
    (line-end start)
    (unless (lem-lisp-syntax:beginning-of-defun start -1)
      (editor-error "No top-level form at or above this line"))
    (move-point end start)
    (unless (form-offset end 1)
      (editor-error "Unbalanced form"))
    (shen-send (points-to-string start end))
    (message "Sent lines ~D-~D"
             (line-number-at-point start) (line-number-at-point end))))

(define-command shen-eval-region () ()
  "Send the region (or vi visual selection) to the REPL."
  (shen-source-buffer-p)
  (multiple-value-bind (start end)
      (if (lem-vi-mode/visual:visual-p)
          (values-list (lem-vi-mode/visual:visual-range))
          (let ((mark (buffer-mark (current-buffer))))
            (unless (and mark (buffer-mark-p (current-buffer)))
              (editor-error "No region"))
            (if (point< mark (current-point))
                (values mark (current-point))
                (values (current-point) mark))))
    (let ((text (points-to-string start end)))
      (when (lem-vi-mode/visual:visual-p)
        (lem-vi-mode/visual:vi-visual-end))
      (shen-send text))))

(define-command shen-eval-buffer () ()
  (shen-source-buffer-p)
  (let ((buffer (current-buffer)))
    (shen-send (points-to-string (buffer-start-point buffer) (buffer-end-point buffer)))
    (message "Sent ~A" (buffer-name buffer))))

(define-command shen-switch-to-repl () ()
  (let ((buffer (shen-start-repl)))
    (switch-to-window (first (get-buffer-windows buffer)))
    (buffer-end (buffer-point buffer))))

(define-command shen-restart-repl () ()
  "Kill Shen and start a fresh one in the current buffer's directory."
  (when *shen-process*
    (lem-process:delete-process *shen-process*)
    (setf *shen-process* nil))
  (when (get-buffer "*shen*")
    (shen-insert-output (format nil "~%--- restarted ---~%")))
  (shen-start-repl))

(add-hook *exit-editor-hook*
          (lambda ()
            (when *shen-process*
              (lem-process:delete-process *shen-process*))))

(define-key *shen-mode-keymap* "C-c C-c" 'shen-eval-toplevel)
(define-key *shen-mode-keymap* "C-c C-r" 'shen-eval-region)
(define-key *shen-mode-keymap* "C-c C-l" 'shen-eval-buffer)
(define-key *shen-mode-keymap* "C-c C-z" 'shen-switch-to-repl)
